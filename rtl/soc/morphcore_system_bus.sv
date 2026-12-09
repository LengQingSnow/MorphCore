// Host 0 = Ibex instruction, 1 = Ibex data, 2 = DMA. Target 0/1/2 = ROM/RAM/IO.
// One outstanding transaction. A host transfer is accepted on req & gnt.
module morphcore_system_bus #(
  parameter logic [31:0] ROM_BASE = 32'h0000_0000,
  parameter logic [31:0] RAM_BASE = 32'h1000_0000,
  parameter logic [31:0] IO_BASE  = 32'h2000_0000,
  parameter logic [31:0] ROM_BYTES = 4096, RAM_BYTES = 4096,
  parameter int IO_COUNT = 1,
  parameter logic [IO_COUNT*32-1:0] IO_BASES = IO_BASE, IO_SIZES = 32'd4096
)(
  input logic clk_i, rst_ni,
  input logic [2:0] h_req_i, h_we_i,
  input logic [2:0][31:0] h_addr_i, h_wdata_i,
  input logic [2:0][3:0] h_be_i,
  output logic [2:0] h_gnt_o, h_valid_o, h_err_o,
  output logic [2:0][31:0] h_rdata_o,
  output logic [2:0] d_req_o,
  output logic d_we_o, output logic [31:0] d_addr_o, d_wdata_o,
  output logic [3:0] d_be_o,
  input logic [2:0] d_gnt_i, d_valid_i, d_err_i,
  input logic [2:0][31:0] d_rdata_i
);
  localparam logic [1:0] Rom=0, Ram=1, Io=2, Invalid=3;
  typedef enum logic [1:0] {Idle, Issue, WaitRsp, Reject} state_t;
  state_t state_q;
  logic [1:0] first_q, owner_q, target_q;
  logic [1:0] selected, decoded;

  function automatic logic [1:0] next_host(input logic [1:0] h);
    return (h == 2) ? 0 : h + 1'b1;
  endfunction

  // Examine each host once, starting after the previous winner.
  assign selected = h_req_i[first_q] ? first_q :
                    h_req_i[next_host(first_q)] ? next_host(first_q) : next_host(next_host(first_q));
  wire [31:0] addr = h_addr_i[selected];
  function automatic logic [1:0] decode_target(input logic [31:0] a, input logic wr, fetch);
    if (a[1:0] != 0) return Invalid;
    if (a-ROM_BASE < ROM_BYTES) return wr ? Invalid : Rom;
    if (a-RAM_BASE < RAM_BYTES) return (fetch && wr) ? Invalid : Ram;
    for (int i=0; i<IO_COUNT; i++) begin
      if (a-IO_BASES[32*i+:32] < IO_SIZES[32*i+:32])
        return fetch ? Invalid : Io;
    end
    return Invalid;
  endfunction
  assign decoded = decode_target(addr, h_we_i[selected], selected == 0);
  wire accepted = rst_ni && state_q == Idle && (|h_req_i);
  assign h_gnt_o = accepted ? (3'b001 << selected) : '0;
  assign d_req_o = (rst_ni && state_q == Issue) ? (3'b001 << target_q) : '0;

  // target_q is always a real device in Issue/WaitRsp, including for same-cycle slave responses.
  wire issued = (state_q == Issue) && d_gnt_i[target_q];
  wire returned = ((state_q == WaitRsp) || issued) && d_valid_i[target_q];
  wire responding = rst_ni && ((state_q == Reject) || returned);
  wire failed = (state_q == Reject) || d_err_i[target_q];
  assign h_valid_o = responding ? (3'b001 << owner_q) : '0;
  assign h_err_o = failed ? h_valid_o : '0;
  for (genvar h = 0; h < 3; h++) begin : gen_return
    assign h_rdata_o[h] = (h_valid_o[h] && !failed) ? d_rdata_i[target_q] : '0;
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= Idle;
      first_q <= 0;
      owner_q <= 0;
      target_q <= 0;
      d_addr_o <= 0;
      d_wdata_o <= 0;
      d_we_o <= 0;
      d_be_o <= 0;
    end else case (state_q)
      Idle: if (accepted) begin
        owner_q <= selected;
        first_q <= next_host(selected);
        target_q <= decoded;
        d_addr_o <= addr;
        d_wdata_o <= h_wdata_i[selected];
        d_be_o <= h_be_i[selected];
        d_we_o <= h_we_i[selected];
        state_q <= (decoded == Invalid) ? Reject : Issue;
      end
      Issue: if (issued) begin
        if (returned) state_q <= Idle;
        else state_q <= WaitRsp;
      end
      WaitRsp: if (returned) state_q <= Idle;
      Reject: state_q <= Idle;
    endcase
  end
endmodule
