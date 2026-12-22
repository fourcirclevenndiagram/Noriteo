"""상자 개수를 높이로 바꾸는 80바이트 챌린지."""
import argparse
from itertools import product
from pathlib import Path

# 한 줄 전체가 채점 대상이다. 편집할 때도 g= 로 시작하자.
g=lambda a:'\n'.join(''.join('.#'[h>i]for h in a)for i in range(max(a))[::-1])


def reference(heights):
    # 각 열을 바닥부터 쌓은 다음, 꼭대기 줄부터 가로로 읽어 낸다.
    columns = []
    for height in heights:
        column = ["#"] * height + ["."] * (max(heights) - height)
        columns.append(column)
    rows = ["".join(row) for row in zip(*columns)]
    return "\n".join(reversed(rows))


def check():
    total = 0
    for width in range(1, 6):
        for heights in product(range(5), repeat=width):
            expected = reference(heights)
            got = g(list(heights))
            if expected != got:
                raise SystemExit(f"실패 {heights}  기대 {expected!r}  실제 {got!r}")
            total += 1
    line, = [s for s in Path(__file__).read_bytes().splitlines() if s.startswith(b"g=")]
    print(f"{total}개 통과 · {len(line)} / 80 바이트")
    if len(line) > 80:
        raise SystemExit("예산 초과")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("heights", type=int, nargs="*", default=[2, 0, 3, 1])
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.check:
        check()
    elif len(args.heights) > 40 or not all(0 <= h <= 9 for h in args.heights):
        parser.error("0~9 사이의 높이를 1~40개 넣으세요.")
    else:
        print(g(args.heights))
