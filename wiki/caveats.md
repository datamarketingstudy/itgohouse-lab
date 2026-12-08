# 데이터 주의사항

데이터를 있는 그대로 집계하면 틀리기 쉬운 곳입니다. 분석 전에 확인합니다.

| # | 항목 | 내용 | 처리 방법 |
| --- | --- | --- | --- |
| 1 | 앱 로그 시간대 | `app_events.event_at`만 UTC다. 나머지 시간 컬럼은 모두 KST | `event_at + INTERVAL 9 HOUR`로 KST로 바꾼 뒤 날짜를 자른다 |
| 2 | 앱 로그 중복 | 같은 `event_id`가 두 번 들어간 행이 약 25만 개(약 2%) 있다 | `SELECT DISTINCT ON (event_id) * FROM app_events`로 지운다 |
| 3 | 테스트 계정 | 직원 테스트 계정 12명의 주문 323건이 섞여 있다. 금액이 100원, 1,000원처럼 비정상인 주문이 많다 | `customers.is_test_account = false`인 고객만 쓴다. 이 컬럼 말고는 구분할 방법이 없다 |
| 4 | 쿠폰 할인 기록 방식 변경 | **2025-04-01부터** `orders.discount_amount`에 쿠폰 할인이 빠졌다. 그 뒤 쿠폰 할인은 `coupon_issues.discount_applied`에만 남는다. 무료배송 쿠폰은 기간 내내 `discount_amount`에 들어가지 않고 `shipping_fee`가 0이 된다 | 할인 금액을 볼 때는 `discount_amount`와 `coupon_issues.discount_applied`를 합친다. 매출은 기간 내내 기준이 같은 `paid_amount`로 본다 |
| 5 | 집계 테이블 매출 | `mart_daily_sales.sales`는 표준 매출과 다르다. 테스트 계정 포함, 반품 차감 없음, 배송비 제외이고, 4번 때문에 2025-04-01부터 쿠폰 할인만큼 커진다 | 공식 매출은 `orders`에서 [metrics.md](metrics.md) 정의로 다시 계산한다 |
| 6 | 늦게 들어오는 반품 | 반품은 접수일이 되어야 `refunds`에 들어오고, 그때 주문 `status`가 `반품접수`로 바뀐다. 접수는 배송 뒤 최대 7일까지 들어온다 | 월말 주문의 반품은 다음 달에 기록된다. 그래서 어제 본 지난달 순매출과 오늘 본 값이 다를 수 있다. 월 반품률은 그달이 끝나고 7일 뒤에 본다 |
| 7 | 앱 로그 ID 두 가지 | 앱 로그는 기기 ID(`device_id`)와 고객 ID(`customer_id`)로 사람을 구분한다. 가입 전 방문과 로그인하지 않은 방문은 `customer_id`가 비어 있다(약 131만 행) | 가입 전 행동까지 고객에 붙이려면, 같은 `device_id`에 `customer_id`가 찍힌 행을 찾아 그 고객으로 이어 붙인다. 기기 하나는 고객 한 명만 쓴다 |
| 8 | 가입 경로 빈 값 | `customers.signup_channel`이 비어 있는 고객이 5,899명 있다 | `'알 수 없음'`으로 따로 묶는다. 빼면 경로별 비중이 달라진다 |
| 9 | 가입 경로·광고 주문 집계 방식 | `customers.signup_channel`과 `ad_spend_daily.attributed_orders`는 모두 마지막 클릭 기준이다 | 채널 성과를 말할 때 이 기준으로 센 값이라는 것을 함께 밝힌다 |
| 10 | 2024년 이전 가입 고객 | 2020~2023년에 가입한 고객 50,012명은 2024년 이전 주문이 데이터에 없다 | 첫 구매, 신규 고객 지표는 2024-01-01 이후 가입 고객으로 계산한다 |
| 11 | 상품 가격 | `products.price`는 처음 판매 가격이다. 2025-07-01에 베이커리 31개 상품 가격이 올랐다 | 특정 시점 가격은 `price_history`를 반영하고, 실제 판매 단가는 `order_items.unit_price`를 쓴다 |
| 12 | 캠페인 대조 집단 | `campaign_sends`에는 보내지 않은 대조 집단(`send_group = '대조'`) 행도 있다. 이 행은 `sent_at`이 비어 있다 | 발송 수, 열람률을 셀 때는 `send_group = '발송'`만 쓴다 |
