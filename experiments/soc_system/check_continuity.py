"""Check independent, ordered results across a reset and then across back-to-back inferences."""
from pathlib import Path
import json
import sys
from check_inference import FRAMES, read_values, signed

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent/'results'/'release-regression'
for scenario, cases, boots in [('restart', ['int8_0'], 2), ('chain', ['mixed_1', 'int4_2'], 1)]:
    directory = root/scenario
    transcript = (directory/'uart.log').read_text().splitlines()
    sim = (directory/'sim.log').read_text()
    assert 'PASS=1' in sim and transcript.count('BOOT OK') == boots, scenario
    if scenario == 'restart':
        assert 'reset during UART transfer after 9000 bytes' in sim
    assert transcript.count('INFER OK') == len(cases)
    for case in cases:
        end = transcript.index('INFER OK')+1
        rows, transcript = transcript[:end], transcript[end:]
        gold = json.loads((FRAMES/f'{case}.json').read_text())
        for tag in ['hidden','scores']:
            assert list(map(signed, read_values(rows, tag.upper(), len(gold[tag])))) == gold[tag], (case,tag)
        assert read_values(rows, 'CLASS', 1) == [gold['prediction']]
        print(f'PASS {scenario}: {case}, 42 integer values, predicted {gold["prediction"]}; {boots} observed boots')
    assert not transcript, scenario
