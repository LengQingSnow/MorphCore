"""Generate a two-level implementation of the existing plain RV32I register-file read ports."""
from pathlib import Path
import sys,difflib
here=Path(__file__).resolve().parent
root=Path(sys.argv[1])
gold=(root/'rtl/ibex_register_file_ff.sv').read_text()
start=gold.index('    assign rdata_a_o = rf_reg[raddr_a_i[ADDR_WIDTH-1:0]];')
end=gold.index('    // When RV32E=1',start)
new=gold[:start]+'''    // Four words form a local read group; the high address selects its result.
    // Keep the local group outputs so synthesis does not rebuild a single 32-word decoder.
    for (genvar port=0; port<2; port++) begin : g_read_port
      localparam int Banks = NUM_WORDS/4;
      wire [ADDR_WIDTH-1:0] index = port == 0 ? raddr_a_i[ADDR_WIDTH-1:0] :
                                               raddr_b_i[ADDR_WIDTH-1:0];
      wire [3:0] lane;
      for (genvar w=0;w<4;w++) begin : g_lane
        assign lane[w] = index[1:0] == 2'(w);
      end
      wire [DataWidth-1:0] selected [Banks];
      for (genvar b=0;b<Banks;b++) begin : g_bank
        (* keep = "true" *) wire [DataWidth-1:0] local_word;
        assign local_word = (rf_reg[4*b]   & {DataWidth{lane[0]}}) |
                            (rf_reg[4*b+1] & {DataWidth{lane[1]}}) |
                            (rf_reg[4*b+2] & {DataWidth{lane[2]}}) |
                            (rf_reg[4*b+3] & {DataWidth{lane[3]}});
        assign selected[b] = local_word & {DataWidth{index[ADDR_WIDTH-1:2] == (ADDR_WIDTH-2)'(b)}};
      end
      logic [DataWidth-1:0] value;
      always_comb begin
        value='0;
        for (int b=0;b<Banks;b++) value |= selected[b];
      end
      if (port==0) assign rdata_a_o=value;
      else assign rdata_b_o=value;
    end

'''+gold[end:]
(here/'ibex_register_file_ff.sv').write_text(new)
(here/'candidate.diff').write_text(''.join(difflib.unified_diff(gold.splitlines(keepends=True),new.splitlines(keepends=True),fromfile='a/rtl/ibex_register_file_ff.sv',tofile='b/rtl/ibex_register_file_ff.sv')))
