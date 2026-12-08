# 지표 정의

회사에서 쓰는 지표의 표준 계산 기준입니다. 따로 말하지 않으면 이 정의로 계산합니다.

## 모든 지표에 공통인 기본값

| 항목 | 기본값 |
| --- | --- |
| 테스트 계정 | 뺀다. `customers.is_test_account = true`인 고객의 주문은 계산에 넣지 않는다 |
| 날짜 기준 | 주문 지표는 `orders.ordered_at`(KST) 기준. 앱 로그는 UTC라서 9시간을 더해 KST로 바꾼 뒤 날짜를 자른다 |
| 월 단위 지표 | 끝난 달만 본다. 기준일(2026-12-04)이 들어 있는 2026년 12월은 아직 끝나지 않았으므로 뺀다 |
| 기간을 말하지 않은 질문 | 가장 최근에 끝난 달(2026년 11월)로 계산하고, 그렇게 했다고 밝힌다 |
| 금액 | 원 단위. 부가세 구분 없음 |

## 매출

| 지표 | 정의 | 비고 |
| --- | --- | --- |
| **매출 (표준)** | `SUM(orders.paid_amount)` | 고객이 결제한 금액. 할인(쿠폰 포함) 뒤, 배송비 포함. 반품 차감 전 |
| 순매출 | 매출 − 해당 주문의 환불 금액 합(`refunds.amount`) | 반품이 접수되어야 차감되므로, 최근 주문의 순매출은 며칠 동안 계속 바뀐다 |
| 상품 매출 | `SUM(order_items.unit_price * quantity)` | 할인 전 상품 금액. 카테고리별·상품별 매출은 이 기준으로 본다 |
| `mart_daily_sales.sales` | `gross_amount − discount_amount`를 카테고리로 나눈 값 | **표준 매출과 다르다.** 테스트 계정 포함, 2025-04-01부터 쿠폰 할인이 빠져 있음. [caveats.md](caveats.md) |

```sql
-- 2026년 11월 매출과 순매출 (테스트 계정 제외)
WITH o AS (
  SELECT o.* FROM orders o JOIN customers c USING (customer_id)
  WHERE NOT c.is_test_account
    AND o.ordered_at >= DATE '2026-11-01' AND o.ordered_at < DATE '2026-12-01'
)
SELECT SUM(o.paid_amount)                             AS sales,
       SUM(o.paid_amount) - COALESCE(SUM(r.amount), 0) AS net_sales
FROM o LEFT JOIN refunds r USING (order_id);
```

## 주문과 고객

| 지표 | 정의 |
| --- | --- |
| 주문 수 | `orders` 행 수. 반품이 접수된 주문(`status = '반품접수'`)도 센다 |
| 구매 고객 수 | 기간 안에 주문한 서로 다른 `customer_id` 수 |
| 주문단가 | 매출 ÷ 주문 수 (= `AVG(paid_amount)`) |
| 월 객단가 | 그달 매출 ÷ 그달 구매 고객 수 |
| 월 구매 횟수 | 그달 주문 수 ÷ 그달 구매 고객 수 |
| 정기배송 매출 비중 | `order_type = '정기'`인 주문의 매출 ÷ 전체 매출 |
| 신규 가입 고객 수 | `customers.signup_at`이 기간 안인 고객 수 (테스트 계정 제외) |

참고 범위(2024~2026년 평균): 주문단가 4~5만 원, 월 객단가 10~12만 원, 월 구매 횟수 2.2~2.5회, 정기배송 매출 비중 15~20%대.

## 재구매율

**60일 재구매율**: 첫 주문을 한 고객 중, 첫 주문 뒤 60일 안에 다시 주문한 고객의 비율.

| 조건 | 내용 |
| --- | --- |
| 대상 | 2024-01-01 이후 가입한 고객. 그 전에 가입한 고객은 2024년 이전 주문이 데이터에 없어서 첫 주문을 알 수 없다 |
| 관찰 기간 | 첫 주문 뒤 60일이 기준일 안에 다 들어오는 고객만 센다 (첫 주문이 기준일 60일 전보다 앞선 고객) |
| 다시 주문 | 첫 주문 시각 뒤, 60일 안의 주문. 일반·정기 모두 포함 |

```sql
WITH o AS (
  SELECT o.* FROM orders o JOIN customers c USING (customer_id)
  WHERE NOT c.is_test_account
),
first AS (
  SELECT o.customer_id, MIN(o.ordered_at) AS first_at
  FROM o JOIN customers c USING (customer_id)
  WHERE c.signup_at >= DATE '2024-01-01'
  GROUP BY 1
  HAVING MIN(o.ordered_at) < DATE '2026-12-04' - INTERVAL 60 DAY
)
SELECT AVG(CASE WHEN EXISTS (
         SELECT 1 FROM o WHERE o.customer_id = f.customer_id
           AND o.ordered_at > f.first_at AND o.ordered_at <= f.first_at + INTERVAL 60 DAY)
       THEN 1 ELSE 0 END) AS repurchase_60d
FROM first f;
```

