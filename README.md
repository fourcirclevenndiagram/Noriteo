# Noriteo · 코딩 놀이터

딸기 한 상자에 얼마를 써야 남는 장사일까? 서버를 두 배로 늘렸는데 왜 주문을 하나도 받지 못할까? 아래에서 궁금한 주제를 고르고, **카테고리 이름**을 눌러 실험 방법과 코드를 열어 보자.

| [해류의 지문](generative-art/) | [궤도 배송 리그](bot-league/) | [패킷의 여행](network-lab/) |
|---|---|---|
| [![물살의 방향을 따라 그린 곡선](generative-art/01-current.jpg)](generative-art/) | [![세 배송 봇의 경로](bot-league/02-orbit-couriers.jpg)](bot-league/) | [![서울과 도쿄를 잇는 가상 회선](network-lab/01-route-map.jpg)](network-lab/) |

## 시작하기

- **브라우저 실험 14개** · [저장소 ZIP 받기](https://github.com/fourcirclevenndiagram/Noriteo/archive/refs/heads/main.zip) → 압축 풀기 → [play.html](play.html)을 브라우저로 열기. 각 작품의 HTML 하나만 따로 내려받아도 실행할 수 있다. GitHub의 파일 화면에는 소스 코드가 보인다.
- **코드와 로그 실습 12개** · 각 폴더의 안내에 따라 저장소 최상위에서 명령을 실행한다. Python 3.8 이상과 Node.js 16 이상을 사용하며 추가 패키지는 필요 없다. 버그 찾기의 첫 테스트는 일부러 실패하도록 만들었다.
- **처음이라면** · [장애 추리](sre-incidents/)에서 첫 로그만 읽고 원인을 적어 보자. 코드 한 줄 없이도 시작할 수 있다.

## 열세 가지 주제 · 26개 실습

| 번호 | 카테고리 | 첫 번째 | 두 번째 | 실행 환경 |
|---:|---|---|---|---|
| 01 | [버그 찾기](bug-hunting/) | 귤 한 봉지가 두 번 찍혔다 | 사라진 공동 1위 | Python |
| 02 | [봇 리그](bot-league/) | 딸기 경매장 | 궤도 배송 리그 | 브라우저 |
| 03 | [이색 언어](esolang/) | 거꾸로 전광판 | 출발 카운트다운 | Python 실행기 |
| 04 | [장애 추리](sre-incidents/) | 서버를 두 배로 늘렸더니 서비스가 죽었다 | 정오의 주문이 20분 늦게 왔다 | 로그 · Python |
| 05 | [생성 예술](generative-art/) | 해류의 지문 | 달빛 과수원 | 브라우저 |
| 06 | [직접 만드는 컴퓨터](from-scratch/) | 8비트 CPU | 두 번 읽는 어셈블러 | Python |
| 07 | [코드 골프](code-golf/) | 과일 상자 스카이라인 | 마지막 구슬 | Python · Node.js |
| 08 | [시뮬레이션](simulation/) | 유령 정체 실험실 | 숲과 방화선 | 브라우저 |
| 09 | [알고리즘 작곡](algorithmic-music/) | 밀물의 아르페지오 | 세 개의 톱니바퀴 | 브라우저 · MIDI |
| 10 | [괴상한 코드](cursed-code/) | 문자 없는 주문 | 괄호로 찍는 영수증 | Node.js · Python |
| 11 | [1KB 전시관](one-kilobyte/) | 막차의 창가 | 네온 스위치 | 브라우저 |
| 12 | [네트워크 실험실](network-lab/) | 패킷의 여행 | 병목 라우터 | 브라우저 |
| 13 | [버그 박물관](bug-museum/) | 화성으로 간 숫자 10 | 아리안 5와 32,768의 벽 | 브라우저 |

## 어셈블리와 퍼즐

- [어셈블리어 20편](assembly/) · [만델브로 집합](assembly/01_mandelbrot.s)부터 [한글 분해](assembly/20_hangul.s)까지 x86-64 코드를 읽어 본다.
- [그림 퍼즐 22편](puzzles/) · 한 문제를 다섯 언어로 풀어 본다. [마블레이스 결승선](puzzles/05-marble-finish/)이나 [사라진 과일 가격표](puzzles/19-fruit-sum/)부터 시작해 보자.
