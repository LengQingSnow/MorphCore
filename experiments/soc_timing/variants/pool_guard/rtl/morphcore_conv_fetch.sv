// Turn one GEMM word request into up to four byte reads from NHWC/HWIO memory.
module morphcore_conv_fetch (
  input  wire        clk, rst_n,
  input  wire        kernel3, stride2, pad,
  input  wire [7:0]  height, width, out_width,
  input  wire [9:0]  cin, terms,
  input  wire [10:0] cout, positions,
  input  wire [31:0] input_base, weight_base,
  input  wire        gemm_req_valid,
  output wire        gemm_req_ready,
  input  wire [31:0] gemm_req_addr,
  output wire        gemm_rsp_valid,
  input  wire        gemm_rsp_ready,
  output logic [31:0] gemm_rsp_data,
  output logic       gemm_rsp_error,
  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready
);
  typedef enum logic [3:0] {
    IDLE, DIV_INDEX, DIV_TAP, PICK, DIV_ROW, CHECK_COORD, MUL_ROW, ADD_COLUMN, MUL_OFFSET, ADD_LANE, ADD_BASE,
    READ_REQ, READ_RSP, RESPOND
  } state_t;
  state_t state_q;
  logic weight_q;
  logic [1:0] lane_q, ky_q, kx_q;
  logic [10:0] first_index_q;
  logic [9:0] term_q, channel_q;
  logic [31:0] byte_address_q;

  // A shared restoring divider maps a linear word or output index back to
  // two indices. It uses a small compare/subtract in each of 18 cycles.
  logic [17:0] division_q;
  logic [9:0] rem_q, divisor_q;
  logic [4:0] remaining_q;
  wire [10:0] trial = {rem_q, division_q[17]};
  wire quotient_bit = trial >= {1'b0, divisor_q};
  wire [9:0] remainder_next = quotient_bit ? 10'(trial - {1'b0, divisor_q}) : trial[9:0];
  wire [17:0] quotient_next = {division_q[16:0], quotient_bit};
  wire [10:0] index = first_index_q + {9'b0, lane_q};

  wire signed [10:0] output_y = $signed({1'b0, division_q[9:0]});
  wire signed [10:0] output_x = $signed({1'b0, rem_q});
  wire signed [10:0] input_y = (stride2 ? output_y <<< 1 : output_y)
                               + $signed({9'b0, ky_q}) - $signed({10'b0, pad});
  wire signed [10:0] input_x = (stride2 ? output_x <<< 1 : output_x)
                               + $signed({9'b0, kx_q}) - $signed({10'b0, pad});
  wire inside_image = input_y >= 0 && input_y < $signed({3'b0, height}) &&
                      input_x >= 0 && input_x < $signed({3'b0, width});
  // Stage each multiply and add. The external request begins only after the complete address is latched.
  logic [7:0] pixel_y_q, pixel_x_q;
  logic [15:0] row_offset_q, position_q;
  logic [25:0] product_q, offset_q;

  assign gemm_req_ready = rst_n && state_q == IDLE;
  assign gemm_rsp_valid = rst_n && state_q == RESPOND;
  assign mem_req_valid = rst_n && state_q == READ_REQ;
  assign mem_req_addr = {byte_address_q[31:2], 2'b0};
  assign mem_rsp_ready = rst_n && state_q == READ_RSP;

  task automatic divide(input [17:0] numerator, input [9:0] denominator);
    division_q <= numerator;
    divisor_q <= denominator;
    rem_q <= '0;
    remaining_q <= 5'd18;
  endtask

  task automatic next_lane;
    lane_q <= lane_q + 2'd1;
    state_q <= lane_q == 2'd3 ? RESPOND : PICK;
  endtask

  always_ff @(posedge clk) begin
    if (!rst_n)
      state_q <= IDLE;
    else begin
      case (state_q)
        IDLE: if (gemm_req_valid) begin
          weight_q <= gemm_req_addr[31];
          lane_q <= '0;
          gemm_rsp_data <= '0;
          gemm_rsp_error <= 1'b0;
          divide(gemm_req_addr[19:2], terms);
          state_q <= DIV_INDEX;
        end
        DIV_INDEX, DIV_TAP, DIV_ROW: begin
          division_q <= quotient_next;
          rem_q <= remainder_next;
          remaining_q <= remaining_q - 5'd1;
          if (remaining_q == 5'd1) begin
            case (state_q)
              DIV_INDEX: begin
                first_index_q <= {quotient_next[8:0], 2'b00};
                term_q <= remainder_next;
                if (!weight_q && kernel3) begin
                  divide({8'b0, remainder_next}, cin);
                  state_q <= DIV_TAP;
                end else begin
                  ky_q <= 0; kx_q <= 0;
                  channel_q <= remainder_next;
                  state_q <= PICK;
                end
              end
              DIV_TAP: begin
                ky_q <= 2'(quotient_next[3:0] / 4'd3);
                kx_q <= 2'(quotient_next[3:0] % 4'd3);
                channel_q <= remainder_next;
                state_q <= PICK;
              end
              default: state_q <= CHECK_COORD;
            endcase
          end
        end
        PICK: begin
          if (weight_q && index < cout) begin
            position_q <= {6'd0, term_q};
            state_q <= MUL_OFFSET;
          end else if (!weight_q && index < positions) begin
            divide({7'b0, index}, {2'b0, out_width});
            state_q <= DIV_ROW;
          end else next_lane();
        end
        CHECK_COORD: if (inside_image) begin
          pixel_y_q <= input_y[7:0];
          pixel_x_q <= input_x[7:0];
          state_q <= MUL_ROW;
        end else next_lane();
        MUL_ROW: begin
          row_offset_q <= 16'(pixel_y_q) * width;
          state_q <= ADD_COLUMN;
        end
        ADD_COLUMN: begin
          position_q <= row_offset_q + {8'd0, pixel_x_q};
          state_q <= MUL_OFFSET;
        end
        MUL_OFFSET: begin
          product_q <= 26'(position_q) * (weight_q ? cout : {1'b0, cin});
          state_q <= ADD_LANE;
        end
        ADD_LANE: begin
          offset_q <= product_q + (weight_q ? {15'd0, index} : {16'd0, channel_q});
          state_q <= ADD_BASE;
        end
        ADD_BASE: begin
          byte_address_q <= (weight_q ? weight_base : input_base) + {6'd0, offset_q};
          state_q <= READ_REQ;
        end
        READ_REQ: if (mem_req_ready) state_q <= READ_RSP;
        READ_RSP: if (mem_rsp_valid) begin
          if (mem_rsp_error) begin
            gemm_rsp_error <= 1'b1;
            state_q <= RESPOND;
          end else begin
            gemm_rsp_data[8*lane_q+:8] <= mem_rsp_data[8*byte_address_q[1:0]+:8];
            next_lane();
          end
        end
        RESPOND: if (gemm_rsp_ready) state_q <= IDLE;
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
