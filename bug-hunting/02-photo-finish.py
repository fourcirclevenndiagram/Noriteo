"""사라진 공동 1위. standings만 고쳐서 다섯 테스트를 통과시켜 보자."""
import sys
import unittest


def standings(records):
    """(이름, 기록 ms) 목록을 (순위, 이름, 기록 ms) 목록으로 변환한다.

    미완주(None)는 제외하고 동률이면 입력 순서를 지킨다.
    두 명이 공동 1위라면 다음 선수는 3위다.
    """
    by_time = {}
    for name, ms in records:
        if ms is not None:
            by_time[ms] = name
    return [(place, by_time[ms], ms)
            for place, ms in enumerate(sorted(by_time), start=1)]


class PhotoTests(unittest.TestCase):
    def test_order(self):
        self.assertEqual(standings([("파랑", 9242), ("연두", 9241)]),
                         [(1, "연두", 9241), (2, "파랑", 9242)])

    def test_shared_gold(self):
        race = [("파랑", 9210), ("노랑", 9310), ("분홍", 9210)]
        self.assertEqual(standings(race),
                         [(1, "파랑", 9210), (1, "분홍", 9210), (3, "노랑", 9310)])

    def test_second_place_tie(self):
        race = [("D", 91), ("C", 100), ("A", 91), ("B", 90)]
        self.assertEqual(standings(race),
                         [(1, "B", 90), (2, "D", 91), (2, "A", 91), (4, "C", 100)])

    def test_zero_and_unfinished(self):
        self.assertEqual(standings([("D", None), ("A", 0)]), [(1, "A", 0)])

    def test_nobody_finished(self):
        self.assertEqual(standings([]), [])
        self.assertEqual(standings([("C", None)]), [])


if __name__ == "__main__":
    if "--answer" in sys.argv:
        sys.argv.remove("--answer")
        from solutions import standings
    unittest.main(verbosity=2)
