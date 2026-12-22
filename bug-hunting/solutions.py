"""두 사건의 참고 풀이. 각 문제의 --answer 옵션으로 검증한다."""


def receipt(scans):
    # 영수증마다 처리 기록을 새로 만든다. 찾기와 추가는 평균 O(1).
    seen = set()
    total = 0
    for till, number, fruit, price in scans:
        ticket = (till, number)
        if ticket not in seen:
            seen.add(ticket)
            total += price
    return total


def standings(records):
    # 정렬 기준을 기록 하나로 한정한다. Python의 안정 정렬은
    # 기록이 같은 선수의 상대적인 순서를 보존한다.
    finishers = [(name, ms) for name, ms in records if ms is not None]
    finishers.sort(key=lambda pair: pair[1])
    result = []
    previous = None
    for index, (name, ms) in enumerate(finishers, start=1):
        # 새 기록이 나온 순간에만 순위를 갱신한다.
        if ms != previous:
            place = index
            previous = ms
        result.append((place, name, ms))
    return result
