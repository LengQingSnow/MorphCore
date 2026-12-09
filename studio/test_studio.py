"""Fast model, protocol and parser checks. The malformed UART strings below are fixtures."""
import copy
from pathlib import Path
import tempfile
import unittest
from studio import Model, MODEL, ROOT, checked_input, parse_uart


class Checks(unittest.TestCase):
    def test_packets(self):
        model = Model()
        for mode in model.weights:
            for s in model.samples:
                mode, raw, label=checked_input(model, {"mode":mode,"sample":s["index"]})
                self.assertEqual(label,s["label"])
                self.assertEqual(model.frame(mode,raw),(MODEL/"frames"/f"{mode}_{s['index']}.bin").read_bytes())
        for bad in [{"mode":"x"},{"mode":"int4","sample":-1},{"mode":"int4","pixels":[True]*784}]:
            with self.assertRaises(ValueError):
                checked_input(model,bad)

    def test_uart_contract(self):
        # Deliberate fixture with a negative score to exercise signed conversion.
        data=("HIDDEN"+" 00000000"*32+"\nSCORES ffffffff"+" 00000000"*9+
              "\nCLASS 00000001\nMETRICS"+" 00000000"*6+"\nINFER OK\n")
        self.assertEqual(parse_uart(data)["scores"][0],-1)
        for bad in [data.replace("INFER OK",""),data.replace("SCORES",""),
                    data.replace("ffffffff","oops"),data.replace("00000001","0000000c"),
                    data.replace("CLASS","CLASS 00000000"),data+data]:
            with self.assertRaises(ValueError):
                parse_uart(bad)

if __name__=="__main__":
    unittest.main()
