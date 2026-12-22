"""가상 운영 기록을 필터링하고 첫 관측부터의 경과 초를 표시한다."""
import argparse
from pathlib import Path

CASES = {"1": "01-scale-out.log", "2": "02-late-orders.log"}


def seconds(clock):
    # 두 사건 모두 하루 안에 끝나므로 날짜나 시차 변환은 필요 없다.
    h, m, s = map(int, clock.split(":"))
    return h * 3600 + m * 60 + s


def timeline(case, filters):
    # 실행한 폴더와 무관하게 이 스크립트 옆에 놓인 로그를 읽는다.
    rows = Path(__file__).with_name(CASES[case]).read_text(encoding="utf-8")
    start = None
    for row in rows.splitlines():
        clock, *tokens = row.split()
        # 부분 문자열 일치를 쓰면 ready=1과 ready=10을 혼동한다.
        if not all(term in tokens for term in filters):
            continue
        now = seconds(clock)
        if start is None:
            start = now
        yield now - start, row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("case", choices=CASES, help="사건 번호")
    parser.add_argument("filters", nargs="*", help="컴포넌트 또는 키=값. 여러 조건은 모두 만족해야 함")
    args = parser.parse_args()
    results = list(timeline(args.case, args.filters))
    if not results:
        parser.error("일치하는 기록이 없습니다. 조건을 줄여 보세요.")
    for elapsed, row in results:
        print(f"+{elapsed:4d}s  {row}")
    print(f"총 {len(results)}건 · 첫 기록부터 마지막 기록까지 {results[-1][0]}초")


if __name__ == "__main__":
    main()
