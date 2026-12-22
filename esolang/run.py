"""두 작품을 파일에서 읽어 한 명령씩 실행한다. Python 3.8 이상."""
import argparse
import sys
from pathlib import Path

# 루프를 실험하다 종료 조건을 지워도 실습이 계속 돌지 않게 한다.
LIMIT = 100_000


def brainfuck(source, text, trace=False):
    code = [op for op in source if op in "><+-.,[]"]
    # 시작할 때 짝을 지어 두면 루프를 돌 때마다 대괄호를 찾을 필요가 없다.
    pairs, opened = {}, []
    for index, op in enumerate(code):
        if op == "[":
            opened.append(index)
        elif op == "]":
            if not opened:
                raise ValueError("짝이 없는 ]")
            start = opened.pop()
            pairs[index], pairs[start] = start, index
    if opened:
        raise ValueError("짝이 없는 [")

    cells = bytearray(30_000)
    data = iter(text.encode("ascii"))
    out = bytearray()
    pc = pos = 0
    for step in range(LIMIT):
        if pc == len(code):
            return out.decode("ascii")
        op = code[pc]
        if trace:
            print(f"{step:04}  pc={pc:02} {op}  칸={pos} 값={cells[pos]}", file=sys.stderr)
        if op in "><":
            pos = (pos + (1 if op == ">" else -1)) % len(cells)
        elif op in "+-":
            cells[pos] = (cells[pos] + (1 if op == "+" else -1)) % 256
        elif op == ".":
            out.append(cells[pos])
        elif op == ",":
            cells[pos] = next(data, 0)  # 입력이 끝나면 0을 쓴다.
        elif (op == "[" and cells[pos] == 0) or (op == "]" and cells[pos] != 0):
            pc = pairs[pc]
        pc += 1
    raise ValueError("실행 한도 도달. 반복문의 종료 조건을 확인하세요.")


def befunge(source, text, trace=False):
    """카운트다운에 사용한 Befunge-93 명령만 구현한다."""
    count = int(text)
    if not 1 <= count <= 99:
        raise ValueError("1~99 사이의 시작 숫자를 입력하세요.")
    lines = source.splitlines()
    if len(lines) > 25 or any(len(line) > 80 for line in lines):
        raise ValueError("80열 × 25행 안에 코드를 배치하세요.")
    board = [row.ljust(80) for row in lines] + [" " * 80] * (25 - len(lines))
    directions = {">": (1, 0), "<": (-1, 0), "^": (0, -1), "v": (0, 1)}
    stack, out = [], []
    x = y = 0
    dx, dy = 1, 0
    quoted = False

    def pop():
        # Befunge에서 빈 스택으로부터 값을 꺼내면 0이다.
        return stack.pop() if stack else 0

    for step in range(LIMIT):
        op = board[y][x]
        if trace:
            print(f"{step:04}  ({x:02},{y:02}) {op}  스택={stack}", file=sys.stderr)
        if op == '"':
            quoted = not quoted
        elif quoted:
            stack.append(ord(op))
        elif op in directions:
            dx, dy = directions[op]
        elif op == "&":
            stack.append(count)
        elif op == ":":
            top = pop()
            stack.extend([top, top])
        elif op == "-":
            right = pop()
            stack.append(pop() - right)  # 나중에 넣은 수가 오른쪽 피연산자
        elif op == "_":
            dx, dy = (-1 if pop() else 1), 0
        elif op == ".":
            out.append(f"{pop()} ")
        elif op == ",":
            out.append(chr(pop() % 256))
        elif op in "0123456789":
            stack.append(int(op))
        elif op == "@":
            return "".join(out)
        elif op != " ":
            raise ValueError(f"({x},{y})에서 미지원 명령 {op!r}")
        # 보드 가장자리를 지나가면 같은 행이나 열의 반대편에서 이어진다.
        x, y = (x + dx) % 80, (y + dy) % 25
    raise ValueError("실행 한도 도달. 화살표와 종료 명령을 확인하세요.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path, help="실행할 .bf 또는 .b93 파일")
    parser.add_argument("input", nargs="?", help="ASCII 문구 또는 시작 숫자")
    parser.add_argument("--trace", action="store_true", help="실행 직전의 상태도 표시")
    args = parser.parse_args()
    programs = {".bf": (brainfuck, "MARBLE"), ".b93": (befunge, "5")}
    if args.file.suffix not in programs:
        parser.error(".bf 또는 .b93 파일을 지정하세요.")
    run, default = programs[args.file.suffix]
    try:
        program = args.file.read_text(encoding="ascii")
        text = default if args.input is None else args.input
        print(run(program, text, args.trace))
    except (ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
