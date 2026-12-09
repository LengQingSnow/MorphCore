from pathlib import Path
import difflib
here=Path(__file__).resolve().parent
e=here.parents[1]/'sram22_array_int8'
out=here/'src'
out.mkdir(exist_ok=True)
def substitute(text,old,new):
    assert text.count(old)==1,old
    return text.replace(old,new)
patches=[]
for name in ('morphcore_sram_int8_k2_direct','morphcore_sram_mmio'):
    filename=name+'.sv'
    base=(e/filename).read_text()
    if name.endswith('direct'):
        new=substitute(base,"  parameter bit SCRATCH_PORT = 1'b0\n)","  parameter bit SCRATCH_PORT = 1'b0,\n  parameter bit RAW_TILE_VALID = 1'b0\n)")
        new=substitute(new,'assign out_valid = rst_n && core_out_valid;','assign out_valid = RAW_TILE_VALID ? core_out_valid : (rst_n && core_out_valid);')
    else:
        new=substitute(base,'.SCRATCH_PORT(SCRATCH_PORT)) u_npu (',".SCRATCH_PORT(SCRATCH_PORT), .RAW_TILE_VALID(1'b1)) u_npu (")
        new=substitute(new,'      if (tile_valid && tile_ready)\n        result_q','      // Both enables are registered. A payload captured at reset is hidden by DONE.\n      if (tile_valid && busy_q)\n        result_q')
    (out/filename).write_text(new)
    patches.extend(difflib.unified_diff(base.splitlines(True),new.splitlines(True),
        fromfile='a/experiments/sram22_array_int8/'+filename,tofile='b/experiments/sram22_array_int8/'+filename))
(here/'candidate.diff').write_text(''.join(patches))
tb=(e/'tb_morphcore_sram_mmio.sv').read_text()
new=substitute(tb,'    $display("MORPHCORE_MMIO_RTL_PASSED");','''    // At the falling edge below, the array has just registered its valid output.
    // The MMIO controller has not yet retired the tile. Abort on this boundary.
    write_word(0, 32'h01010101, 15, 0);
    write_word(4, 32'h02020202, 15, 0);
    write_word(8, 32'h03030303, 15, 0);
    write_word(12,32'h04040404, 15, 0);
    write_word(CONTROL, 1, 1, 0);
    while (dut.u_npu.core_out_valid !== 1) @(negedge clk);
    if (dut.busy_q!==1 || dut.done_q!==0) $fatal(1,"wrong retirement boundary");
    rst_n=0; #1;
    if (req_ready || rsp_valid) $fatal(1,"MMIO visible at reset assertion");
    repeat (2) @(negedge clk); rst_n=1;
    expect_status(0);
    access(0, RESULTS, 0, 0, 1, 0, value);
    // Regenerate all operands explicitly; the accepted new result must replace aborted payload.
    write_word(0,32'h02020202,15,0);
    write_word(4,32'h03030303,15,0);
    write_word(8,32'h04040404,15,0);
    write_word(12,32'h05050505,15,0);
    write_word(CONTROL,1,1,0);
    while (dut.done_q!==1) @(negedge clk);
    for (int i=0;i<16;i++) begin
      access(0,RESULTS+4*i,0,15,0,0,value);
      if(value!==26) $fatal(1,"recovery C[%0d]=%h",i,value);
    end
    // Reset with a completed result already returned but its bus response stalled.
    @(negedge clk); req_addr=RESULTS; req_write=0; req_valid=1; rsp_ready=0;
    @(posedge clk); if (!req_ready) $fatal(1,"no grant");
    @(negedge clk); req_valid=0;
    if(!rsp_valid || rsp_error || rsp_rdata!==26) $fatal(1,"pending read");
    rst_n=0; #1; if(rsp_valid || req_ready) $fatal(1,"stale response at reset");
    repeat(2) @(negedge clk); rst_n=1;
    expect_status(0); access(0,RESULTS,0,0,1,0,value);
    $display("MORPHCORE_RESET_BOUNDARY_PASS: invalidated pending tile, 16/16 recovered, invalidated stalled read");
    $display("MORPHCORE_MMIO_RTL_PASSED");''')
(out/'tb_reset_boundary.sv').write_text(new.replace('module tb_morphcore_sram_mmio;', 'module tb_reset_boundary;'))
