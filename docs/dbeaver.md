# DBeaver로 직접 SQL 조회하기

Claude Code 없이 SQL을 직접 써 보고 싶을 때는 DBeaver 같은 SQL 도구로 데이터 파일을 열면 됩니다. DuckDB는 서버 없이 파일 하나로 동작하므로, 파일 경로만 알려 주면 바로 연결됩니다.

- 준비물: [DBeaver Community](https://dbeaver.io/download/) (무료). Apple 칩(M1 이후) Mac이면 **Apple Silicon**용을 받으세요. 이유는 아래 [문제 해결](#문제-해결)에 있습니다.
- 데이터 파일: `setup.sh`를 실행했다면 `itgohouse-lab/data/itgohouse.duckdb`에 있습니다.

## 1. 연결 만들기

### 1-1. DuckDB 고르기

메뉴 **데이터베이스 → 새 데이터베이스 연결**을 누르고, 검색 칸에 `duckdb`를 입력해 DuckDB를 고른 뒤 **다음**을 누릅니다.

![DuckDB 고르기](images/dbeaver/01-select-duckdb.png)

### 1-2. 파일 경로 넣기

**Path** 칸 옆의 **Open ...**을 눌러 `data/itgohouse.duckdb` 파일을 고릅니다. 경로를 직접 써도 됩니다.

![파일 경로 넣기](images/dbeaver/02-path.png)

> 그림의 `${home}`은 DBeaver가 내 홈 폴더(`/Users/내이름`)로 바꿔 읽는 변수입니다. 저장소를 받은 위치에 맞춰 쓰면 됩니다.

### 1-3. 드라이버 내려받기

처음 연결할 때 한 번, DuckDB 드라이버를 내려받겠냐고 묻습니다. **Download**를 누릅니다.

![드라이버 내려받기](images/dbeaver/03-driver-download.png)

### 1-4. 연결 테스트

왼쪽 아래 **Test Connection ...**을 눌러 `Connected`가 뜨면 성공입니다. 그다음 **Connection details (name, type, ...)**에서 연결 이름을 `itgohouse`처럼 알아보기 쉽게 바꾸고 **완료**를 누릅니다.

![연결 테스트](images/dbeaver/04-test-connection.png)

### 1-5. 읽기 전용으로 바꾸기 (권장)

실습 데이터가 실수로 바뀌지 않도록 읽기 전용으로 엽니다. 왼쪽 연결 목록에서 `itgohouse`를 고르고 `F4`(연결 편집)를 누른 뒤, **Driver properties** 탭 아래쪽의 ➕ 버튼으로 속성을 하나 추가합니다.

| 이름 | 값 |
| --- | --- |
| `duckdb.read_only` | `true` |

![읽기 전용 속성](images/dbeaver/06-read-only-property.png)

> **General** 화면의 **Read-only connection** 체크박스는 켜지 마세요. DuckDB에서는 이 체크박스로 읽기 전용을 바꿀 수 없어 `Can't change read-only status on connection level` 오류가 납니다. 위의 드라이버 속성을 쓰세요.

읽기 전용으로 열어 두면 Claude Code(MCP 서버)나 Python에서 같은 파일을 동시에 열어도 충돌하지 않습니다. DuckDB 파일은 한 프로그램이 쓰기 모드로 열고 있으면 다른 프로그램이 열 수 없기 때문입니다.

### 1-6. 테이블 확인

연결을 펼치면 `itgohouse → main → 테이블` 아래에 테이블 21개가 보입니다.

![테이블 목록](images/dbeaver/07-tables.png)

## 2. 데이터 구조를 파악하는 첫 조회

연결을 고르고 **SQL 편집기 → 새 SQL 스크립트**(`Ctrl + ]`)를 엽니다. 아래 쿼리를 붙여 넣고 커서를 쿼리 안에 둔 채 `Cmd + Enter`(Windows는 `Ctrl + Enter`)를 누르면 실행됩니다.

처음 보는 데이터는 대개 이 순서로 봅니다. 어떤 테이블이 있는지 보고, 컬럼을 확인하고, 실제 값을 몇 줄 본 다음, 기간과 규모, 값의 분포를 봅니다.

### 1) 테이블 목록과 대략적인 행 수

```sql
SELECT table_name, estimated_size AS row_count, column_count
FROM duckdb_tables()
ORDER BY table_name;
```

`duckdb_tables()`는 DuckDB가 가진 테이블 정보를 돌려주는 함수입니다. 어느 테이블이 크고 작은지 한눈에 보입니다. `app_events`(약 1,350만 행)처럼 큰 테이블은 조회할 때 기간 조건을 거는 습관을 들이는 것이 좋습니다.

![테이블 목록과 행 수](images/dbeaver/08-q1-tables.png)

### 2) 컬럼 이름과 타입

```sql
DESCRIBE orders;
```

테이블 이름만 바꿔 가며 실행하면 됩니다. 컬럼 뜻은 [테이블 사전](../wiki/tables.md)에 있습니다.

![컬럼 구조](images/dbeaver/09-q2-describe.png)

### 3) 실제 데이터 몇 줄 훑어보기

```sql
SELECT *
FROM orders
LIMIT 10;
```

값이 어떤 모양인지 봅니다. 날짜 형식, ID 규칙, 비어 있는 값(`[NULL]`)이 얼마나 있는지 같은 것들입니다.

![데이터 샘플](images/dbeaver/10-q3-sample.png)

### 4) 데이터 기간과 규모

```sql
SELECT MIN(ordered_at)             AS first_order
     , MAX(ordered_at)             AS last_order
     , COUNT(*)                    AS orders
     , COUNT(DISTINCT customer_id) AS customers
FROM orders;
```

데이터가 언제부터 언제까지 있는지, 주문과 주문 고객이 몇 명인지 확인합니다.

![기간과 규모](images/dbeaver/11-q4-overview.png)

### 5) 범주형 컬럼의 값 분포

```sql
SELECT order_type, status, COUNT(*) AS orders
FROM orders
GROUP BY ALL
ORDER BY orders DESC;
```

`GROUP BY ALL`은 집계 함수가 아닌 컬럼을 모두 묶어 주는 DuckDB 문법입니다. 컬럼에 어떤 값이 들어 있는지, 각각 얼마나 되는지 봅니다.

![값 분포](images/dbeaver/12-q5-distribution.png)

### 6) 월별 추이

```sql
SELECT strftime(ordered_at, '%Y-%m') AS month
     , COUNT(*)                      AS orders
FROM orders
GROUP BY ALL
ORDER BY month;
```

![월별 주문 수](images/dbeaver/13-q6-monthly.png)

이 숫자는 아무것도 빼지 않은 전체 주문 수입니다. 예를 들어 2026년 11월은 22,270건으로 나오는데, 위키의 지표 정의대로 테스트 계정 주문을 빼면 22,265건입니다. 실제 분석에서는 [지표 정의](../wiki/metrics.md)와 [주의사항](../wiki/caveats.md)을 먼저 읽고 조건을 거세요.

## 문제 해결

| 증상 | 원인과 해결 |
| --- | --- |
| `DuckDB JNI library not found ... libduckdb_java.so_macos_amd64` | Apple 칩 Mac에 Intel(x86_64)용 DBeaver가 깔려 있는 경우입니다. 최신 DuckDB 드라이버(2.x)는 Intel Mac용 파일을 넣지 않습니다. **Apple Silicon용 DBeaver를 다시 설치**하는 것이 가장 깔끔합니다. 그대로 쓰려면 드라이버 버전을 1.5.6으로 고르세요: 연결 편집 → **Driver Settings** → **Libraries** 탭 → **Download/Update** → Version 칸을 눌러 `1.5.6.0` 선택 → Download. |
| `Can't change read-only status on connection level` | **Read-only connection** 체크박스를 켠 경우입니다. 체크를 끄고 [1-5](#1-5-읽기-전용으로-바꾸기-권장)의 드라이버 속성을 쓰세요. |
| `Can't open a connection to same database file with a different configuration` | 같은 파일을 다른 설정(쓰기/읽기 전용)으로 이미 연 적이 있어서 DBeaver 안에 남아 있는 경우입니다. DBeaver를 껐다 켜면 해결됩니다. |
| `Could not set lock on file` | 다른 프로그램(Python, DuckDB CLI 등)이 같은 파일을 쓰기 모드로 열고 있습니다. 그 프로그램을 닫거나 양쪽 모두 읽기 전용으로 여세요. |
