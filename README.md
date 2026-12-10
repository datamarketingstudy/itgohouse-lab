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
1. 데이터 파일(`itgohouse-v0.7.zip`)을 이 저장소의 Releases에서 내려받아 `data/itgohouse.duckdb`로 풉니다.
2. Claude Code에 DuckDB MCP 서버 `itgohouse`를 이 폴더 전용으로 등록합니다. 읽기 전용이라 데이터가 바뀌지 않습니다.

직접 하고 싶다면 아래 두 줄과 같습니다.

```bash
# 1) Releases에서 itgohouse-v0.7.zip을 내려받아 data/ 폴더에 풀기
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

## SQL 도구로 직접 조회하기 (선택)

데이터 파일 `data/itgohouse.duckdb`는 DBeaver 같은 SQL 도구로도 열 수 있습니다. AI가 짠 SQL을 직접 돌려 보거나, 데이터를 손으로 훑어볼 때 씁니다.

1. DBeaver에서 **새 데이터베이스 연결 → DuckDB**를 고르고 Path에 `data/itgohouse.duckdb`를 지정합니다.
2. Driver properties에 `duckdb.read_only` = `true`를 넣어 읽기 전용으로 엽니다.
3. 데이터 구조를 파악하는 첫 조회 SQL 여섯 개를 실행해 봅니다.

화면별 설정 방법, 조회 SQL, 자주 나는 오류는 [DBeaver로 직접 SQL 조회하기](docs/dbeaver.md)에 정리했습니다.

![DBeaver 조회 화면](docs/images/dbeaver/08-q1-tables.png)

## 폴더 구조

| 경로 | 내용 |
| --- | --- |
| `CLAUDE.md` | Claude Code가 이 폴더에서 자동으로 읽는 지침. 위키를 불러온다 |
| `wiki/` | 데이터 위키: 회사 소개, 테이블 사전, 지표 정의, 주의사항, 분석 기록 |
| `docs/` | DBeaver 연결 안내 같은 보조 문서와 그림 |
| `data/` | 데이터 파일 자리 (`setup.sh`가 채움, 저장소에는 올라가지 않음) |
| `setup.sh` | 데이터 내려받기와 MCP 등록 |

## 데이터 버전

| 버전 | 기간 | 내려받기 |
| --- | --- | --- |
| v0.7 (현재) | 2024-01-01 ~ 2026-12-31 | Releases의 `itgohouse-v0.7.zip`. v0.6에 리뷰 본문(`reviews.content`)을 더했고, 다른 숫자는 v0.6과 같습니다 |

이전 버전을 이미 받았다면 `data/itgohouse.duckdb`를 지우고 `bash setup.sh`를 다시 실행하면 새 버전으로 바뀝니다.

잇고하우스는 실제로 있는 회사가 아닙니다. 고객, 주문, 상품은 모두 시뮬레이션으로 만든 가상 데이터입니다.
