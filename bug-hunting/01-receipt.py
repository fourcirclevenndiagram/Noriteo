"""귤 한 봉지가 두 번 찍혔다. receipt만 고쳐서 다섯 테스트를 통과시켜 보자."""
import sys
import unittest


def receipt(scans):
    """영수증 한 장에서 일어난 스캔을 받아 청구액을 원 단위로 돌려준다.

    한 행은 (계산대, 순번, 상품, 가격). 계산대와 순번이 모두 같으면
    같은 스캔을 다시 보낸 것이다. 재전송이 늦게 도착할 수도 있다.
    """
    total = 0
    last = None
    for till, number, fruit, price in scans:
        ticket = (till, number)
        if ticket != last:
            total += price
        last = ticket
    return total


# 아래는 판정용 코드다. 입력과 기대 금액을 비교해 오작동하는 조건을 좁힌다.
class ReceiptTests(unittest.TestCase):
    orange = ("A", 17, "귤", 5500)
    pear = ("A", 18, "배", 3000)

    def test_immediate_retry(self):
        self.assertEqual(receipt([self.orange, self.orange]), 5500)

    def test_delayed_retry(self):
        self.assertEqual(receipt([self.orange, self.pear, self.orange]), 8500)

    def test_real_second_bag(self):
        self.assertEqual(receipt([self.orange, ("A", 19, "귤", 5500)]), 11000)

    def test_other_till(self):
        self.assertEqual(receipt([self.orange, ("B", 17, "귤", 5500)]), 11000)

    def test_independent_receipts(self):
        self.assertEqual(receipt([]), 0)
        self.assertEqual(receipt([self.orange]), 5500)
        self.assertEqual(receipt([self.orange]), 5500)


if __name__ == "__main__":
    # 같은 테스트를 내 풀이와 참고 풀이에 각각 적용할 수 있다.
    if "--answer" in sys.argv:
        sys.argv.remove("--answer")
        from solutions import receipt
    unittest.main(verbosity=2)
