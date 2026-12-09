// Global MMIO target for the operator engine, the precision-dot PE and counters.
// Each accepted bus request has exactly one response. Read data is valid with valid_o.
module morphcore_npu_device (
  input wire clk_i, rst_ni, req_i, we_i,
  input wire [31:0] addr_i, wdata_i, input wire [3:0] be_i,
  output wire gnt_o, valid_o, err_o, output wire [31:0] rdata_o,
  input wire [31:0] total_cycles_i, dma_bytes_i, bus_wait_i,
  output wire npu_done_o,
  output wire mem_req_o, output wire [31:0] mem_addr_o,
  input wire mem_gnt_i, mem_valid_i, mem_err_i, input wire [31:0] mem_rdata_i
);
  import morphcore_map_pkg::*;
  typedef enum logic [1:0] {IDLE, COMMAND, DOT, LOCAL} owner_t;
  owner_t owner_q;
  wire aligned = addr_i[1:0] == 0;
  wire command_window = addr_i >= NPU_BASE && addr_i < NPU_BASE+NPU_SIZE;
  wire result_window = addr_i >= OUTPUT_BASE && addr_i < OUTPUT_BASE+OUTPUT_SIZE;
  wire [31:0] offset = addr_i-NPU_BASE;
  wire dot_window = command_window && offset[10:6] == 5'h4;
  wire counter_window = command_window && offset[10:5] == 6'h10;
  wire command_select = aligned && (result_window || (command_window && !dot_window && !counter_window));
  wire dot_select = aligned && dot_window;
  wire allowed = rst_ni && req_i && owner_q == IDLE;

  wire cmd_ready, cmd_valid, cmd_error, dot_grant, dot_valid, dot_error;
  wire [31:0] cmd_rdata, dot_rdata;
  wire job_busy, retire_ok, retire_err, gemm;
  wire [10:0] m, n;
  wire [9:0] k;
  wire retire_gemm = retire_ok && gemm;
  assign npu_done_o = rst_ni && (retire_ok || retire_err);
  logic [31:0] busy_cycles_q, memory_wait_q, retired_macs_q, good_q, bad_q;

  // Compute M*N*K with a shared shift-and-add unit after successful GEMM retirement.
  // This avoids putting two multipliers on the datapath. Only the MAC counter read
  // and the next START wait until the short accounting operation completes.
  typedef enum logic [1:0] {MATH_IDLE, TIMES_N, TIMES_K, COMMIT} multiply_t;
  multiply_t multiply_q;
  logic [31:0] partial_q, multiplicand_q;
  logic [10:0] multiplier_q;
  logic [9:0] saved_k_q;
  wire [31:0] next_partial = partial_q + (multiplier_q[0] ? multiplicand_q : 32'b0);
  wire accounting = multiply_q != MATH_IDLE || retire_gemm;
  wire stall_accounting = accounting && command_window &&
    ((!we_i && offset == 32'h20c) || (we_i && offset == 0 && be_i[0] && wdata_i[0]));
  wire offer = allowed && !stall_accounting;
  wire cmd_offer = offer && command_select;
  wire [31:0] cmd_offset = result_window ? 32'h420 + (addr_i-OUTPUT_BASE) : offset;
  wire cmd_mem_req, cmd_mem_grant, cmd_mem_ready;
  logic mem_pending_q, hold_valid_q, hold_err_q;
  logic [31:0] hold_data_q;
  assign mem_req_o = cmd_mem_req && !mem_pending_q && !hold_valid_q;
  assign cmd_mem_grant = mem_req_o && mem_gnt_i;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      mem_pending_q <= 0;
      hold_valid_q <= 0;
      hold_err_q <= 0;
      hold_data_q <= 0;
    end else begin
      if (cmd_mem_grant) mem_pending_q <= 1;
      if (hold_valid_q && cmd_mem_ready) hold_valid_q <= 0;
      if (mem_valid_i && (mem_pending_q || cmd_mem_grant)) begin
        mem_pending_q <= 0;
        hold_valid_q <= 1;
        hold_err_q <= mem_err_i;
        hold_data_q <= mem_rdata_i;
      end
    end
  end
  wire command_response_ready = (owner_q == COMMAND);
  morphcore_npu_command_observed cmd (
    .clk(clk_i),.rst_n(rst_ni),.req_valid(cmd_offer),.req_write(we_i),.req_addr(cmd_offset),
    .req_wdata(wdata_i),.req_wstrb(be_i),.req_ready(cmd_ready),.rsp_valid(cmd_valid),
    .rsp_ready(command_response_ready),.rsp_error(cmd_error),.rsp_rdata(cmd_rdata),
    .mem_req_valid(cmd_mem_req),.mem_req_ready(cmd_mem_grant),.mem_req_addr(mem_addr_o),
    .mem_rsp_valid(hold_valid_q),.mem_rsp_error(hold_err_q),.mem_rsp_data(hold_data_q),
    .mem_rsp_ready(cmd_mem_ready),.busy_o(job_busy),.retire_ok_o(retire_ok),
    .retire_err_o(retire_err),.gemm_o(gemm),.m_o(m),.n_o(n),.k_o(k)
  );
  precision_dot_mmio dot (
    .clk_i,.rst_ni,.req_i(offer && dot_select),.we_i,.addr_i({26'b0,addr_i[5:0]}),
    .wdata_i,.be_i,.gnt_o(dot_grant),.valid_o(dot_valid),.err_o(dot_error),.rdata_o(dot_rdata)
  );

  logic [31:0] counter_value, local_data_q;
  logic local_err_q;
  always @* begin
    case (addr_i[4:2])
      0: counter_value = total_cycles_i;
      1: counter_value = busy_cycles_q;
      2: counter_value = memory_wait_q;
      3: counter_value = retired_macs_q;
      4: counter_value = dma_bytes_i;
      5: counter_value = bus_wait_i;
      6: counter_value = good_q;
      7: counter_value = bad_q;
    endcase
  end
  assign gnt_o = offer && (command_select ? cmd_ready : dot_select ? dot_grant : 1'b1);
  assign valid_o = rst_ni && ((owner_q==LOCAL) || (owner_q==COMMAND && cmd_valid) ||
                               (owner_q==DOT && dot_valid));
  assign err_o = valid_o && (owner_q==LOCAL ? local_err_q : owner_q==COMMAND ? cmd_error : dot_error);
  assign rdata_o = !valid_o || err_o ? 32'b0 : owner_q==LOCAL ? local_data_q :
                         owner_q==COMMAND ? cmd_rdata : dot_rdata;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      owner_q <= IDLE;
      local_data_q <= 0;
      local_err_q <= 0;
      busy_cycles_q <= 0;
      memory_wait_q <= 0;
      good_q <= 0;
      bad_q <= 0;
      retired_macs_q <= 0;
      multiply_q <= MATH_IDLE;
      partial_q <= 0;
      multiplicand_q <= 0;
      multiplier_q <= 0;
      saved_k_q <= 0;
    end else begin
      if (valid_o) owner_q <= IDLE;
      if (gnt_o) begin
        if (command_select) owner_q <= COMMAND;
        else if (dot_select) owner_q <= DOT;
        else begin
          owner_q <= LOCAL;
          local_err_q <= !aligned || !counter_window || we_i;
          local_data_q <= counter_value;
        end
      end
      if (job_busy) busy_cycles_q <= busy_cycles_q + 1'b1;
      if ((mem_req_o && !mem_gnt_i) || (mem_pending_q && !mem_valid_i))
        memory_wait_q <= memory_wait_q + 1'b1;
      if (retire_ok) good_q <= good_q + 1'b1;
      if (retire_err) bad_q <= bad_q + 1'b1;
      case (multiply_q)
        MATH_IDLE: if (retire_gemm) begin
          multiplicand_q <= {21'd0,m};
          multiplier_q <= n;
          saved_k_q <= k;
          partial_q <= 0;
          multiply_q <= TIMES_N;
        end
        TIMES_N, TIMES_K: begin
          partial_q <= next_partial;
          multiplicand_q <= multiplicand_q << 1;
          multiplier_q <= multiplier_q >> 1;
          if (multiplier_q[10:1] == 0) begin
            if (multiply_q == TIMES_N) begin
              multiplicand_q <= next_partial;
              multiplier_q <= {1'b0,saved_k_q};
              partial_q <= 0;
              multiply_q <= TIMES_K;
            end else multiply_q <= COMMIT;
          end
        end
        COMMIT: begin
          retired_macs_q <= retired_macs_q + partial_q;
          multiply_q <= MATH_IDLE;
        end
      endcase
    end
  end
endmodule
