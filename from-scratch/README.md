[Noriteo](../) / From Scratch

# 바이트에서 시작하는 작은 컴퓨터

첫 번째 실험에서 기계어를 실행할 CPU를 만들고, 두 번째 실험에서는 그 CPU가 읽을 기계어를 직접 만든다. 이곳의 명령은 학습용으로 설계한 가상 명령어다. 기존 [x86-64 예제](../assembly/)와는 문법이 다르다. 저장소 최상위 폴더에서 Python 3로 실행한다.

## 01 · [8비트 CPU](cpu.py)

250에 10을 더하면 이 기계는 무엇을 출력할까? 실행 전에 두 줄의 출력을 예상해 보자.

```sh
python3 from-scratch/cpu.py --trace
python3 from-scratch/cpu.py "01 03 04 03 01 05 02 00" --trace
```

누산기 `A`는 계산 중인 값을 담는다. 프로그램 카운터 `PC`는 다음에 읽을 ROM 바이트를 가리킨다. 프로그램을 담는 ROM은 최대 256바이트이며, 따로 마련한 RAM 256바이트는 실행할 때마다 0으로 초기화한다. 추적 화면의 PC와 A는 16진수, 맨 아래 OUT의 결과는 10진수다. 실행은 HLT에서 끝나며 4,096개 명령을 넘기면 오류로 중단한다.

| 기계어 | 명령 | 하는 일 |
|---|---|---|
| `00` | HLT | 정지 |
| `01 nn` | LDI n | A에 n을 넣는다 |
| `02 nn` | ADD n | A에 n을 더한다 |
| `03 nn` | SUB n | A에서 n을 뺀다 |
| `04` | OUT | A를 출력 목록에 추가한다 |
| `05 nn` | JNZ n | A가 0이 아니면 ROM의 n번 바이트로 이동한다 |
| `06 nn` | STA n | A를 RAM의 n번 칸에 저장한다 |
| `07 nn` | LD n | RAM의 n번 칸을 A로 읽는다 |
| `08 nn` | ADDM n | RAM의 n번 칸을 A에 더한다 |

<details><summary>두 프로그램의 출력과 이유</summary>

첫 프로그램은 `OUT 4`를 출력한다. 250 + 10은 260이고 하위 8비트만 남기면 4다. 두 번째는 `OUT 3 2 1`이다. 시작값을 넣는 LDI가 2바이트라 OUT의 주소가 02다. A가 0이 되는 순간 JNZ를 통과해 HLT에 도달한다.

</details>

## 02 · [두 번 읽는 어셈블러](assembler.py)

```sh
python3 from-scratch/assembler.py --run
python3 from-scratch/assembler.py --trace
```

내장 예제는 1부터 5까지 하나씩 더하며 삼각수 `1 3 6 10 15`를 출력한다. `RAM[0]`은 이번에 더할 수이고 `RAM[1]`은 지금까지 더한 합이다. `--trace`에서 `JNZ`가 돌아가는 위치를 찾아보자.

직접 조립하려면 아래 내용을 저장소 최상위 폴더의 `count.asm`에 저장하고 `python3 from-scratch/assembler.py count.asm --run`으로 첫 실험의 두 번째 프로그램과 기계어를 비교하자. 명령 이름은 대소문자를 구분하지 않고 레이블은 구분한다. 숫자는 십진수나 `0x`, `0b` 접두사로 적는다.

```asm
LDI 3
again: OUT
SUB 1
JNZ again
HLT
```

**도전** · `LDI 3` 바로 다음에 `ADD 2` 한 줄을 넣으면 JNZ의 목적지와 출력은 어떻게 달라질까?

<details><summary>주소 계산 과정</summary>

첫 번째 통과에서 LDI가 2바이트, ADD가 2바이트를 차지해 `again`의 주소가 02에서 04로 바뀐다. 두 번째 통과에서 `JNZ again`이 `05 04`로 조립된다. 결과는 `OUT 5 4 3 2 1`이다. 앞으로 나올 레이블도 같은 원리로 참조할 수 있다.

</details>

[검증 코드](test_machine.py)로 덧셈과 뺄셈의 범위 처리, 메모리 초기화, 전방·후방 분기, 잘못된 입력 처리를 함께 확인한다.

```sh
python3 from-scratch/test_machine.py
```
