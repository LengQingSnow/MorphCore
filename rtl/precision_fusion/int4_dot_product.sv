module int4_dot_product (
  input  wire        [15:0] a,
  input  wire        [15:0] b,
  output wire signed [15:0] result
);
  wire signed [9:0] term [0:3];

  for (genvar lane = 0; lane < 4; lane = lane + 1) begin : g_lane
    wire signed [8:0] product;
    compute_brick u_brick (
      .a(a[4*lane +: 4]),
      .b(b[4*lane +: 4]),
      .a_signed(1'b1),
      .b_signed(1'b1),
      .product(product)
    );
    assign term[lane] = {product[8], product};
  end

  // Pair sums are in [-112,128]; the final sum is in [-224,256].
  // Keep both adder levels at 10 signed bits before extending to 16.
  wire signed [9:0] sum01 = term[0] + term[1];
  wire signed [9:0] sum23 = term[2] + term[3];
  wire signed [9:0] dot = sum01 + sum23;
  assign result = {{6{dot[9]}}, dot};
endmodule
