# Noriteo · Puzzle Polyglot 01

오리지널 퍼즐 5개를 각기 다른 프로그래밍 언어 5종으로 해결하는 컬렉션이다. 언어는 현재 실행 환경에서 사용할 수 있는 7종 후보 중 퍼즐마다 중복 없이 무작위 추첨했다. 한 퍼즐에는 5개의 독립 실행형 소스 파일과 문제·실행법을 담은 README가 있다.

| 퍼즐 | 핵심 알고리즘 | 추첨된 언어 |
|---|---|---|
| [시계공의 금고](01-clock-vault/) | 제한 조건 탐색 | Perl, C, Python, C++, JavaScript |
| [지하 미로](02-labyrinth/) | BFS 최단 경로 | JavaScript, C, Bash, Python, AWK |
| [빛의 패널](03-lights-panel/) | 상태 반전, 비트 마스크 | Bash, AWK, Perl, C++, JavaScript |
| [청과 화물 배정](04-cargo-manifest/) | 조합 최적화 | Python, JavaScript, AWK, C, C++ |
| [마블레이스 결승선](05-marble-finish/) | 순열, 백트래킹 | C++, C, Python, Perl, JavaScript |

## 특징

- 각 퍼즐의 조건은 같은 폴더의 모든 언어에서 동일하게 구현한다.
- 정답 출력만 하드코딩한 예제가 아니라 탐색 알고리즘으로 직접 계산한다.
- 모든 프로그램은 외부 라이브러리 없이 독립 실행한다.
- 퍼즐별 README의 예상 출력은 접힌 영역에서 확인할 수 있다.

총 25개 풀이 소스 + 5개 문제 설명 + 이 색인.

## 실행 검증

25개 풀이 모두 독립 실행하여 각 퍼즐의 예상 출력과 정확히 일치함을 확인했다.
C/C++은 `-Wall -Wextra -Werror`로 컴파일했다.
Go는 실제 컴파일러를 사용할 수 없어 해당 추첨을 취소하고 실행 가능한 후보에서 다시 추첨했다.
