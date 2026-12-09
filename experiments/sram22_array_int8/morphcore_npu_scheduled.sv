module morphcore_npu_scheduled (
  input  wire        clk, rst_n,
  input  wire        req_valid,
  output wire        req_ready,
  input  wire        req_write,
  input  wire [31:0] req_addr, req_wdata,
  input  wire [3:0]  req_wstrb,
  output wire        rsp_valid,
  input  wire        rsp_ready,
  output wire [31:0] rsp_rdata,
  output wire        rsp_error,

  input  wire        job_valid,
  output wire        job_ready,
  input  wire [31:0] job_src_addr,
  output wire        job_busy, job_done, job_error,
  output wire        result_valid,
  input  wire        result_ready,
  output wire        result_tile,
  output wire [3:0]  result_lane,
  output wire [31:0] result_data
);
  logic host_pending_q;
  wire scheduler_ready;
  wire sched_req_valid, sched_rsp_ready, sched_req_write;
  wire [31:0] sched_req_addr, sched_req_data;
  wire sub_req_ready, sub_rsp_valid, sub_rsp_error;
  wire [31:0] sub_rsp_data;

  // Preload through the host port. Once a job starts, the scheduler owns the bus.
  // A job waits for an outstanding host response and gives tied requests to the host.
  wire can_start = rst_n && !host_pending_q && !req_valid;
  assign job_ready = scheduler_ready && can_start;
  assign req_ready = rst_n && !job_busy && !host_pending_q && sub_req_ready;
  assign rsp_valid = rst_n && !job_busy && host_pending_q && sub_rsp_valid;
  assign rsp_rdata = sub_rsp_data;
  assign rsp_error = sub_rsp_error;

  always_ff @(posedge clk) begin
    if (!rst_n) host_pending_q <= 1'b0;
    else if (req_valid && req_ready) host_pending_q <= 1'b1;
    else if (rsp_valid && rsp_ready) host_pending_q <= 1'b0;
  end

  morphcore_tile_scheduler u_scheduler (
    .clk(clk), .rst_n(rst_n), .job_valid(job_valid && can_start),
    .job_ready(scheduler_ready), .job_busy(job_busy), .job_src_addr(job_src_addr),
    .job_done(job_done), .job_error(job_error),
    .bus_req_valid(sched_req_valid), .bus_req_ready(job_busy && sub_req_ready),
    .bus_req_write(sched_req_write), .bus_req_addr(sched_req_addr), .bus_req_data(sched_req_data),
    .bus_rsp_valid(job_busy && sub_rsp_valid), .bus_rsp_error(sub_rsp_error),
    .bus_rsp_data(sub_rsp_data), .bus_rsp_ready(sched_rsp_ready),
    .result_valid(result_valid), .result_ready(result_ready),
    .result_tile(result_tile), .result_lane(result_lane), .result_data(result_data)
  );

  morphcore_npu_subsystem #(.DOUBLE_BUFFER(1'b1)) u_subsystem (
    .clk(clk), .rst_n(rst_n),
    .req_valid(job_busy ? sched_req_valid : req_valid && !host_pending_q),
    .req_ready(sub_req_ready),
    .req_write(job_busy ? sched_req_write : req_write),
    .req_addr(job_busy ? sched_req_addr : req_addr),
    .req_wdata(job_busy ? sched_req_data : req_wdata),
    .req_wstrb(job_busy ? 4'hf : req_wstrb),
    .rsp_valid(sub_rsp_valid),
    .rsp_ready(job_busy ? sched_rsp_ready : host_pending_q && rsp_ready),
    .rsp_rdata(sub_rsp_data), .rsp_error(sub_rsp_error)
  );
endmodule
