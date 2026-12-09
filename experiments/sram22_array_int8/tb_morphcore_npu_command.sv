module tb_morphcore_npu_command;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst_n = 0;
  reg req_valid = 0, req_write = 0, rsp_ready = 0;
  reg [31:0] req_addr, req_wdata;
  reg [3:0] req_wstrb;
  wire req_ready, rsp_valid, rsp_error;
  wire [31:0] rsp_rdata;
  wire mem_req_valid, mem_req_ready, mem_rsp_ready;
  wire [31:0] mem_req_addr;
  reg mem_rsp_valid = 0, mem_rsp_error = 0;
  reg [31:0] mem_rsp_data;

  morphcore_npu_command dut (.*);

  localparam CONTROL='h00, STATUS='h04, MODE='h08, INPUT_BASE='h0c, WEIGHT_BASE='h10,
             GEMM_MN='h14, GEMM_K='h18, CNN_HW='h1c, CNN_CHANNELS='h20,
             QUANT='h24, RESULT_DIMS='h28, CLASS='h2c, OUTPUT_OFFSET='h30,
             BIAS_TOP_OFFSET='h34, SRAM='h420, A='h1000, B='h2000;
  integer scenario = 0, cycle = 0, reads = 0, delay_q = -1;
  reg [31:0] mem_address_q, previous_address;
  reg release_reads = 0, inject_error = 0, stalled = 0;
  assign mem_req_ready = release_reads && (cycle % 4 != 0) && delay_q < 0 && !mem_rsp_valid;

  function automatic [7:0] memory_byte(input [31:0] a);
    integer idx, lane, word_idx, ky, kx, c, pixel;
    bit weights;
    begin
      weights = a >= B;
      idx = a - (weights ? B : A);
      lane = idx % 4;
      word_idx = idx / 4;
      if (scenario == 1 && !weights && idx < 24) begin
        c = idx % 2; pixel = idx/2;
        return 8'(5*(pixel/4) + 3*(pixel%4) - 4*c - 6);
      end
      if (scenario == 1 && weights && idx < 54) begin
        c = (idx/3)%2; ky = idx/18; kx = (idx/6)%3;
        return 8'((7*ky + 3*kx + 2*c + idx%3)%9 - 4);
      end
      if (scenario != 1 && !weights && word_idx < 3)
        return 8'(4*(lane+1) - 3*word_idx);
      if (scenario != 1 && weights && word_idx < 6)
        return 8'(((4*(word_idx/3) + lane + 1)*(word_idx%3+1))%11 - 5);
      return 8'ha9;
    end
  endfunction

  always @(posedge clk) begin
    if (!rst_n) begin
      cycle <= 0;
      reads <= 0;
      delay_q <= -1;
      stalled <= 0;
      mem_rsp_valid <= 0;
      mem_rsp_error <= 0;
    end else begin
      cycle <= cycle + 1;
      if (stalled && (!mem_req_valid || mem_req_addr !== previous_address))
        $fatal(1,"Memory request changed while stalled");
      previous_address <= mem_req_addr;
      stalled <= mem_req_valid && !mem_req_ready;
      if (mem_req_valid && mem_req_ready) begin
        if (mem_req_addr[1:0] != 0 ||
            !((mem_req_addr >= A && mem_req_addr < A + (scenario == 1 ? 24 : 12)) ||
              (mem_req_addr >= B && mem_req_addr < B + (scenario == 1 ? 54 : 24))))
          $fatal(1,"Bad external access %h", mem_req_addr);
        reads <= reads + 1;
        mem_address_q <= mem_req_addr;
        delay_q <= 1 + cycle%3;
      end else if (delay_q == 0) begin
        for (integer i=0; i<4; i++)
          mem_rsp_data[8*i+:8] <= memory_byte(mem_address_q+32'(i));
        mem_rsp_valid <= 1;
        mem_rsp_error <= inject_error;
        delay_q <= -1;
      end else if (delay_q > 0)
        delay_q <= delay_q - 1;
      if (mem_rsp_valid && mem_rsp_ready) begin
        mem_rsp_valid <= 0;
        mem_rsp_error <= 0;
      end
    end
  end

  task automatic bus(input bit wr, input [31:0] addr, data,
                     input [3:0] mask, input bit error, output reg [31:0] result);
    @(negedge clk);
    req_valid = 1; req_write = wr; req_addr = addr; req_wdata = data; req_wstrb = mask;
    @(posedge clk);
    while (req_ready !== 1'b1) @(posedge clk);
    @(negedge clk);
    req_valid = 0;
    while (rsp_valid !== 1'b1) @(negedge clk);
    result = rsp_rdata;
    repeat (2) begin
      if (!rsp_valid || rsp_error !== error || rsp_rdata !== result)
        $fatal(1,"Bus response addr=%h wr=%b expected error=%b, actual=%b", addr, wr, error, rsp_error);
      @(negedge clk);
    end
    rsp_ready = 1;
    @(negedge clk);
    rsp_ready = 0;
  endtask

  task automatic wr(input [31:0] addr, value, input [3:0] mask, input bit error);
    reg [31:0] unused;
    bus(1,addr,value,mask,error,unused);
  endtask

  task automatic read_eq(input [31:0] addr, value);
    reg [31:0] result;
    bus(0,addr,0,0,0,result);
    if (result !== value) $fatal(1,"Read %h returned %h expected %h",addr,result,value);
  endtask

  task automatic program_job(input integer test_id);
    scenario = test_id;
    wr(INPUT_BASE,A,4'hf,0);
    wr(WEIGHT_BASE,B,4'hf,0);
    if (test_id == 1) begin
      wr(MODE,32'h00000f21,4'hf,0);  // 3x3, INT16, bias, ReLU, stride2, pad
      wr(CNN_HW,32'h00040003,4'hf,0);
      wr(CNN_CHANNELS,32'h00030002,4'hf,0);
      read_eq(CNN_CHANNELS,32'h00030002);
      wr(QUANT,32'h00020003,4'hf,0);
      for (integer c=0; c<3; c++) wr(32'h7fc-4*c, 32'(5*c-3),4'hf,0);
    end else begin
      wr(MODE,test_id == 2 ? 32'h1014 : 32'h0114,4'hf,0);
      wr(GEMM_MN,test_id == 2 ? 32'h00050001 : 32'h00050002,4'hf,0);
      wr(GEMM_K,32'h03,4'hf,0);
      wr(QUANT,32'h01,4'hf,0);
      if (test_id == 0)
        for (integer c=0; c<5; c++) wr(32'h7fc-4*c, 32'(3*c-4),4'hf,0);
    end
    wr(SRAM,32'hdeadbeef,4'hf,0);
  endtask

  task automatic wait_status(input [31:0] expected);
    reg [31:0] result;
    do bus(0,STATUS,0,0,0,result); while (result == 1);
    if (result !== expected) $fatal(1,"STATUS=%h expected %h",result,expected);
  endtask

  task automatic run_job(input integer test_id, words, expected_reads,
                         input [31:0] shape);
    reg [31:0] result, class_result;
    integer base_reads;
    program_job(test_id);
    release_reads = 0;
    base_reads = reads;
    wr(CONTROL,1,4'hf,0);
    read_eq(STATUS,1);
    read_eq(RESULT_DIMS,0);
    read_eq(CLASS,0);
    if (test_id == 0) begin
      wr(CONTROL,1,4'h1,1);
      wr(MODE,7,4'hf,1);
      wr(INPUT_BASE,32'hbeef0000,4'hf,1);
      bus(0,SRAM,0,0,1,result);
      read_eq(MODE,32'h114);
      read_eq(INPUT_BASE,A);
      read_eq(STATUS,1);
      $display("MMIO_BUSY_START_REJECTED");
    end
    release_reads = 1;
    wait_status(2);
    read_eq(RESULT_DIMS,shape);
    bus(0,CLASS,0,0,0,class_result);
    $display("CMD_CASE %0d %08x %08x %0d",test_id,shape,class_result,reads-base_reads);
    if (reads-base_reads != expected_reads) $fatal(1,"Wrong read count for case %0d",test_id);
    for (integer i=0; i<words; i++) begin
      bus(0,SRAM+4*i,0,0,0,result);
      $display("CMD_WORD %0d %0d %08x",test_id,i,result);
    end
    repeat (30) @(negedge clk);
    if (reads-base_reads != expected_reads) $fatal(1,"Unexpected second execution");
    read_eq(STATUS,2);
  endtask

  initial begin : test
    reg [31:0] unused;
    integer prior_reads;
    repeat (4) @(negedge clk);
    rst_n = 1;
    read_eq(STATUS,0); read_eq(OUTPUT_OFFSET,SRAM); read_eq(BIAS_TOP_OFFSET,32'h7fc);
    wr(MODE,32'h0104,4'hf,0);
    wr(MODE,32'h0010,4'h1,0);
    read_eq(MODE,32'h0110);
    wr(CONTROL,1,4'h2,0);
    wr(CONTROL,2,4'h1,1);
    read_eq(STATUS,0);
    bus(0,32'h421,0,0,1,unused);
    bus(0,32'h038,0,0,1,unused);
    wr(STATUS,0,4'hf,1);
    run_job(0,4,12,32'h00050002);
    run_job(1,8,94,32'h00020002);
    run_job(2,2,12,32'h00050001);
    wr(MODE,7,4'hf,0);
    prior_reads = reads;
    wr(CONTROL,1,4'hf,0);
    wait_status(4);
    read_eq(RESULT_DIMS,0); read_eq(CLASS,0);
    if (reads != prior_reads) $fatal(1,"Invalid opcode issued a memory read");
    program_job(0);
    inject_error = 1;
    wr(CONTROL,1,4'h1,0);
    wait_status(4);
    read_eq(RESULT_DIMS,0);
    inject_error = 0;
    run_job(0,4,12,32'h00050002);
    $display("MORPHCORE_COMMAND_RTL_PASSED");
    $finish;
  end
  initial #5000000 $fatal(1,"MMIO integration timeout");
endmodule
