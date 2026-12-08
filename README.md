# 잇고하우스 데이터 분석 실습

브런치 연재 [「실무에서 바로 쓰는 데이터 분석」](https://brunch.co.kr/brunchbook/growthwithdata)의 실습 환경입니다. 가상의 생활·식품 D2C 회사 「잇고하우스」의 데이터를 Claude Code로 분석합니다.

- **데이터**: 2024-01-01 ~ 2026-12-31 (3개년), 고객 약 9만 8천 명, 주문 약 64만 건, 테이블 21개 (DuckDB 파일 1개)
- **도구**: Claude Code + DuckDB MCP 서버. AI에게 말로 질문하면 AI가 SQL을 짜서 데이터를 조회합니다
- **위키**: 테이블 사전, 지표 정의, 주의사항 (`wiki/`). Claude Code가 자동으로 읽습니다

## 준비물

| 준비물 | 확인 방법 | 설치 |
| --- | --- | --- |
| Claude Code | `claude --version` | https://docs.claude.com/ko/docs/claude-code/setup |
| uv (Python 도구 실행기) | `uvx --version` | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| git | `git --version` | macOS는 `xcode-select --install` |

macOS와 Linux 기준입니다. Windows는 WSL에서 같은 순서로 따라 하면 됩니다.

## 설치

```bash
git clone https://github.com/datamarketingstudy/itgohouse-lab.git
cd itgohouse-lab
bash setup.sh
```

`setup.sh`가 하는 일:
1. 데이터 파일(`itgohouse-v0.6.zip`)을 이 저장소의 Releases에서 내려받아 `data/itgohouse.duckdb`로 풉니다.
2. Claude Code에 DuckDB MCP 서버 `itgohouse`를 이 폴더 전용으로 등록합니다. 읽기 전용이라 데이터가 바뀌지 않습니다.

직접 하고 싶다면 아래 두 줄과 같습니다.

```bash
# 1) Releases에서 itgohouse-v0.6.zip을 내려받아 data/ 폴더에 풀기
# 2) MCP 서버 등록 (경로는 반드시 절대 경로)
claude mcp add itgohouse --scope local -- uvx mcp-server-motherduck --db-path "$(pwd)/data/itgohouse.duckdb"
```

## 확인

```bash
claude
```

Claude Code가 열리면:
1. `/mcp`를 입력해 `itgohouse`가 connected인지 봅니다.
2. "잇고하우스 데이터에 어떤 테이블이 있는지 보여 줘"라고 물어봅니다.
3. "2026년 11월 매출과 주문 수를 알려 줘"라고 물어봅니다. 위키 정의대로 계산하면 테스트 계정을 뺀 매출 937,689,470원, 주문 22,265건이 나옵니다.

처음 실행할 때 MCP 서버를 내려받느라 연결까지 몇십 초 걸릴 수 있습니다.

## 폴더 구조

| 경로 | 내용 |
| --- | --- |
| `CLAUDE.md` | Claude Code가 이 폴더에서 자동으로 읽는 지침. 위키를 불러온다 |
| `wiki/` | 데이터 위키: 회사 소개, 테이블 사전, 지표 정의, 주의사항, 분석 기록 |
| `data/` | 데이터 파일 자리 (`setup.sh`가 채움, 저장소에는 올라가지 않음) |
| `setup.sh` | 데이터 내려받기와 MCP 등록 |

## 데이터 버전

| 버전 | 기간 | 내려받기 |
| --- | --- | --- |
| v0.6 (현재) | 2024-01-01 ~ 2026-12-31 | Releases의 `itgohouse-v0.6.zip`. 기간을 2026년 말까지 늘려 3개년을 채움 |
| v0.5 | 2024-01-01 ~ 2026-12-04 | Releases의 `itgohouse-v0.5.zip`. 행사 기간의 주문 흐름을 더 실제처럼 다듬음 |
| v0.4 | 2024-01-01 ~ 2026-12-04 | Releases의 `itgohouse-v0.4.zip`. 블랙프라이데이·명절·카테고리 기획전 쿠폰을 행사 기간에 직접 받는 방식으로 바꿈 |
| v0.3 | 2024-01-01 ~ 2026-12-04 | Releases의 `itgohouse-v0.3.zip`. 상품 9개 카테고리 294개, 쿠폰 8종 |
| v0.2 | 2024-01-01 ~ 2026-12-04 | Releases의 `itgohouse-v0.2.zip`. 상품 6개 카테고리 48개, 쿠폰 2종 |

잇고하우스는 실제로 있는 회사가 아닙니다. 고객, 주문, 상품은 모두 시뮬레이션으로 만든 가상 데이터입니다.
