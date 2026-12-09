// Signed channel-wise 2x2 pooling, stride two and no padding.
module morphcore_pool2d (
  input  wire        clk, rst_n, start,
  input  wire        average,
  input  wire [7:0]  width, out_height, out_width,
  input  wire [9:0]  channels,
  input  wire [31:0] input_base,
  output logic       done, error,
  output wire        mem_req_valid,
  input  wire        mem_req_ready,
  output wire [31:0] mem_req_addr,
  input  wire        mem_rsp_valid, mem_rsp_error,
  input  wire [31:0] mem_rsp_data,
  output wire        mem_rsp_ready,
  output wire        store_valid,
  input  wire        store_ready,
  output logic [7:0] store_word,
  output logic [31:0] store_data,
  input  wire        store_rsp_valid, store_rsp_error,
  output wire        store_rsp_ready
);
  typedef enum logic [2:0] {IDLE, ADDRESS, READ_REQ, READ_RSP, STORE_REQ, STORE_RSP} state_t;
  state_t state_q;
  logic [7:0] row_q, col_q;
  logic [9:0] channel_q;
  logic [1:0] tap_q;
  logic [31:0] address_q;
  logic signed [9:0] sum_q;
  logic signed [7:0] max_q;

  wire [7:0] y = {row_q[6:0], tap_q[1]};
  wire [7:0] x = {col_q[6:0], tap_q[0]};
  wire [25:0] offset = (26'(y) * width + 26'(x)) * channels + 26'(channel_q);
  wire signed [7:0] sample = mem_rsp_data[8*address_q[1:0]+:8];
  wire signed [9:0] next_sum = sum_q + {{2{sample[7]}}, sample};
  wire signed [7:0] next_max = sample > max_q ? sample : max_q;
  wire [9:0] magnitude = next_sum[9] ? -next_sum : next_sum;
  wire [7:0] mean_magnitude = 8'((magnitude + 10'd2) >> 2);
  wire [7:0] result = average ? (next_sum[9] ? -mean_magnitude : mean_magnitude) : next_max;
  wire last_channel = channel_q + 10'd1 == channels;
  wire last_pixel = col_q + 8'd1 == out_width && row_q + 8'd1 == out_height;

  assign mem_req_valid = rst_n && state_q == READ_REQ;
  assign mem_req_addr = {address_q[31:2], 2'b0};
  assign mem_rsp_ready = rst_n && state_q == READ_RSP;
  assign store_valid = rst_n && state_q == STORE_REQ;
  assign store_rsp_ready = rst_n && state_q == STORE_RSP;

  always_ff @(posedge clk) begin
    done <= 1'b0;
    error <= 1'b0;
    if (!rst_n)
      state_q <= IDLE;
    else begin
      case (state_q)
        IDLE: if (start) begin
          row_q <= 0; col_q <= 0; channel_q <= 0; tap_q <= 0;
          sum_q <= 0; max_q <= 8'sh80;
          store_word <= 8'd8;
          store_data <= 0;
          state_q <= ADDRESS;
        end
        ADDRESS: begin
          address_q <= input_base + {6'b0, offset};
          state_q <= READ_REQ;
        end
        READ_REQ: if (mem_req_ready) state_q <= READ_RSP;
        READ_RSP: if (mem_rsp_valid) begin
          if (mem_rsp_error) begin
            error <= 1'b1;
            state_q <= IDLE;
          end else begin
            tap_q <= tap_q + 2'd1;
            if (tap_q == 2'd3) begin
              sum_q <= 0; max_q <= 8'sh80;
              store_data[8*channel_q[1:0]+:8] <= result;
              if (channel_q[1:0] == 2'd3 || last_channel)
                state_q <= STORE_REQ;
              else begin
                channel_q <= channel_q + 10'd1;
                state_q <= ADDRESS;
              end
            end else begin
              sum_q <= next_sum;
              max_q <= next_max;
              state_q <= ADDRESS;
            end
          end
        end
        STORE_REQ: if (store_ready) state_q <= STORE_RSP;
        STORE_RSP: if (store_rsp_valid) begin
          if (store_rsp_error || (last_channel && last_pixel)) begin
            error <= store_rsp_error;
            done <= !store_rsp_error;
            state_q <= IDLE;
          end else begin
            store_word <= store_word + 8'd1;
            store_data <= 0;
            if (last_channel) begin
              channel_q <= 0;
              if (col_q + 8'd1 == out_width) begin
                col_q <= 0;
                row_q <= row_q + 8'd1;
              end else
                col_q <= col_q + 8'd1;
            end else
              channel_q <= channel_q + 10'd1;
            state_q <= ADDRESS;
          end
        end
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
