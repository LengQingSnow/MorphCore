module reconfigurable_pe (
  input  wire        [15:0] a,
  input  wire        [15:0] b,
  input  wire        [1:0]  mode,
  output wire signed [31:0] result
);
  wire int8_mode = (mode == 2'b01);
  wire signed [8:0] pp0, pp1, pp2, pp3;

  // INT4 uses lane pairs 0, 1, 2, 3 (all signed).
  // INT8 uses LL, HL, LH, HH (signed flags 00, 10, 01, 11).
  compute_brick u_brick0 (
    .a(a[3:0]), .b(b[3:0]),
    .a_signed(!int8_mode), .b_signed(!int8_mode), .product(pp0)
  );
  compute_brick u_brick1 (
    .a(a[7:4]), .b(int8_mode ? b[3:0] : b[7:4]),
    .a_signed(1'b1), .b_signed(!int8_mode), .product(pp1)
  );
  compute_brick u_brick2 (
    .a(int8_mode ? a[3:0] : a[11:8]), .b(int8_mode ? b[7:4] : b[11:8]),
    .a_signed(!int8_mode), .b_signed(1'b1), .product(pp2)
  );
  compute_brick u_brick3 (
    .a(int8_mode ? a[7:4] : a[15:12]), .b(int8_mode ? b[7:4] : b[15:12]),
    .a_signed(1'b1), .b_signed(1'b1), .product(pp3)
  );

  // Extend every product before applying the fixed INT8 shifts (0/4/4/8).
  wire signed [15:0] ext0 = {{7{pp0[8]}}, pp0};
  wire signed [15:0] ext1 = {{7{pp1[8]}}, pp1};
  wire signed [15:0] ext2 = {{7{pp2[8]}}, pp2};
  wire signed [15:0] ext3 = {{7{pp3[8]}}, pp3};
  wire signed [15:0] term1 = int8_mode ? (ext1 <<< 4) : ext1;
  wire signed [15:0] term2 = int8_mode ? (ext2 <<< 4) : ext2;
  wire signed [15:0] term3 = int8_mode ? (ext3 <<< 8) : ext3;

  // Both active modes use this one two-level adder tree.
  wire signed [15:0] sum03 = ext0 + term3;
  wire signed [15:0] sum12 = term1 + term2;
  wire signed [15:0] total = sum03 + sum12;
  assign result = mode[1] ? 32'sd0 : {{16{total[15]}}, total};
endmodule
