"""정숫값인 동시에 다음 품목을 받을 수 있는 영수증."""
import argparse


class Receipt(int):
    # int처럼 생성 후 숫자를 고칠 수 없는 타입은 __new__에서 값을 정한다.
    def __new__(cls, rows=()):
        total = sum(price * count for _, price, count in rows)
        slip = super().__new__(cls, total)
        slip.rows = tuple(rows)
        return slip

    def __call__(self, item=None, price=0, count=1):
        # 빈 괄호를 만나면 그 시점의 영수증을 인쇄할 문자열로 돌려준다.
        if item is None:
            lines = [
                f"{item}  {price:,} × {n} = {price * n:,}원"
                for item, price, n in self.rows
            ]
            return "\n".join(lines + [f"합계  {self:,}원"])
        if type(price) is not int or type(count) is not int or count < 1:
            raise ValueError("단가는 정수, 개수는 양의 정수여야 합니다.")
        # 기존 영수증은 그대로 두고 한 줄이 더 있는 새 정수 객체를 만든다.
        return Receipt(self.rows + ((item, price, count),))


def plain_total(count):
    # 같은 장바구니를 평범한 리스트와 합산으로 구현한 비교용 풀이.
    items = [("딸기", 9900, count), ("사과", 3500, 1), ("쿠폰", -1000, 1)]
    return sum(price * qty for _, price, qty in items)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("count", nargs="?", type=int, choices=range(1, 10), default=2)
    count = parser.parse_args().count
    base = Receipt()("딸기", 9900, count)("사과", 3500)
    sale = base("쿠폰", -1000)
    assert sale == plain_total(count) and base - sale == 1000
    print(sale())
    print(f"쿠폰 전  {base:,}원")
    print(f"두 바구니 합산  {sale + base:,}원")


if __name__ == "__main__":
    main()
