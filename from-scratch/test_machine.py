"""CPU와 어셈블러가 같은 명령 표를 사용하는지 기계어와 출력으로 검증한다."""
import unittest

import assembler
import cpu


class MachineTests(unittest.TestCase):
    def test_add_wrap(self):
        self.assertEqual(cpu.run(bytes.fromhex(cpu.DEMO)), [4])

    def test_sub_wrap(self):
        self.assertEqual(cpu.run(bytes.fromhex("03 01 04 00")), [255])

    def test_fresh_memory(self):
        self.assertEqual(cpu.run(bytes.fromhex("01 05 06 FF 08 FF 04 00")), [10])
        self.assertEqual(cpu.run(bytes.fromhex("07 FF 04 00")), [0])

    def test_countdown(self):
        program = "LDI 3\nnext: OUT\nSUB 1\nJNZ next\nHLT"
        rom = assembler.assemble(program)
        self.assertEqual(rom, bytes.fromhex("01 03 04 03 01 05 02 00"))
        self.assertEqual(cpu.run(rom), [3, 2, 1])

    def test_triangles(self):
        self.assertEqual(cpu.run(assembler.assemble(assembler.DEMO)), [1, 3, 6, 10, 15])

    def test_forward_jump(self):
        program = "ldi 0x2A\njnz End\nHLT\nEnd: OUT # 42\nHLT"
        self.assertEqual(cpu.run(assembler.assemble(program)), [42])

    def test_faults(self):
        for code in ("", "FF", "01", "04", "01 01 05 FF", "01 01 05 00", "00 " * 257):
            with self.subTest(code=code), self.assertRaises(ValueError):
                cpu.run(bytes.fromhex(code), limit=12)

    def test_bad_source(self):
        for source in ("", "OUT 1", "oops", "LDI -1", "LDI 256", "JNZ missing",
                       "x: OUT\nx: HLT", "JNZ x\nx:", "HLT\n" * 257):
            with self.subTest(source=source), self.assertRaises(ValueError):
                assembler.assemble(source)


if __name__ == "__main__":
    unittest.main(verbosity=2)