**월별 코호트 리텐션**: 가입 월이 같은 고객 중 N개월 뒤 그달에 한 번이라도 주문한 고객 비율. `mart_cohort_monthly.retention`에 이미 계산되어 있다 (테스트 계정 제외).

## 반품

| 지표 | 정의 |
| --- | --- |
| 반품률 | 반품이 접수된 주문 수 ÷ 주문 수. 주문 월 기준으로 계산한다 |
| 반품 사유 비중 | `refunds.reason`별 건수 ÷ 반품 건수 |
| 재발송 비율 | `resolution = '재발송'` 건수 ÷ 반품 건수 |

반품은 접수되어야 기록되므로, 최근 1주일 안의 주문은 반품률이 낮게 나온다. 월 반품률은 그달이 끝나고 7일 뒤에 확정된 값으로 본다.

## 정기배송과 멤버십

| 지표 | 정의 |
| --- | --- |
| 정기배송 이용 고객 수 | 기준 시점에 `started_at ≤ 시점`이고 `canceled_at`이 비었거나 시점 뒤인 계약의 고객 수 |
| 정기배송 해지율(월) | 그달 해지한 계약 수 ÷ 그달 초 이용 중인 계약 수 |
| 잇고패스 회원 수 | 기준 시점에 `started_at ≤ 시점`이고 `ended_at`이 비었거나 시점 뒤인 고객 수 |

## 쿠폰

| 지표 | 정의 |
| --- | --- |
| 쿠폰 사용 주문 비율 | 일반 주문 중 `orders.coupon_id`가 있는 주문 수 ÷ 일반 주문 수. 정기배송 주문에는 쿠폰을 쓸 수 없으므로 분모에서 뺀다 |
| 쿠폰 사용률 | 쓴 발급 수(`coupon_issues.used_order_id`가 있는 행) ÷ 발급 수. 쿠폰 종류(`coupons.name`, `type`)별로 나눠 본다 |
| 쿠폰 할인 금액 | `SUM(coupon_issues.discount_applied)`. 2025-04-01 전에는 `orders.discount_amount`에도 들어 있으므로 둘을 더하면 두 번 센다. [caveats.md](caveats.md) 4번 |

## CRM 캠페인

모두 `send_group = '발송'`인 고객만 분모로 씁니다. 같은 고객이 같은 캠페인을 여러 번 열어도 1명으로 셉니다.

| 지표 | 정의 | 비고 |
| --- | --- | --- |
| 열람률 | 열람한 고객 수 ÷ 발송 고객 수 | 알림톡은 열람을 알 수 없어 계산하지 않는다 |
| 클릭률 | 클릭한 고객 수 ÷ 발송 고객 수 | |
| 알림 해제율 | `opt_out` 고객 수 ÷ 발송 고객 수 | 앱 푸시만 |

```sql
-- 2026년 11월 발송 캠페인의 채널별 열람률·클릭률
SELECT k.channel,
       COUNT(DISTINCT e.customer_id || e.campaign_id) FILTER (WHERE e.event_type = 'open') * 1.0
         / COUNT(DISTINCT s.customer_id || s.campaign_id) AS open_rate,
       COUNT(DISTINCT e.customer_id || e.campaign_id) FILTER (WHERE e.event_type = 'click') * 1.0
         / COUNT(DISTINCT s.customer_id || s.campaign_id) AS click_rate
FROM campaigns k
JOIN campaign_sends s ON s.campaign_id = k.campaign_id AND s.send_group = '발송'
LEFT JOIN campaign_events e ON e.campaign_id = s.campaign_id AND e.customer_id = s.customer_id
WHERE k.sent_at >= DATE '2026-11-01' AND k.sent_at < DATE '2026-12-01'
GROUP BY 1;
```

## 광고

| 지표 | 정의 | 비고 |
| --- | --- | --- |
| 클릭률(CTR) | `clicks ÷ impressions` | |
| 클릭당 비용(CPC) | `spend ÷ clicks` | |
| 주문당 광고비(CPA) | `spend ÷ attributed_orders` | 광고 플랫폼이 보고한 마지막 클릭 기준 주문으로 계산한 값이다 |

## 앱 행동

앱 로그는 중복을 지우고 KST로 바꾼 뒤 씁니다. ([caveats.md](caveats.md))

| 지표 | 정의 |
| --- | --- |
| 방문 수 | `event_type = 'visit'` 행 수 (중복 제거 뒤) |
| 방문 기기 수 | 서로 다른 `device_id` 수. 가입하지 않은 기기도 포함 |
| 장바구니 전환율 | 장바구니 이벤트가 있는 세션 수 ÷ 방문 세션 수 |

```sql
-- 중복을 지우고 KST로 바꾼 앱 로그
WITH ev AS (
  SELECT DISTINCT ON (event_id) *, event_at + INTERVAL 9 HOUR AS event_at_kst
  FROM app_events
)
SELECT CAST(event_at_kst AS DATE) AS date, COUNT(*) FILTER (WHERE event_type = 'visit') AS visits
FROM ev
WHERE event_at_kst >= DATE '2026-11-01' AND event_at_kst < DATE '2026-12-01'
GROUP BY 1 ORDER BY 1;
```
