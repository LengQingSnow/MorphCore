module morphcore_array #(
  parameter integer DIM = 2  // Supported configurations: 2 or 4.
) (
  input  wire               clk,
  input  wire               rst_n,
  input  wire               start_valid,
  output wire               start_ready,
  input  wire        [1:0]  start_mode,
  input  wire        [6:0]  k_elements,
  input  wire               in_valid,
  output wire               in_ready,
  input  wire [DIM*16-1:0]      a_rows,
  input  wire [DIM*16-1:0]      b_cols,
  output logic                 out_valid,
  input  wire                  out_ready,
  output logic [DIM*DIM*36-1:0] c_tile
);
  localparam logic [1:0] INT4 = 2'b00;
  logic active_q;
  logic [1:0] mode_q;
  logic [6:0] remaining_q;

  wire packed_start = (start_mode == INT4);
  wire [7:0] rounded_k = {1'b0,k_elements} + 8'd3;
  wire [4:0] mac_terms = packed_start ? rounded_k[6:2] : k_elements[4:0];
  wire legal_start = (start_mode != 2'b11) && (k_elements != 7'd0) &&
                     (k_elements <= (packed_start ? 7'd64 : 7'd16));
  localparam integer CELLS = DIM * DIM;
  wire [CELLS-1:0] mac_start_ready, mac_in_ready, mac_out_valid;
  wire [CELLS*36-1:0] mac_result;

  assign start_ready = rst_n && !active_q && !out_valid && legal_start &&
                       (&mac_start_ready);
  assign in_ready = rst_n && active_q && (remaining_q != 7'd0) &&
                    (&mac_in_ready);
  wire start_fire = start_valid && start_ready;
  wire input_fire = in_valid && in_ready;
  wire packed_run = (mode_q == INT4);

  // Remaining counts logical elements, not beats. The mask stays unchanged
  // while the current beat is stalled and is applied to all row/column buses.
  wire [15:0] lane_mask;
  for (genvar l=0; l<4; l=l+1) begin : g_mask
    localparam logic [6:0] LANE = 7'(l);
    assign lane_mask[4*l+:4] = {4{!packed_run || (remaining_q > LANE)}};
  end
  wire [DIM*16-1:0] a_masked = a_rows & {DIM{lane_mask}};
  wire [DIM*16-1:0] b_masked = b_cols & {DIM{lane_mask}};

  for (genvar p=0; p<CELLS; p=p+1) begin : g_cell
    localparam integer CELL = p;
    localparam integer ROW = CELL / DIM;
    localparam integer COL = CELL % DIM;
    // All slices are constant after elaboration. C00 occupies the LSBs.
    morphcore_mac u_mac (
      .clk(clk), .rst_n(rst_n), .start_valid(start_fire),
      .start_ready(mac_start_ready[CELL]), .start_mode(start_mode),
      .term_count(mac_terms), .in_valid(input_fire), .in_ready(mac_in_ready[CELL]),
      .a(a_masked[16*ROW+:16]), .b(b_masked[16*COL+:16]),
      .out_valid(mac_out_valid[CELL]), .result(mac_result[36*CELL+:36])
    );
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      active_q    <= 1'b0;
      mode_q      <= 2'b0;
      remaining_q <= 7'd0;
      out_valid   <= 1'b0;
      c_tile      <= '0;
    end else begin
      if (start_fire) begin
        active_q    <= 1'b1;
        mode_q      <= start_mode;
        remaining_q <= k_elements;
      end else if (input_fire) begin
        if (!packed_run)
          remaining_q <= remaining_q - 7'd1;
        else if (remaining_q > 7'd4)
          remaining_q <= remaining_q - 7'd4;
        else
          remaining_q <= 7'd0;
      end

      if (active_q && (&mac_out_valid)) begin
        active_q  <= 1'b0;
        out_valid <= 1'b1;
        c_tile    <= mac_result;
      end else if (out_valid && out_ready) begin
        out_valid <= 1'b0;
      end
    end
  end
endmodule
