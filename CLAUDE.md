# 잇고하우스 데이터 분석 작업 폴더

이 폴더는 가상의 생활·식품 D2C 회사 「잇고하우스」의 데이터를 분석하는 곳이다. 데이터는 DuckDB 파일 `data/itgohouse.duckdb` 하나에 들어 있고, Claude Code에 등록된 MCP 서버 `itgohouse`로 조회한다 (읽기 전용).

## 조회 방법
- 데이터는 MCP 서버 `itgohouse`의 도구로 조회한다: `list_tables`(테이블 목록), `list_columns`(컬럼 목록), `execute_query`(SQL 실행, DuckDB 문법).
- 한 번에 돌려받는 결과는 최대 1,024행이다. 원본 행을 가져오지 말고 SQL 안에서 집계한다.
- 데이터는 읽기만 한다. INSERT, UPDATE, DELETE, CREATE TABLE 같은 쓰기 SQL은 실행하지 않는다.

## 분석 전에 반드시 지킬 것
- 질문에 답하기 전에 이 폴더의 위키(`wiki/`)를 따른다. 지표는 `wiki/metrics.md`의 정의로 계산하고, `wiki/caveats.md`의 주의사항을 확인한다. 테이블과 컬럼의 뜻은 `wiki/tables.md`에 있다.
- 위키 정의와 다르게 계산해야 하면, 무엇을 왜 다르게 했는지 답에 적는다.
- 지표 이름만 있고 기간이나 조건이 빠진 질문은 위키의 기본값으로 계산하고, 어떤 기본값을 썼는지 답에 밝힌다.
- 답에는 결과 숫자와 함께 실행한 SQL을 붙인다.
- 분석을 마치면 `wiki/analysis-log.md`에 질문, 정의, 결과, 남은 의문을 한 항목으로 남긴다.

## 위키
@wiki/README.md
@wiki/caveats.md
@wiki/metrics.md
