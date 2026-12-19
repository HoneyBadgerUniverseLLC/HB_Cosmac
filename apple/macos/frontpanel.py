"""Private macOS frontend adapter; all guest execution stays inside VipEmulator."""
from chip8.vip import VipEmulator
from pathlib import Path

class FrontPanel:
    def __init__(self):
        self.emulator = VipEmulator(seed=0)

    def load_sample(self):
        # Original two-byte sprite, loop drawing it at (0, 0).
        source = "CLS\nLD V0, 0\nLD V1, 0\nLD I, sprite\nDRW V0, V1, 5\nloop: JP loop\nsprite: DB 0xF0\nDB 0x90\nDB 0xF0\nDB 0x90\nDB 0x90\n"
        if not self.emulator.load_source(source, "Front panel demo"):
            raise ValueError(self.emulator.error)

    def load_demo(self, name):
        if name == "demo":
            self.load_sample()
            return
        if name not in {"bounce", "countdown", "collision_lab", "keypad_probe"}:
            raise ValueError("Unknown bundled program")
        source = (Path(__file__).parent / "programs" / (name + ".ch8")).read_text()
        if not self.emulator.load_source(source, name):
            raise ValueError(self.emulator.error)

    def memory(self, address):
        if not 0 <= address <= 4096 - 32:
            raise ValueError("Monitor address must be 0000–0FE0")
        return "\n".join(f"{base:04X}: " + " ".join(
            f"{self.emulator.read_memory(i):02X}" for i in range(base, base + 8))
            for base in range(address, address+32, 8))

    def command(self, name):
        actions = {"run": self.emulator.start, "pause": self.emulator.pause,
                   "step": self.emulator.step, "reset": self.emulator.reset,
                   "tick": self.emulator.tick}
        actions[name]()
        # Bound peripheral recording for indefinitely running guest programs.
        if len(self.emulator.vip.tape) > 65536:
            del self.emulator.vip.tape[:-65536]

    def key(self, index, down):
        if not 0 <= index < 16:
            raise ValueError("invalid keypad key")
        self.emulator.set_key(index, bool(down))

    def frame(self):
        return self.emulator.snapshot().framebuffer

    def state(self):
        cpu = self.emulator.vip.cpu
        snapshot = self.emulator.snapshot()
        return {"registers": list(cpu.r), "v": list(snapshot.v), "i": snapshot.i,
                "delay": snapshot.delay_timer, "sound": snapshot.sound_timer, "D": cpu.d, "DF": cpu.df,
                "Q": cpu.q, "T": cpu.t, "IE": cpu.ie, "P": cpu.p,
                "X": cpu.x, "cpu_pc": cpu.pc,
                "cpu_instructions": cpu.instructions, "cpu_clocks": cpu.cycles,
                "chip8_pc": self.emulator.snapshot().pc,
                "status": self.emulator.state_name}

    def state_json(self):
        import json
        return json.dumps(self.state())

    def load_rom(self, data, name):
        # Explicit binary path: never interpret untrusted ROM bytes as assembly.
        from chip8.assembler import Chip8Program
        from chip8.constants import PROGRAM_ADDRESS
        if not isinstance(data, bytes) or not 2 <= len(data) <= 3584:
            raise ValueError("ROM must contain 2–3584 bytes")
        program = Chip8Program()
        program.memory[PROGRAM_ADDRESS:PROGRAM_ADDRESS + len(data)] = data
        program.size = len(data)
        program.binary = True
        # Use the same source-built VIP firmware and bounded virtual memory.
        self.emulator.pause()
        self.emulator.program = program
        self.emulator.source = data
        self.emulator.name = name
        self.emulator.error = ""
        self.emulator.notes = []
        self.emulator.reset()
