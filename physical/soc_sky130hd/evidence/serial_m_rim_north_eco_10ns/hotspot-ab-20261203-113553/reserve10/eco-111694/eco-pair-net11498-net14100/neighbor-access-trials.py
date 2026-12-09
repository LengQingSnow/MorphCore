from pathlib import Path
import sys
folder=Path(sys.argv[1]);points=(1252085,1252200,1252500,1252600)
base=(folder/'make-overlay-v3.py').read_text()
encoder=(folder/'encode-overlay-v3.py').read_text()
patch=(folder/'patch3.tcl').read_text()
for x in points:
    n='s'+str(x)
    old="NEW li1 ( 1252350 734910 ) ( * 735250 )"
    half=f"NEW li1 ( {min(x,1252350)} 735250 ) ( {max(x,1252350)} * )"
    new=f"NEW li1 ( {x} 734910 ) ( * 735250 )"
    build=base.replace("( 1252350 734910 ) L1M1_PR_MR",f"( {x} 734910 ) L1M1_PR_MR").replace(old,new).replace("merged.append('      '+via+'\\n')","merged.append('      "+half+"\\n')\n        merged.append('      '+via+'\\n')").replace("net11538.def",f"net11538-{n}.def")
    exec(compile(build,'overlay','exec'))
    exec(compile(encoder.replace("net11538.def",f"net11538-{n}.def").replace("encode-net11538.tcl",f"encode-net11538-{n}.tcl"),'encode','exec'))
    trial=patch.replace("encode-net11538.tcl",f"encode-net11538-{n}.tcl").replace("write_db /out/candidate-v3.odb",f"write_db /out/candidate-{n}.odb\ndrt::check_drc -box {{1249000 733000 1256000 739000}} -output_file /out/after-{n}.rpt")
    (folder/f"patch{n}.tcl").write_text(trial)
