# Noriteo · Puzzle Polyglot

퍼즐 22개를 그림으로 풀고, 문제마다 다섯 언어로 작성한 코드를 비교할 수 있다. 카드를 누르면 문제와 실행 방법이 열린다.

## 심화 퍼즐 13–22

새 문제에서는 힌트와 정답을 따로 펼칠 수 있다. [기존 퍼즐 01–12](#기존-퍼즐) · [언어와 알고리즘](#언어와-알고리즘)

| [13 · 빙하 금고](13-frost-vault/) | [14 · 지붕 너머의 도시](14-skyline/) |
|---|---|
| [![빙하 금고](13-frost-vault/puzzle.png)](13-frost-vault/) | [![지붕 너머의 도시](14-skyline/puzzle.png)](14-skyline/) |

| [15 · 뒤집힌 불판](15-ember-stack/) | [16 · 어긋난 시계탑](16-clockwork/) |
|---|---|
| [![뒤집힌 불판](15-ember-stack/puzzle.png)](15-ember-stack/) | [![어긋난 시계탑](16-clockwork/puzzle.png)](16-clockwork/) |

| [17 · 야간 체크포인트](17-night-circuit/) | [18 · 두 수정의 광선](18-mirror-lab/) |
|---|---|
| [![야간 체크포인트](17-night-circuit/puzzle.png)](17-night-circuit/) | [![두 수정의 광선](18-mirror-lab/puzzle.png)](18-mirror-lab/) |

| [19 · 사라진 과일 가격표](19-fruit-sum/) | [20 · 여덟 구역의 퀸](20-orchard-queens/) |
|---|---|
| [![사라진 과일 가격표](19-fruit-sum/puzzle.png)](19-fruit-sum/) | [![여덟 구역의 퀸](20-orchard-queens/puzzle.png)](20-orchard-queens/) |

| [21 · 등불 하나의 다리](21-lantern-bridge/) | [22 · 마지막 순찰](22-last-patrol/) |
|---|---|
| [![등불 하나의 다리](21-lantern-bridge/puzzle.png)](21-lantern-bridge/) | [![마지막 순찰](22-last-patrol/puzzle.png)](22-last-patrol/) |

## 기존 퍼즐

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

13~22번은 일반 후보에서 세 언어를 무작위로 뽑고, 비교적 접할 기회가 적은 언어 두 개를 더했다. 굵은 글씨로 표시한 언어의 실행법은 각 문제에 있다.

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
| [빙하 금고](13-frost-vault/) | 수집 상태를 포함한 BFS | Python, C, C++, **Tcl**, **Lua** |
| [지붕 너머의 도시](14-skyline/) | 순열과 제약 조건 탐색 | C, C++, Perl, **Lua**, **AWK** |
| [뒤집힌 불판](15-ember-stack/) | BFS와 반복 심화 탐색 | Python, C, JavaScript, **Tcl**, **Lua** |
| [어긋난 시계탑](16-clockwork/) | 나머지 조건과 오류 판별 | C++, JavaScript, Perl, **jq**, **PostScript** |
| [야간 체크포인트](17-night-circuit/) | 방문 순서가 있는 순회 최적화 | C, C++, Perl, **AWK**, **SQLite SQL** |
| [두 수정의 광선](18-mirror-lab/) | 부분집합 탐색과 광선 추적 | Python, JavaScript, Perl, **Tcl**, **Lua** |
| [사라진 과일 가격표](19-fruit-sum/) | 자릿수와 올림 추론 | C++, JavaScript, Perl, **jq**, **SQLite SQL** |
| [여덟 구역의 퀸](20-orchard-queens/) | 구역과 대각선 제약 탐색 | C, C++, JavaScript, **Tcl**, **AWK** |
| [등불 하나의 다리](21-lantern-bridge/) | 최단 시간과 경우의 수 DP | C, JavaScript, Perl, **Tcl**, **Lua** |
| [마지막 순찰](22-last-patrol/) | 해밀턴 경로와 최소 회전 탐색 | Python, C++, Perl, **Lua**, **AWK** |

## 구성 및 실행 검증

| 구간 | 문제 카드 | 실행한 풀이 |
|---|---:|---:|
| 01–05 | 5 | 25 |
| 06–12 | 7 | 35 |
| 13–22 | 10 | 50 |
| 합계 | 22 | 110 |

각 구간을 추가할 때 프로그램을 개별 실행하고 문제별 예상 출력과 대조했다. C와 C++은 `-Wall -Wextra -Werror` 옵션으로 컴파일했다. Lua는 TeX Live의 `texlua`, SQLite SQL은 Python 표준 라이브러리의 SQLite 엔진, PostScript는 Ghostscript로 확인했다.

01–05의 초기 추첨에서 Go 컴파일러를 사용할 수 없어 해당 언어를 다시 뽑았다. 06–12에는 문제마다 비교적 덜 쓰이는 언어를 하나씩 배정했다.
