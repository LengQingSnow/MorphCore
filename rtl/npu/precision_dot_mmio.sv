// One PE accepts four signed nibble pairs or one signed byte/halfword pair.
// The bus supplies word-aligned local byte offsets with a one-cycle response.
module precision_dot_mmio (
  input wire clk_i, rst_ni, req_i, we_i,
  input wire [31:0] addr_i, wdata_i,
  input wire [3:0] be_i,
  output wire gnt_o,
  output logic valid_o, err_o,
  output logic [31:0] rdata_o
);
  localparam [31:0] CFG=0, TERM=4, STATUS=8, ACC_LO=12, ACC_HI=16, TERMS=20;
  typedef enum logic [1:0] {IDLE, WAIT_PE, ACCUMULATE} state_t;
  state_t state_q;
  logic [1:0] mode_q, limb_q;
  logic [63:0] accumulator_q;
  logic carry_q;
  logic [31:0] terms_q;
  wire pe_ready, pe_valid;
  wire signed [31:0] product;
  wire idle = (state_q == IDLE);
  wire accepted = req_i && gnt_o;
  assign gnt_o = rst_ni && req_i;

  // Only bits in enabled bytes take part in CFG writes.
  wire [31:0] enabled_data = wdata_i & {{8{be_i[3]}},{8{be_i[2]}},{8{be_i[1]}},{8{be_i[0]}}};
  wire clear = accepted && we_i && addr_i == CFG && be_i[0] && (enabled_data < 3) && idle;
  wire issue = accepted && we_i && addr_i == TERM && (&be_i) && idle && pe_ready;
  reconfigurable_pe_multicycle u_pe (
    .clk(clk_i), .rst_n(rst_ni), .in_valid(issue), .in_ready(pe_ready),
    .mode(mode_q), .a(wdata_i[15:0]), .b(wdata_i[31:16]),
    .out_valid(pe_valid), .result(product)
  );

  // Keep the carry path at 16 bits. Each edge writes a result limb to the top;
  // four rotations restore the original little-endian limb order. The PE result
  // remains stable until the next TERM, so its register is shared here.
  wire [15:0] addend = limb_q == 0 ? product[15:0] :
                      limb_q == 1 ? product[31:16] : {16{product[31]}};
  wire [16:0] limb_sum = {1'b0,accumulator_q[15:0]} + {1'b0,addend} + {16'b0,carry_q};

  always_ff @(posedge clk_i) begin
    if (!rst_ni) begin
      mode_q <= 0;
      state_q <= IDLE;
      accumulator_q <= 0;
      terms_q <= 0;
      limb_q <= 0;
      carry_q <= 0;
      valid_o <= 0;
      err_o <= 0;
      rdata_o <= 0;
    end else begin
      valid_o <= accepted;
      err_o <= 0;
      rdata_o <= 0;
      if (accepted) begin
        if (we_i) begin
          if (!(issue || clear)) err_o <= 1;
        end else case (addr_i)
          CFG: rdata_o <= {30'b0,mode_q};
          STATUS: rdata_o <= {31'b0,!idle};
          ACC_LO: if (idle) rdata_o <= accumulator_q[31:0]; else err_o <= 1;
          ACC_HI: if (idle) rdata_o <= accumulator_q[63:32]; else err_o <= 1;
          TERMS: if (idle) rdata_o <= terms_q; else err_o <= 1;
          default: err_o <= 1;
        endcase
      end
      case (state_q)
        IDLE: begin
          if (clear) begin
            mode_q <= wdata_i[1:0];
            accumulator_q <= 0;
            terms_q <= 0;
          end else if (issue)
            state_q <= WAIT_PE;
        end
        WAIT_PE: if (pe_valid) begin
          limb_q <= 0;
          carry_q <= 0;
          state_q <= ACCUMULATE;
        end
        ACCUMULATE: begin
          accumulator_q <= {limb_sum[15:0],accumulator_q[63:16]};
          carry_q <= limb_sum[16];
          limb_q <= limb_q + 1'b1;
          if (limb_q == 3) begin
            terms_q <= terms_q + 1'b1;
            state_q <= IDLE;
          end
        end
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
