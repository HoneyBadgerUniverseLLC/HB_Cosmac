import sys, unittest, random
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from frontpanel import FrontPanel

class AppleAdapterTests(unittest.TestCase):
    def test_deterministic_sample(self):
        a,b=FrontPanel(),FrontPanel()
        for p in a,b:
            p.load_sample(); p.command("run")
            for _ in range(60): p.command("tick")
        self.assertEqual(a.frame(),b.frame())
        self.assertEqual(sum(a.frame()),14)
        self.assertEqual(a.state(),b.state())
        self.assertEqual(a.state()["cpu_clocks"],555712)

    def test_keys_and_pause(self):
        p=FrontPanel();p.load_sample()
        p.key(15,True);self.assertEqual(p.emulator.keys,32768)
        p.key(15,False);self.assertEqual(p.emulator.keys,0)
        with self.assertRaises(ValueError):p.key(16,True)
        p.command("run");p.command("pause")
        self.assertEqual(p.state()["status"],"paused")

    def test_binary_is_never_assembly(self):
        p=FrontPanel()
        data=b".include /tmp/not-a-rom"
        p.load_rom(data,"Binary only")
        self.assertEqual(bytes(p.emulator.program.memory[0x200:0x200+len(data)]),data)
        self.assertTrue(p.emulator.program.binary)
        with self.assertRaises(ValueError):p.load_rom(b"x"*3585,"Too big")
        self.assertEqual(p.emulator.name,"Binary only")

    def test_monitor_bounds(self):
        p=FrontPanel();p.load_sample()
        self.assertEqual(len(p.memory(0x200).splitlines()),4)
        for bad in (-1,4065,65535):
            with self.assertRaises(ValueError):p.memory(bad)

    def test_memory_and_rom_edges(self):
        p=FrontPanel(); p.load_sample()
        for n in (0,1,3585,4096):
            with self.assertRaises(ValueError): p.load_rom(bytes(n),"Invalid")
        for n in (2,3584):
            p.load_rom(bytes(n),"Valid")
            self.assertEqual(p.emulator.program.size,n)
            self.assertEqual(len(p.frame()),2048)
        self.assertEqual(len(p.memory(0).splitlines()),4)
        self.assertEqual(len(p.memory(4064).splitlines()),4)
        with self.assertRaises(ValueError): p.memory(4065)
        for key in range(16):
            p.key(key,True)
        self.assertEqual(p.emulator.keys,65535)
        for key in range(16):
            p.key(key,False)
        self.assertEqual(p.emulator.keys,0)

    def test_recovery_from_random_binary_roms(self):
        rng=random.Random(1802)
        p=FrontPanel()
        for case in range(64):
            data=rng.randbytes(rng.choice([2,4,32,128,512,3584]))
            p.load_rom(data,f"Random {case}")
            p.command("run")
            for _ in range(12):
                p.command("tick")
                self.assertEqual(len(p.frame()),2048)
                self.assertLessEqual(len(p.emulator.vip.tape),65536)
            p.command("pause")
            p.load_sample()
            self.assertEqual(len(p.frame()),2048)

    def test_sustained_deterministic_run(self):
        p=FrontPanel()
        p.load_sample(); p.command("run")
        for _ in range(3600):
            p.command("tick")
        self.assertEqual(sum(p.frame()),14)
        self.assertGreater(p.state()["cpu_clocks"],555712)
        self.assertLessEqual(len(p.emulator.vip.tape),65536)
        p.command("pause")
        self.assertEqual(p.state()["status"],"paused")

if __name__=="__main__": unittest.main()
