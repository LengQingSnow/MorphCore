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
  localparam logic [1:0] INT8 = 2'b01, INT16 = 2'b10, RESERVED = 2'b11;
  logic busy_q;
  logic [15:0] a_q, b_q;
  logic [1:0] mode_q, batch_q;
  logic signed [31:0] acc_q;

  assign in_ready = rst_n & ~busy_q;

  wire int8_job = (mode_q == INT8);
  wire int16_job = (mode_q == INT16);
  wire [3:0] a_batch = a_q[{batch_q, 2'b00} +: 4];
  wire signed [31:0] term [0:3];

  for (genvar j=0; j<4; j=j+1) begin : g_brick
    localparam logic [2:0] J = 3'(j);
    // INT8 order: LL, HL, LH, HH. INT16 order: B0, B1, B2, B3.
    wire [3:0] brick_a = int16_job ? a_batch :
        int8_job ? a_q[4*(j%2) +: 4] : a_q[4*j +: 4];
    wire [3:0] brick_b = int8_job ? b_q[4*(j/2) +: 4] : b_q[4*j +: 4];
    wire a_signed = int16_job ? (batch_q == 2'd3) : (!int8_job || J[0]);
    wire b_signed = int16_job ? (J == 3'd3) : (!int8_job || J[1]);
    wire signed [8:0] product;
    compute_brick u_brick (
      .a(brick_a), .b(brick_b), .a_signed(a_signed), .b_signed(b_signed),
      .product(product)
    );

    wire signed [31:0] extended_product = {{23{product[8]}}, product};
    localparam logic [2:0] INT8_SHIFT = (j == 0) ? 3'd0 :
                                       (j == 3) ? 3'd2 : 3'd1;
    wire [2:0] nibble_shift = int16_job ? ({1'b0,batch_q} + J) :
                                  int8_job ? INT8_SHIFT : 3'd0;
    assign term[j] = extended_product <<< {nibble_shift, 2'b00};
  end

  wire signed [31:0] sum03 = term[0] + term[3];
  wire signed [31:0] sum12 = term[1] + term[2];
  wire signed [31:0] batch_sum = sum03 + sum12;
  wire signed [31:0] accumulated = acc_q + batch_sum;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      busy_q    <= 1'b0;
      a_q       <= 16'b0;
      b_q       <= 16'b0;
      mode_q    <= 2'b0;
      batch_q   <= 2'b0;
      acc_q     <= 32'sd0;
      result    <= 32'sd0;
      out_valid <= 1'b0;
    end else begin
      out_valid <= 1'b0;
      if (!busy_q) begin
        if (in_valid && in_ready) begin // E0
          busy_q  <= 1'b1;
          a_q     <= a;
          b_q     <= b;
          mode_q  <= mode;
          batch_q <= 2'd0;
          acc_q   <= 32'sd0;
        end
      end else if (!int16_job) begin // E1
        result    <= (mode_q == RESERVED) ? 32'sd0 : batch_sum;
        out_valid <= 1'b1;
        busy_q    <= 1'b0;
      end else if (batch_q == 2'd3) begin // E4: old acc + final batch
        result    <= accumulated;
        out_valid <= 1'b1;
        busy_q    <= 1'b0;
      end else begin // E1 through E3
        acc_q   <= accumulated;
        batch_q <= batch_q + 2'd1;
      end
    end
  end
endmodule
