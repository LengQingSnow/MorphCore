"""Negative controls for the physical endpoint comparison. No layout writes."""
import unittest
from boundaries import Partition, landing_variant, join_pin_map, slot, combine_pins
from gold import CORE,FRAME
class FaultTests(unittest.TestCase):
    def test_fault_does_not_mutate_real_ledger(self):
        t=Partition(CORE)
        t.add("a/A","n1",5)
        t.add("b/Z","n2",6)
        before=t.stats()
        for value,bad in [("n1",6),("some",5),("",6),("n1",0)]:
            self.assertTrue(t.reject("probe/Y",value,bad))
            self.assertEqual(t.stats(),before)
    def test_elevated_substrate(self):
        from well import check_projection,PORT
        w=dict(marker="122/16",label="VNB",layer="64/59",xy=[230,0],rect=[155,-50,315,60],coverage=[155,-50,315,60],local_port=PORT)
        for n in ("sky130_fd_sc_hd__fill_2","sky130_fd_sc_hd__fill_4"):
            self.assertEqual(check_projection(n,w),PORT)
            for key,val in (("label","VPB"),("layer","68/5"),("xy",[1000,100]),("rect",[-2,0,0,0]),("coverage",[0,0,1,1])):
                with self.assertRaises(ValueError):check_projection(n,dict(w,**{key:val}))
        with self.assertRaises(ValueError):check_projection("sky130_fd_sc_hd__buf_16",w)
    def test_orientation(self):
        self.assertEqual(slot("SRAM","r90",40500,22250),("SRAM","R90",40500,22250))
        self.assertNotEqual(slot("SRAM","m0",40500,22250),slot("SRAM","m90",40500,22250))
    def test_open(self):
        t=Partition(CORE)
        t.add('src/OUT','go',5)
        with self.assertRaisesRegex(ValueError,'open'):t.add('sink/A','go',8)
    def test_shorted(self):
        t=Partition(CORE)
        t.add('src/VPWR','VDD',5)
        with self.assertRaisesRegex(ValueError,'short'):t.add('sink/VGND','VSS',5)
    def test_float(self):
        t=Partition(CORE)
        t.add('a/Q','',0);t.add('b/Q','',0)
        t.add('c/Q','',123)
        with self.assertRaisesRegex(ValueError,'short'):t.add('d/Q','',123)
    def test_missing(self):
        t=Partition(CORE)
        with self.assertRaisesRegex(ValueError,'missing'):t.add('a/Q','net8',0)
    def test_swapped_bus(self):
        t=Partition(CORE)
        t.add('src/Q','data[5]',76);t.add('src/Q2','data[4]',99)
        with self.assertRaises(ValueError):t.add('ram/din[4]','data[4]',76)
    def test_loopback(self):
        t=Partition(FRAME)
        t.add('loop1','gpio_loopback_one[0]',11)
        t.add('loop0','gpio_loopback_zero[0]',12)
        t.add('oeb','gpio_loopback_one[0]',11)
        with self.assertRaises(ValueError):t.add('dm0','gpio_loopback_one[0]',12)
    def test_edge_islands(self):
        self.assertEqual(landing_variant('vccd1','vccd1',51,72),'vccd1')
        self.assertEqual(landing_variant('vdda2','vdda2',51,72),'vdda2@51,72')
        self.assertEqual(landing_variant('gpio_oeb[1]','gpio_loopback_one[1]',1,2),'gpio_loopback_one[1]')
    def test_unequal_label(self):
        with self.assertRaises(ValueError):join_pin_map('inv',['A','A'],[11,12])
    def test_no_ground_guess(self):
        with self.assertRaises(ValueError):combine_pins(('sky130_fd_sc_hd__fill_1','R0',1,1),['VNB'],{},None)
        with self.assertRaises(ValueError):combine_pins(('sky130_fd_sc_hd__inv_1','R0',1,1),['VNB'],{},7)
    def test_bulk(self):
        k=('sky130_fd_sc_hd__fill_1','R0',1,1)
        self.assertEqual(combine_pins(k,['VNB'],{},9),{'VNB':9})
        with self.assertRaises(ValueError):combine_pins(k,['VNB'],{'VNB':5},9)
    def test_extra(self):
        with self.assertRaises(ValueError):combine_pins(('xyz','R0',1,1),['A'],{'A':42,'B':101},5)
if __name__=='__main__':unittest.main()
