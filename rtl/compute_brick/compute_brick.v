module compute_brick (
  input  wire [3:0] a,
  input  wire [3:0] b,
  input  wire       a_signed,
  input  wire       b_signed,
  output wire signed [8:0] product
);
  // Combinational 4x4 partial product. Each flag independently enables
  // two's-complement interpretation for its operand. The signed 9-bit
  // output spans all modes, including UU 225 and mixed -120.
  wire neg_a = a_signed & a[3];
  wire neg_b = b_signed & b[3];
  wire [7:0] unsigned_product = a * b;

  // (a - 16*neg_a)*(b - 16*neg_b), evaluated modulo 512.
  // Terms are nine bits before shifting/subtraction; no wider multiplier.
  wire [8:0] correction_a = neg_a ? {1'b0, b, 4'b0} : 9'd0;
  wire [8:0] correction_b = neg_b ? {1'b0, a, 4'b0} : 9'd0;
  wire [8:0] correction_both = {neg_a & neg_b, 8'b0};
  assign product = {1'b0, unsigned_product}
                   - correction_a - correction_b + correction_both;
endmodule
