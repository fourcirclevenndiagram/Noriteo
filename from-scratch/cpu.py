"""Noriteo 8비트 가상 CPU. 인자 없이 실행하면 250 + 10의 결과를 출력한다."""
import argparse

# 명령 이름 -> (바이트 코드, 피연산자 개수). 어셈블러도 같은 표를 쓴다.
ISA = {
    "HLT": (0x00, 0), "LDI": (0x01, 1), "ADD": (0x02, 1),
    "SUB": (0x03, 1), "OUT": (0x04, 0), "JNZ": (0x05, 1),
    "STA": (0x06, 1), "LD": (0x07, 1), "ADDM": (0x08, 1),
}
DECODE = {code: (name, size) for name, (code, size) in ISA.items()}
DEMO = "01 FA 02 0A 04 00"


def run(rom, trace=False, limit=4096):
    """바이트열을 실행하고 OUT 명령이 기록한 정수 목록을 반환한다."""
    if not 1 <= len(rom) <= 256:
        raise ValueError("프로그램 길이는 1~256바이트여야 합니다.")
    ram = bytearray(256)  # 프로그램과 데이터 공간은 물리적으로 나눈다.
    pc = 0                # 다음에 읽을 바이트의 주소
    acc = 0               # 연산 결과를 저장하는 8비트 누산기
    output = []

    for step in range(limit):
        if pc >= len(rom):
            raise ValueError(f"ROM 범위를 벗어난 주소 {pc}. HLT와 분기 목적지를 확인하세요.")
        start = pc
        opcode = rom[pc]
        pc += 1
        if opcode not in DECODE:
            raise ValueError(f"{start:02X}번지의 알 수 없는 명령 {opcode:02X}")
        op, size = DECODE[opcode]
        if size and pc == len(rom):
            raise ValueError(f"{start:02X}번지의 {op} 뒤에 값이 없습니다.")
        arg = rom[pc] if size else None
        pc += size

        before = acc
        if op == "LDI":
            acc = arg
        elif op == "ADD":
            acc = (acc + arg) & 0xFF  # 하위 8비트만 남겨 255 다음 값은 0
        elif op == "SUB":
            acc = (acc - arg) & 0xFF
        elif op == "OUT":
            output.append(acc)
        elif op == "JNZ" and acc != 0:
            pc = arg  # 주소는 명령 번호가 아니라 ROM 안의 바이트 위치
        elif op == "STA":
            ram[arg] = acc
        elif op == "LD":
            acc = ram[arg]
        elif op == "ADDM":
            acc = (acc + ram[arg]) & 0xFF

        if trace:
            operand = f"{arg:02X}" if size else "  "
            print(f"{step + 1:4d}  PC={start:02X}  {op:4s} {operand}  A={before:02X} → {acc:02X}")
        if op == "HLT":
            return output
    raise ValueError(f"{limit}개 명령을 실행해 중단했습니다. 반복 조건을 확인하세요.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("hex", nargs="?", default=DEMO, help="따옴표로 묶은 16진수 바이트열")
    parser.add_argument("--trace", action="store_true", help="명령마다 실행 전후 상태 출력")
    args = parser.parse_args()
    try:
        print("OUT", *run(bytes.fromhex(args.hex), args.trace))
    except ValueError as error:
        parser.error(str(error))
