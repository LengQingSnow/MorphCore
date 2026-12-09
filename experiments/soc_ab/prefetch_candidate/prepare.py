"""Change the storage representation of next fetch address, preserving simultaneous branch+issue."""
from pathlib import Path
import difflib, sys, hashlib
here=Path(__file__).resolve().parent
up=Path(sys.argv[1])
base=(up/'rtl/ibex_prefetch_buffer.sv').read_text()
def once(old,new):
    global design
    assert design.count(old)==1,old
    design=design.replace(old,new)
design=base
once('  logic [31:0]         fetch_addr_d, fetch_addr_q;','''  logic [31:0]         fetch_addr_q, fetch_base_d, fetch_base_q;
  logic                fetch_inc_d, fetch_inc_q;''')
start=design.index('  assign fetch_addr_d = (branch_i')
end=design.index('  // Address mux',start)
design=design[:start]+'''  // Register the selected base address and increment request separately. The
  // logical address is available in this same cycle, including branch + issue.
  assign fetch_base_d = branch_i ? addr_i : {fetch_addr_q[31:2], 2'b00};
  assign fetch_inc_d = valid_new_req & ~valid_req_q;

  // A word increment starts at bit 2. Six-bit groups let each carry depend
  // directly on the registered lower bits rather than another group's sum.
  assign fetch_addr_q[1:0] = fetch_base_q[1:0];
  for (genvar g=0; g<5; g++) begin : g_fetch_increment
    localparam int Lo = 2+6*g;
    logic carry;
    if (g==0) begin : g_first
      assign carry = fetch_inc_q;
    end else begin : g_upper
      assign carry = fetch_inc_q & (&fetch_base_q[Lo-1:2]);
    end
    assign fetch_addr_q[Lo+:6] = fetch_base_q[Lo+:6] + {5'b0,carry};
  end

  if (ResetAll) begin : g_fetch_addr_ra
    always_ff @(posedge clk_i or negedge rst_ni) begin
      if (!rst_ni) begin
        fetch_base_q <= '0;
        fetch_inc_q  <= 1'b0;
      end else if (fetch_addr_en) begin
        fetch_base_q <= fetch_base_d;
        fetch_inc_q  <= fetch_inc_d;
      end
    end
  end else begin : g_fetch_addr_nr
    always_ff @(posedge clk_i) begin
      if (fetch_addr_en) begin
        fetch_base_q <= fetch_base_d;
        fetch_inc_q  <= fetch_inc_d;
      end
    end
  end

'''+design[end:]
(here/'ibex_prefetch_buffer.sv').write_text(design)
(here/'candidate.diff').write_text(''.join(difflib.unified_diff(base.splitlines(True),design.splitlines(True),
                  fromfile='a/rtl/ibex_prefetch_buffer.sv',tofile='b/rtl/ibex_prefetch_buffer.sv')))
for text in base,design:print(hashlib.sha256(text.encode()).hexdigest())
