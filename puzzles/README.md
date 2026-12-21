# Noriteo · Puzzle Polyglot

12개 오리지널 퍼즐, 각각 5개의 독립 실행형 풀이 소스. 그림을 클릭하면 자세한 문제와 실행법을 볼 수 있다. 문제 카드에는 정답이 표시되지 않는다.

## 퍼즐 갤러리

| [시계공의 금고](01-clock-vault/) | [지하 미로](02-labyrinth/) | [빛의 패널](03-lights-panel/) |
|---|---|---|
| [![시계공의 금고](01-clock-vault/puzzle.png)](01-clock-vault/) | [![지하 미로](02-labyrinth/puzzle.png)](02-labyrinth/) | [![빛의 패널](03-lights-panel/puzzle.png)](03-lights-panel/) |

| [청과 화물 배정](04-cargo-manifest/) | [마블레이스 결승선](05-marble-finish/) | [네 조각 스도쿠](06-mini-sudoku/) |
|---|---|---|
| [![청과 화물 배정](04-cargo-manifest/puzzle.png)](04-cargo-manifest/) | [![마블레이스 결승선](05-marble-finish/puzzle.png)](05-marble-finish/) | [![네 조각 스도쿠](06-mini-sudoku/puzzle.png)](06-mini-sudoku/) |

| [물통의 절반](07-water-transfer/) | [도미노 정원](08-domino-garden/) | [별빛 네트워크](09-star-network/) |
|---|---|---|
| [![물통의 절반](07-water-transfer/puzzle.png)](07-water-transfer/) | [![도미노 정원](08-domino-garden/puzzle.png)](08-domino-garden/) | [![별빛 네트워크](09-star-network/puzzle.png)](09-star-network/) |

| [양팔 저울](10-balance-scale/) | [수정 광산](11-crystal-mine/) | [숨은 모자이크](12-hidden-mosaic/) |
|---|---|---|
| [![양팔 저울](10-balance-scale/puzzle.png)](10-balance-scale/) | [![수정 광산](11-crystal-mine/puzzle.png)](11-crystal-mine/) | [![숨은 모자이크](12-hidden-mosaic/puzzle.png)](12-hidden-mosaic/) |

## 언어와 알고리즘

| 퍼즐 | 핵심 알고리즘 | 언어 5종 |
|---|---|---|
| [시계공의 금고](01-clock-vault/) | 제한 조건 탐색 | Perl, C, Python, C++, JavaScript |
| [지하 미로](02-labyrinth/) | BFS 최단 경로 | JavaScript, C, Bash, Python, AWK |
| [빛의 패널](03-lights-panel/) | 상태 반전, 비트 마스크 | Bash, AWK, Perl, C++, JavaScript |
| [청과 화물 배정](04-cargo-manifest/) | 조합 최적화 | Python, JavaScript, AWK, C, C++ |
| [마블레이스 결승선](05-marble-finish/) | 순열, 백트래킹 | C++, C, Python, Perl, JavaScript |
| [네 조각 스도쿠](06-mini-sudoku/) | 제약 충족·백트래킹 | Python, Perl, C, JavaScript, **Tcl** |
| [물통의 절반](07-water-transfer/) | 상태 공간 BFS | Python, Perl, JavaScript, C, **jq** |
| [도미노 정원](08-domino-garden/) | 도미노 배치 열거 | Perl, C, Python, JavaScript, **AWK** |
| [별빛 네트워크](09-star-network/) | 다익스트라·재귀 CTE | JavaScript, C++, Perl, Python, **SQLite SQL** |
| [양팔 저울](10-balance-scale/) | 3진 탐색 | C++, Python, JavaScript, Perl, **x86-64 Assembly** |
| [수정 광산](11-crystal-mine/) | 동적 계획법 | C, C++, Perl, JavaScript, **Lua** |
| [숨은 모자이크](12-hidden-mosaic/) | 노노그램 제약 탐색 | C, Python, C++, Perl, **Zsh** |

## 구성 및 검증

- 총 12개 퍼즐 / 60개 풀이 소스 / 12개 문제 카드 PNG.
- 각 퍼즐의 모든 풀이가 같은 결과를 출력한다. 1차 25개 및 2차 35개 실행 테스트를 통과했다.
- C/C++은 `-Wall -Wextra -Werror`로 컴파일했다.
- 신규 7개는 일반 후보 4종을 무작위 추첨하고, 비교적 덜 접하는 언어를 하나씩 지정했다(표의 굵은 글씨). SQLite SQL은 Python 내장 SQLite, Lua는 texlua로 실행 검증했다.
- 초기 5개에서 Go는 컴파일러를 사용할 수 없어 재추첨했다.
- 모든 구현은 정답을 직접 계산하며, 문제마다 별도 README에 실행 명령과 접힌 예상 출력이 있다.
