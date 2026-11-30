module compute_brick (
  input  wire [3:0] a, b,
  input  wire       a_signed, b_signed,
  output wire [7:0] product
);
  wire [3:0] pp [0:3];
  for (genvar i=0; i<4; i=i+1) begin : g_row
    for (genvar j=0; j<4; j=j+1) begin : g_col
      assign pp[i][j] = (a[i] & b[j]) ^
                        ((i == 3) & a_signed) ^ ((j == 3) & b_signed);
    end
  end
  function automatic [1:0] fa(input x, y, z);
    fa = {(x & y) | ((x | y) & z), x ^ y ^ z};
  endfunction
  function automatic [1:0] ha(input x, y);
    ha = {x & y, x ^ y};
  endfunction
  wire h3, h4, h5, s3a, s4a;
  wire c4, c5, c6, s2, s3, s4, s5;
  assign {h3, s2} = ha(pp[0][2], pp[1][1]);
  assign {h4, s3a} = ha(pp[0][3], pp[3][0]);
  assign {h5, s4a} = ha(pp[1][3], pp[3][1]);
  assign {c4, s3} = fa(s3a, pp[1][2], pp[2][1]);
  assign {c5, s4} = fa(s4a, pp[2][2], h4);
  assign {c6, s5} = fa(pp[2][3], pp[3][2], h5);
  wire [6:0] ps = {pp[3][3], s5, s4, s3, s2, pp[0][1], pp[0][0]};
  wire [6:0] pc = {c6, c5, c4, h3, pp[2][0], pp[1][0], 1'b0};
  assign product = {1'b0, ps} + {1'b0, pc};
endmodule

module reconfigurable_pe_multicycle (
  input  wire               clk,
  input  wire               rst_n,
  input  wire               in_valid,
  input  wire        [15:0]  a,
  input  wire        [15:0]  b,
  input  wire        [1:0]  mode,
  output wire               in_ready,
  output logic              out_valid,
  output logic signed [31:0] result
);
  logic busy_q, word_q, byte_q, dot_q, zero_q;
  logic [2:0] phase_q;
  logic [15:0] a_q, b_q;
  logic [15:0] carry_q;
  logic [11:0] low_q;
  wire take = in_valid & in_ready;
  wire byte_in = mode == 2'b01;
  wire word_in = mode == 2'b10;
  wire last = phase_q[2];
  wire finish = busy_q & (~word_q | last);
  assign in_ready = rst_n & ~busy_q;

  wire [7:0] p [0:3];
  for (genvar j=0; j<4; j=j+1) begin : g_brick
    wire [3:0] aa = (j == 0) ? a_q[3:0] :
                    word_q ? a_q[3:0] : a_q[4*j +: 4];
    wire sa = dot_q | (word_q & last) | ((j%2 == 1) & byte_q);
    wire sb = dot_q | ((j == 3) & word_q) | ((j >= 2) & byte_q);
    compute_brick u_brick (
      .a(aa), .b(b_q[4*j +: 4]), .a_signed(sa), .b_signed(sb),
      .product(p[j])
    );
  end

  // Complementing negative partial products encodes each product with
  // a constant positive bias. Keep those biases through the carry chain.
  // Per result, subtract 448, 32512 or 0x7fff0000, respectively.
  // Modulo the result width these are a single add bit and a sign flip.
  wire [19:0] bias = {11'b0, byte_q, 1'b0, dot_q, 1'b0, (word_q & last), 4'b0};
  wire [19:0] c = {4'b0, carry_q & {16{phase_q[0]}}};
  wire [19:0] t [0:3];
  for (genvar j=0; j<4; j=j+1) begin : g_align
    localparam integer BSHIFT = (j == 0) ? 0 : (j == 3) ? 8 : 4;
    if (j==0) begin : g_fixed
      assign t[j] = {12'b0, p[j]};
    end else begin : g_mux
      assign t[j] = ({20{dot_q}} & {12'b0, p[j]}) |
                    ({20{byte_q}} & ({12'b0, p[j]} << BSHIFT)) |
                    ({20{word_q}} & ({12'b0, p[j]} << (4*j)));
    end
  end
  wire [19:0] row = t[0] + t[1] + t[2] + t[3] + c + bias;

  always_ff @(posedge clk) begin
    a_q <= busy_q ? {4'b0, a_q[15:4]} :
                    {byte_in ? a[7:0] : a[15:8], a[7:0]};
    if (!busy_q) begin
      b_q <= byte_in ? {b[7:4], b[7:4], b[3:0], b[3:0]} : b;
      word_q <= word_in;
      byte_q <= byte_in;
      dot_q <= mode == 2'b00;
      zero_q <= mode == 2'b11;
    end

    phase_q <= {phase_q[1:0], word_q & busy_q} & {3{busy_q}};
    carry_q <= row[19:4];
    low_q <= {row[3:0], low_q[11:4]};

    if (!rst_n) begin
      busy_q <= 1'b0;
      out_valid <= 1'b0;
      result <= 32'sd0;
    end else begin
      busy_q <= (busy_q & ~finish) | take;
      out_valid <= finish;
      if (finish)
        result <= zero_q ? 32'sd0 :
                  word_q ? {~row[19], row[18:0], low_q} :
                  byte_q ? {{17{~row[15]}}, row[14:0]} :
                           {{23{~row[9]}}, row[8:0]};
    end
  end
endmodule
