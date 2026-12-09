module morphcore_k_accumulator (
  input  wire         clk,
  input  wire         rst_n,
  input  wire         start_valid,
  output wire         start_ready,
  input  wire [1:0]   start_mode,
  input  wire [9:0]   k_total,
  input  wire [511:0] bias_tile,
  input  wire         in_valid,
  output wire         in_ready,
  input  wire [63:0]  a_rows,
  input  wire [63:0]  b_cols,
  output wire         out_valid,
  input  wire         out_ready,
  output logic [767:0] c_tile
);
  typedef enum logic [2:0] {
    IDLE, BLOCK_START, BLOCK_ACTIVE, MERGE, BIAS, OUTPUT_TILE
  } state_t;
  state_t state_q;
  logic [1:0] mode_q, row_q;
  logic [9:0] remaining_q;
  logic [511:0] bias_q;
  logic [575:0] partial_q;

  wire [9:0] block_limit = mode_q == 2'b00 ? 10'd64 : 10'd16;
  wire [9:0] block_k = remaining_q > block_limit ? block_limit : remaining_q;
  wire array_start_ready, array_in_ready, array_out_valid;
  wire [575:0] array_tile;
  wire array_start_valid = rst_n && state_q == BLOCK_START;
  wire array_active = rst_n && state_q == BLOCK_ACTIVE;

  assign start_ready = rst_n && state_q == IDLE && start_mode != 2'b11 &&
                       k_total != 10'd0 && k_total <= 10'd784;
  assign in_ready = array_active && array_in_ready;
  assign out_valid = rst_n && state_q == OUTPUT_TILE;

  morphcore_array_4x4 u_array (
    .clk(clk), .rst_n(rst_n),
    .start_valid(array_start_valid), .start_ready(array_start_ready),
    .start_mode(mode_q), .k_elements(block_k[6:0]),
    .in_valid(array_active && in_valid), .in_ready(array_in_ready),
    .a_rows(a_rows), .b_cols(b_cols),
    .out_valid(array_out_valid), .out_ready(array_active), .c_tile(array_tile)
  );

  // Select one row and share its four 48-bit adders between merge and bias.
  wire [191:0] sum_row = c_tile[192*row_q+:192];
  wire [143:0] partial_row = partial_q[144*row_q+:144];
  wire [127:0] bias_row = bias_q[128*row_q+:128];
  wire [191:0] updated_row;
  for (genvar col=0; col<4; col=col+1) begin : g_add
    wire [47:0] partial_ext = {{12{partial_row[36*col+35]}},
                               partial_row[36*col+:36]};
    wire [47:0] bias_ext = {{16{bias_row[32*col+31]}}, bias_row[32*col+:32]};
    assign updated_row[48*col+:48] = sum_row[48*col+:48] +
                                   (state_q == BIAS ? bias_ext : partial_ext);
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q     <= IDLE;
      mode_q      <= '0;
      row_q       <= '0;
      remaining_q <= '0;
      bias_q      <= '0;
      partial_q   <= '0;
      c_tile      <= '0;
    end else begin
      case (state_q)
        IDLE: if (start_valid && start_ready) begin
          mode_q      <= start_mode;
          remaining_q <= k_total;
          bias_q      <= bias_tile;
          c_tile      <= '0;
          state_q     <= BLOCK_START;
        end
        BLOCK_START: if (array_start_valid && array_start_ready)
          state_q <= BLOCK_ACTIVE;
        BLOCK_ACTIVE: if (array_out_valid && array_active) begin
          partial_q <= array_tile;
          row_q     <= '0;
          state_q   <= MERGE;
        end
        MERGE: begin
          c_tile[192*row_q+:192] <= updated_row;
          row_q <= row_q + 2'd1;
          if (row_q == 2'd3) begin
            remaining_q <= remaining_q - block_k;
            state_q <= remaining_q == block_k ? BIAS : BLOCK_START;
          end
        end
        BIAS: begin
          c_tile[192*row_q+:192] <= updated_row;
          row_q <= row_q + 2'd1;
          if (row_q == 2'd3)
            state_q <= OUTPUT_TILE;
        end
        OUTPUT_TILE: if (out_valid && out_ready)
          state_q <= IDLE;
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
