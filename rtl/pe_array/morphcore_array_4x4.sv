module morphcore_array_4x4 (
  input  wire         clk,
  input  wire         rst_n,
  input  wire         start_valid,
  output wire         start_ready,
  input  wire [1:0]   start_mode,
  input  wire [6:0]   k_elements,
  input  wire         in_valid,
  output wire         in_ready,
  input  wire [63:0]  a_rows,
  input  wire [63:0]  b_cols,
  output wire         out_valid,
  input  wire         out_ready,
  output wire [575:0] c_tile
);
  morphcore_array #(.DIM(4)) u_array (
    .clk(clk), .rst_n(rst_n), .start_valid(start_valid), .start_ready(start_ready),
    .start_mode(start_mode), .k_elements(k_elements), .in_valid(in_valid),
    .in_ready(in_ready), .a_rows(a_rows), .b_cols(b_cols), .out_valid(out_valid),
    .out_ready(out_ready), .c_tile(c_tile)
  );
endmodule
