module int8_partial_product_fusion (
  input  wire        [7:0]  a,
  input  wire        [7:0]  b,
  output wire signed [15:0] result
);
  wire signed [8:0] pp_ll, pp_hl, pp_lh, pp_hh;

  // A low * B low: (0,0), weight 2**0.
  compute_brick u_ll (
    .a(a[3:0]), .b(b[3:0]),
    .a_signed(1'b0), .b_signed(1'b0), .product(pp_ll)
  );
  // A high * B low: (1,0), weight 2**4.
  compute_brick u_hl (
    .a(a[7:4]), .b(b[3:0]),
    .a_signed(1'b1), .b_signed(1'b0), .product(pp_hl)
  );
  // A low * B high: (0,1), weight 2**4.
  compute_brick u_lh (
    .a(a[3:0]), .b(b[7:4]),
    .a_signed(1'b0), .b_signed(1'b1), .product(pp_lh)
  );
  // A high * B high: (1,1), weight 2**8.
  compute_brick u_hh (
    .a(a[7:4]), .b(b[7:4]),
    .a_signed(1'b1), .b_signed(1'b1), .product(pp_hh)
  );

  // Sign-extend before shifting to keep every weighted term at 16 bits.
  wire signed [15:0] ext_ll = {{7{pp_ll[8]}}, pp_ll};
  wire signed [15:0] ext_hl = {{7{pp_hl[8]}}, pp_hl};
  wire signed [15:0] ext_lh = {{7{pp_lh[8]}}, pp_lh};
  wire signed [15:0] ext_hh = {{7{pp_hh[8]}}, pp_hh};

  wire signed [15:0] weighted_ll = ext_ll <<< 0;
  wire signed [15:0] weighted_hl = ext_hl <<< 4;
  wire signed [15:0] weighted_lh = ext_lh <<< 4;
  wire signed [15:0] weighted_hh = ext_hh <<< 8;
  assign result = (weighted_ll + weighted_hh) + (weighted_hl + weighted_lh);
endmodule
