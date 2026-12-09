module morphcore_sram_feeder (
  input  wire        clk, rst_n,
  input  wire        start,  // One pulse on the accumulator start handshake.
  output wire        req_valid,
  output wire [7:0]  req_addr,
  input  wire        rsp_valid,
  input  wire [31:0] rsp_data,
  output wire        in_valid,
  input  wire        in_ready,
  output logic [63:0] a_rows, b_cols
);
  typedef enum logic [2:0] {IDLE, REQ_A, WAIT_A, REQ_B, WAIT_B, SEND} state_t;
  state_t state_q;
  logic k_q;

  assign req_valid = rst_n && (state_q == REQ_A || state_q == REQ_B);
  assign req_addr = {6'b0, k_q, (state_q == REQ_B)};
  assign in_valid = rst_n && state_q == SEND;

  function automatic [63:0] expand(input [31:0] word);
    for (integer lane = 0; lane < 4; lane = lane + 1)
      expand[16*lane+:16] = {{8{word[8*lane+7]}}, word[8*lane+:8]};
  endfunction

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state_q <= IDLE;
      k_q <= 1'b0;
      a_rows <= '0;
      b_cols <= '0;
    end else begin
      case (state_q)
        IDLE: if (start) begin
          k_q <= 1'b0;
          state_q <= REQ_A;
        end
        REQ_A: state_q <= WAIT_A;
        WAIT_A: if (rsp_valid) begin
          a_rows <= expand(rsp_data);
          state_q <= REQ_B;
        end
        REQ_B: state_q <= WAIT_B;
        WAIT_B: if (rsp_valid) begin
          b_cols <= expand(rsp_data);
          state_q <= SEND;
        end
        SEND: if (in_ready) begin
          k_q <= k_q + 1'b1;
          state_q <= k_q ? IDLE : REQ_A;
        end
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule
