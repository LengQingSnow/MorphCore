module morphcore_requant (
  input  wire        clk, rst_n,
  input  wire        in_valid,
  output wire        in_ready,
  input  wire [47:0] in_acc,
  input  wire [31:0] in_bias,
  input  wire        in_relu,
  input  wire [15:0] in_multiplier,
  input  wire [5:0]  in_shift,
  input  wire [1:0]  in_precision,
  output wire        out_valid,
  input  wire        out_ready,
  output logic [48:0] out_score,
  output logic [15:0] out_data
);
  typedef enum logic [3:0] {
    IDLE, BIAS_LOW, BIAS_HIGH, MAG_LOW, MAG_HIGH, MUL_LOW, MUL_HIGH,
    SHIFT_LOW, SHIFT_HIGH, ROUND, CLIP, SEND
  } state_t;
  state_t state_q;
  logic [48:0] acc_q, bias_q, biased_q, magnitude_q;
  logic [64:0] product_q, shifted_q;
  logic [23:0] add_low_q;
  logic carry_q, relu_q, negative_q, round_q, large_q;
  logic [5:0] shift_guard_q;
  logic [3:0] multiply_bit_q;
  logic [1:0] precision_q;
  logic [16:0] rounded_q;

  wire relu_zero = relu_q && biased_q[48];
  wire [48:0] magnitude_bits = relu_zero ? 49'b0 :
                               biased_q[48] ? ~biased_q : biased_q;
  wire [24:0] bias_low = {1'b0, acc_q[23:0]} + {1'b0, bias_q[23:0]};
  wire [24:0] magnitude_low = {1'b0, magnitude_bits[23:0]} + {24'b0, biased_q[48] && !relu_zero};

  // Bit-serial unsigned multiplication. Each step adds magnitude to the
  // high half only if the next multiplier bit is set, then shifts right.
  // Split the add in two cycles to keep each carry chain under 26 bits.
  wire [48:0] addend = product_q[0] ? magnitude_q : 49'b0;
  wire [24:0] product_low = {1'b0, product_q[39:16]} + {1'b0, addend[23:0]};
  wire [25:0] product_high = {1'b0, product_q[64:40]} +
                             {1'b0, addend[48:24]} + {25'b0, carry_q};

  // A single guard bit is enough for round-to-nearest, ties away from zero.
  wire [64:0] truncated = round_q ? shifted_q >> 1 : shifted_q;
  logic [15:0] limit;
  always_comb begin
    case (precision_q)
      2'd0: limit = negative_q ? 16'd8 : 16'd7;
      2'd1: limit = negative_q ? 16'd128 : 16'd127;
      default: limit = negative_q ? 16'd32768 : 16'd32767;
    endcase
  end
  wire [15:0] clamped = large_q || rounded_q > {1'b0, limit} ? limit : rounded_q[15:0];

  assign in_ready = rst_n && state_q == IDLE;
  assign out_valid = rst_n && state_q == SEND;

  always_ff @(posedge clk) begin
    if (!rst_n)
      state_q <= IDLE;
    else begin
      case (state_q)
        IDLE: if (in_valid) begin
          acc_q <= {in_acc[47], in_acc};
          bias_q <= {{17{in_bias[31]}}, in_bias};
          product_q <= {49'b0, in_multiplier};
          relu_q <= in_relu;
          precision_q <= in_precision;
          round_q <= in_shift != 0;
          shift_guard_q <= in_shift == 0 ? 6'd0 : in_shift - 6'd1;
          state_q <= BIAS_LOW;
        end
        BIAS_LOW: begin
          {carry_q, biased_q[23:0]} <= bias_low;
          state_q <= BIAS_HIGH;
        end
        BIAS_HIGH: begin
          biased_q[48:24] <= acc_q[48:24] + bias_q[48:24] + {24'b0, carry_q};
          state_q <= MAG_LOW;
        end
        MAG_LOW: begin
          negative_q <= biased_q[48] && !relu_zero;
          out_score <= relu_zero ? 49'b0 : biased_q;
          {carry_q, magnitude_q[23:0]} <= magnitude_low;
          state_q <= MAG_HIGH;
        end
        MAG_HIGH: begin
          magnitude_q[48:24] <= magnitude_bits[48:24] + {24'b0, carry_q};
          multiply_bit_q <= 4'b0;
          state_q <= MUL_LOW;
        end
        MUL_LOW: begin
          {carry_q, add_low_q} <= product_low;
          state_q <= MUL_HIGH;
        end
        MUL_HIGH: begin
          product_q <= {product_high, add_low_q, product_q[15:1]};
          multiply_bit_q <= multiply_bit_q + 4'd1;
          state_q <= multiply_bit_q == 4'd15 ? SHIFT_LOW : MUL_LOW;
        end
        SHIFT_LOW: begin
          shifted_q <= product_q >> shift_guard_q[2:0];
          state_q <= SHIFT_HIGH;
        end
        SHIFT_HIGH: begin
          shifted_q <= shifted_q >> {shift_guard_q[5:3], 3'b0};
          state_q <= ROUND;
        end
        ROUND: begin
          rounded_q <= {1'b0, truncated[15:0]} + {16'b0, round_q && shifted_q[0]};
          large_q <= |truncated[64:16];
          state_q <= CLIP;
        end
        CLIP: begin
          out_data <= negative_q ? -clamped : clamped;
          state_q <= SEND;
        end
        SEND: if (out_ready) state_q <= IDLE;
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
