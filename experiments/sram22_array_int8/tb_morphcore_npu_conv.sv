module tb_morphcore_npu_conv;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst_n = 0, job_valid = 0;
  wire job_ready, job_busy, job_done, job_error;
  reg [1:0] job_op, job_precision;
  reg [7:0] job_h, job_w;
  reg [9:0] job_cin;
  reg [10:0] job_cout;
  reg job_stride2, job_pad, job_bias, job_relu;
  reg [15:0] job_multiplier;
  reg [5:0] job_shift;
  reg [31:0] job_input_base, job_weight_base;
  wire [7:0] output_h, output_w;
  wire mem_req_valid, mem_rsp_ready, mem_req_ready;
  wire [31:0] mem_req_addr;
  reg mem_rsp_valid = 0, mem_rsp_error = 0;
  reg [31:0] mem_rsp_data;
  reg host_req_valid = 0, host_req_write = 0, host_rsp_ready = 0;
  reg [7:0] host_req_addr;
  reg [31:0] host_req_wdata;
  reg [3:0] host_req_wstrb = 4'hf;
  wire host_req_ready, host_rsp_valid, host_rsp_error;
  wire [31:0] host_rsp_rdata;
  morphcore_npu_conv dut (.*);

  integer test_id = 0;
  integer cycles = 0, requests = 0, pending = -1;
  reg [31:0] address_q;
  reg inject_error = 0;
  assign mem_req_ready = cycles % 5 != 0 && pending < 0 && !mem_rsp_valid;

  function automatic integer image(input integer y, x, c);
    if (test_id == 4) image = -128 + (11*y + 3*x + c) % 31;
    else if (test_id == 5) image = c == 0 ? -(3 + (y+x)%2) :
                                   c == 1 ? 2 + (y+x)%2 : (y+x)%2 - 1;
    else image = (y*11 + x*5 + c*3 + test_id*7) % 27 - 13;
  endfunction

  function automatic [7:0] memory_byte(input [31:0] addr);
    integer i, kernel, ci, co, tap;
    begin
      // Poison unused lanes. Only the hardware knows which real bytes to use.
      memory_byte = 8'had;
      if (addr >= job_input_base && addr < job_input_base + job_h*job_w*job_cin) begin
        i = addr - job_input_base;
        memory_byte = 8'(image(i / (job_w*job_cin), (i/job_cin) % job_w, i % job_cin));
      end else if (job_op < 2) begin
        kernel = job_op == 0 ? 1 : 3;
        if (addr >= job_weight_base && addr < job_weight_base + kernel*kernel*job_cin*job_cout) begin
          i = addr - job_weight_base;
          co = i % job_cout;
          ci = (i/job_cout) % job_cin;
          tap = i/(job_cout*job_cin);
          memory_byte = 8'((tap/kernel*7 + tap%kernel*3 + ci*5 + co*11 + test_id) % 17 - 8);
        end
      end
    end
  endfunction

  logic previous_req_stalled;
  logic [31:0] previous_addr;
  always @(posedge clk) begin
    if (!rst_n) begin
      previous_req_stalled <= 0;
      cycles <= 0;
      requests <= 0;
      pending <= -1;
      mem_rsp_valid <= 0;
      mem_rsp_error <= 0;
    end else begin
      cycles <= cycles + 1;
      if (previous_req_stalled && (!mem_req_valid || mem_req_addr !== previous_addr))
        $fatal(1,"External request changed under backpressure");
      previous_req_stalled <= mem_req_valid && !mem_req_ready;
      previous_addr <= mem_req_addr;
      if (mem_req_valid && mem_req_ready) begin
        if (mem_req_addr[1:0] != 0 ||
            !(((mem_req_addr | 32'd3) >= job_input_base &&
               mem_req_addr < job_input_base + job_h*job_w*job_cin) ||
              (job_op < 2 && (mem_req_addr | 32'd3) >= job_weight_base &&
               mem_req_addr < job_weight_base + (job_op == 0 ? 1 : 9)*job_cin*job_cout)))
          $fatal(1,"Invalid physical word read %h in case %0d", mem_req_addr, test_id);
        address_q <= mem_req_addr;
        pending <= 1 + cycles % 3;
        requests <= requests + 1;
      end else if (pending == 0) begin
        for (integer lane = 0; lane < 4; lane = lane + 1)
          mem_rsp_data[8*lane+:8] <= memory_byte(address_q + 32'(lane));
        mem_rsp_valid <= 1;
        mem_rsp_error <= inject_error;
        pending <= -1;
      end else if (pending > 0)
        pending <= pending - 1;
      if (mem_rsp_valid && mem_rsp_ready) begin
        mem_rsp_valid <= 0;
        mem_rsp_error <= 0;
      end
    end
  end

  task automatic host(input bit wr, input integer addr, input [31:0] wd, output reg [31:0] rd);
    @(negedge clk);
    host_req_write = wr;
    host_req_addr = 8'(addr);
    host_req_wdata = wd;
    host_req_valid = 1;
    #1;
    while (!host_req_ready) @(negedge clk);
    @(negedge clk);
    host_req_valid = 0;
    while (!host_rsp_valid) @(negedge clk);
    rd = host_rsp_rdata;
    repeat (2) begin
      @(negedge clk);
      if (!host_rsp_valid || host_rsp_error || host_rsp_rdata !== rd)
        $fatal(1,"Bad host response at word %0d", addr);
    end
    host_rsp_ready = 1;
    @(negedge clk);
    host_rsp_ready = 0;
  endtask

  task automatic launch;
    @(negedge clk);
    while (!job_ready) @(negedge clk);
    job_valid = 1;
    @(negedge clk);
    job_valid = 0;
    if (!job_busy || host_req_ready || job_done || job_error)
      $fatal(1,"Invalid status at job start");
  endtask

  task automatic run_case(input integer id, op, h, w, ci, co, bits, multiplier, shift,
                          input bit stride2, pad, bias, relu,
                          input integer exp_h, exp_w, exp_reads);
    reg [31:0] readback;
    integer words, reads_before;
    test_id = id;
    job_op = 2'(op); job_precision = bits == 4 ? 2'd0 : bits == 8 ? 2'd1 : 2'd2;
    job_h = 8'(h); job_w = 8'(w); job_cin = 10'(ci); job_cout = 11'(co);
    job_stride2 = stride2; job_pad = pad; job_bias = bias; job_relu = relu;
    job_multiplier = 16'(multiplier); job_shift = 6'(shift);
    job_input_base = 32'h1001 + 32'(id%3); job_weight_base = 32'h2003 - 32'(id%3);
    if (bias)
      for (integer col = 0; col < co; col = col + 1)
        host(1, 255-col, 32'(col*9-11), readback);
    host(1, 8, 32'hffffffff, readback);
    reads_before = requests;
    launch();
    while (!job_done && !job_error) @(negedge clk);
    if (job_error || job_busy || output_h !== 8'(exp_h) || output_w !== 8'(exp_w))
      $fatal(1,"Case %0d failed, observed shape %0dx%0d", id, output_h, output_w);
    if (requests-reads_before != exp_reads)
      $fatal(1,"Case %0d physical reads %0d vs %0d", id, requests-reads_before, exp_reads);
    $display("CNN_CASE %0d %0d %0d %0d",id,output_h,output_w,requests-reads_before);
    words = exp_h*exp_w * ((co + 32/bits-1)/(32/bits));
    for (integer word = 0; word < words; word = word + 1) begin
      host(0, 8+word, 0, readback);
      $display("CNN_WORD %0d %0d %08x", id, word, readback);
    end
  endtask

  task automatic expect_error(input bit before_read);
    integer previous;
    previous = requests;
    launch();
    while (!job_done && !job_error) @(negedge clk);
    if (!job_error || job_done || job_busy || (before_read && requests != previous))
      $fatal(1,"Bad error response");
  endtask

  initial begin
    repeat (4) @(negedge clk);
    rst_n = 1;
    run_case(0,0,2,3,3,5,8,3,2,0,0,1,1,2,3,66);
    run_case(1,1,4,5,2,5,4,5,4,0,0,1,0,2,3,396);
    run_case(2,1,5,4,3,3,16,1,0,1,1,1,0,3,2,267);
    run_case(3,1,1,1,1,1,8,1,0,0,1,0,0,1,1,10);
    run_case(4,2,5,5,5,5,8,1,0,1,0,0,0,2,2,80);
    run_case(5,3,5,5,3,3,8,1,0,1,0,0,0,2,2,48);
    job_op = 1; job_h = 2; job_w = 2; job_pad = 0; expect_error(1);
    job_h = 5; job_w = 5; job_pad = 1; job_cin = 88; expect_error(1);
    job_op = 0; job_h = 16; job_w = 16; job_stride2 = 0; job_pad = 0; job_cin = 1; expect_error(1);
    job_h = 2; job_w = 2; job_input_base = 32'hffffffff; expect_error(1);
    job_input_base = 32'h1001; job_weight_base = 32'h2001; inject_error = 1;
    expect_error(0);
    job_op = 2; job_stride2 = 1; job_cout = 1;
    expect_error(0);
    inject_error = 0;
    run_case(0,0,2,3,3,5,8,3,2,0,0,1,1,2,3,66);
    $display("MORPHCORE_CNN_RTL_PASSED");
    $finish;
  end
  initial #5000000 $fatal(1,"CNN timeout in case %0d at cycle %0d", test_id, cycles);
endmodule
