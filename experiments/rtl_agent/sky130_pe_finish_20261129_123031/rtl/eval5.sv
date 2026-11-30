module compute_brick (
  input  wire [3:0] a, b,
  input  wire       a_signed, b_signed,
  output wire signed [8:0] product
);
  wire signed [4:0] aa = {a[3] & a_signed, a};
  wire signed [4:0] bb = {b[3] & b_signed, b};
  assign product = aa * bb;
endmodule

module reconfigurable_pe_multicycle (
  input  wire               clk,
  input  wire               rst_n,
  input  wire               in_valid,
  input  wire        [15:0] a,
  input  wire        [15:0] b,
  input  wire        [1:0]  mode,
  output wire               in_ready,
  output logic              out_valid,
  output logic signed [31:0] result
);
  logic busy_q, word_q, byte_q, dot_q, zero_q;
  logic [2:0] phase_q;
  logic [15:0] a_q, b_q;
  logic signed [15:0] carry_q;
  logic [11:0] low_q;
  wire take = in_valid & in_ready;
  wire byte_in = mode == 2'b01;
  wire word_in = mode == 2'b10;
  wire last = phase_q[2];
  wire finish = busy_q & (~word_q | last);
  assign in_ready = rst_n & ~busy_q;

  wire signed [8:0] p [0:3];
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

  wire signed [19:0] t0 = {{11{p[0][8]}}, p[0]};
  wire signed [19:0] t1 = dot_q ? {{11{p[1][8]}}, p[1]} :
                                         {{7{p[1][8]}}, p[1], 4'b0};
  wire signed [19:0] t2 = dot_q ? {{11{p[2][8]}}, p[2]} :
                         byte_q ? {{7{p[2][8]}}, p[2], 4'b0} :
                                    {{3{p[2][8]}}, p[2], 8'b0};
  wire signed [19:0] t3 = dot_q ? {{11{p[3][8]}}, p[3]} :
                         byte_q ? {{3{p[3][8]}}, p[3], 8'b0} :
                                    {p[3][7:0], 12'b0};
  wire signed [15:0] active_carry = carry_q & {16{phase_q[0]}};
  wire signed [19:0] c = {{4{active_carry[15]}}, active_carry};
  wire signed [19:0] row = (t0 + t1) + (t2 + t3) + c;

  // Each wide step emits a low digit and feeds the upper bits back as
  // the signed carry into the next radix-16 digit.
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
                  word_q ? {row, low_q} : {{12{row[19]}}, row};
    end
  end
endmodule
