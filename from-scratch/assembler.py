"""Noriteo 두 번 읽는 어셈블러. 파일을 지정하지 않으면 삼각수 예제를 조립한다."""
import argparse
from pathlib import Path
import re

from cpu import ISA, run

DEMO = """\
    LDI 1       # RAM[0]은 이번에 더할 수, RAM[1]은 합계 (처음에는 0)
    STA 0
loop:
    LD 1
    ADDM 0
    STA 1
    OUT         # 한 줄씩 더해 만든 삼각수
    LD 0
    ADD 1
    STA 0
    SUB 6       # 다음 수가 6이면 누산기가 0
    JNZ loop    # 0이면 다음 줄로 가서 멈춘다
    HLT
"""


def assemble(source):
    # 1차 통과. 명령 크기를 합산하면 앞으로 등장할 레이블의 주소도 정할 수 있다.
    labels = {}
    rows = []
    pc = 0
    for line_no, line in enumerate(source.splitlines(), 1):
        body = line.split("#", 1)[0].strip()
        if ":" in body:
            label, body = body.split(":", 1)
            label = label.strip()
            if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", label):
                raise ValueError(f"{line_no}행의 잘못된 레이블 {label!r}")
            if label in labels:
                raise ValueError(f"{line_no}행의 중복 레이블 {label!r}")
            labels[label] = pc
        if not body.strip():
            continue
        op, *args = body.split()
        # 명령어만 대문자로 맞춘다. 레이블의 대소문자는 보존한다.
        op = op.upper()
        if op not in ISA:
            raise ValueError(f"{line_no}행의 알 수 없는 명령 {op}")
        opcode, size = ISA[op]
        if len(args) != size:
            raise ValueError(f"{line_no}행의 {op}에는 인자 {size}개가 필요합니다.")
        rows.append((line_no, op, opcode, args))
        pc += 1 + size
        if pc > 256:
            raise ValueError(f"{line_no}행에서 ROM 용량을 초과했습니다.")
    if not rows:
        raise ValueError("조립할 명령이 없습니다.")

    # 2차 통과. 이제 분기 레이블을 절대 바이트 주소로 바꿀 수 있다.
    rom = bytearray()
    for line_no, op, opcode, args in rows:
        rom.append(opcode)
        if not args:
            continue
        token = args[0]
        if op == "JNZ" and token in labels:
            value = labels[token]
            if value == pc:
                raise ValueError(f"{line_no}행의 목적지 {token!r}에 명령이 없습니다.")
        else:
            try:
                value = int(token, 0)  # 42, 0x2A, 0b101010 등
            except ValueError:
                raise ValueError(f"{line_no}행의 수 또는 레이블을 확인하세요. {token!r}") from None
        if not 0 <= value <= 255:
            raise ValueError(f"{line_no}행의 값 {value}은 8비트 범위를 벗어났습니다.")
        rom.append(value)
    return bytes(rom)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", nargs="?", type=Path, help="UTF-8 어셈블리 원본 경로")
    parser.add_argument("--run", action="store_true", help="조립 후 CPU 실행")
    parser.add_argument("--trace", action="store_true", help="조립 후 한 명령씩 실행 경로 표시")
    args = parser.parse_args()
    try:
        data = assemble(args.source.read_text(encoding="utf-8") if args.source else DEMO)
        print("ROM", " ".join(f"{byte:02X}" for byte in data))
        if args.run or args.trace:
            print("OUT", *run(data, args.trace))
    except (OSError, ValueError) as error:
        parser.error(str(error))
