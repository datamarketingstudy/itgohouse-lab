# 테이블 사전

테이블마다 한 행이 무엇인지, 컬럼이 무슨 뜻인지 적습니다. 행 수는 기준일 2026-12-31 데이터 기준입니다.

- 시간 컬럼은 모두 한국 시간(KST)입니다. **`app_events.event_at`만 세계 표준시(UTC)입니다.** ([caveats.md](caveats.md))
- 금액은 모두 원 단위 정수입니다.
- ID 접두어: 고객 `C`, 주문 `O`, 상품 `P`, 결제 `PAY`, 반품 `R`, 쿠폰 발급 `I`, 캠페인 `CM`

## 테이블 목록

| 구분 | 테이블 | 한 행 | 행 수 |
| --- | --- | --- | --- |
| 고객 | `customers` | 고객 1명 | 97,946 |
| 고객 | `memberships` | 잇고패스 가입 기간 1건 | 11,233 |
| 상품 | `products` | 상품 1개 | 294 |
| 상품 | `price_history` | 가격 변경 1건 | 31 |
| 상품 | `inventory_daily` | 상품별 하루 재고 | 322,224 |
| 주문 | `orders` | 주문 1건 | 640,328 |
| 주문 | `order_items` | 주문에 담긴 상품 1줄 | 1,620,668 |
| 주문 | `payments` | 결제 1건 | 640,328 |
| 주문 | `refunds` | 반품 접수 1건 | 20,227 |
| 주문 | `subscriptions` | 정기배송 계약 1건 | 25,806 |
| 주문 | `reviews` | 리뷰 1건 | 55,293 |
| 마케팅 | `coupons` | 쿠폰 종류 1개 | 660 |
| 마케팅 | `coupon_issues` | 고객에게 쿠폰 발급 1건 | 998,569 |
| 마케팅 | `campaigns` | CRM 캠페인 1개 | 1,427 |
| 마케팅 | `campaign_sends` | 캠페인 대상 고객 1명 | 4,203,519 |
| 마케팅 | `campaign_events` | 열람·클릭·알림 해제 1건 | 649,460 |
| 마케팅 | `ad_spend_daily` | 광고 채널별 하루 실적 | 4,384 |
| 행동 | `app_events` | 앱·웹 행동 로그 1건 | 13,514,220 |
| 집계 | `mart_daily_sales` | 날짜·카테고리별 매출 | 9,864 |
| 집계 | `mart_cohort_monthly` | 가입월 코호트·주문월별 구매 고객 | 2,394 |
| 운영 | `etl_runs` | 데이터 적재 실행 기록 1건 | 1 |

## 고객

### `customers`
| 컬럼 | 뜻 |
| --- | --- |
| `customer_id` | 고객 ID |
| `signup_at` | 회원가입 시각. 2020~2023년 가입 고객도 있다 |
| `signup_channel` | 가입 경로: 자연 유입, 브랜드 검색, 검색광고, SNS 광고, 제휴. 가입 직전 마지막으로 클릭한 경로로 기록된다. 비어 있으면(5,899명) 경로를 알 수 없는 고객 |
| `birth_year` | 출생 연도 |
| `gender` | F, M |
| `region` | 서울, 경기, 인천, 부산, 대구, 대전, 광주, 기타 |
| `is_test_account` | 직원 테스트 계정이면 true (12명). [caveats.md](caveats.md) |

### `memberships`
| 컬럼 | 뜻 |
| --- | --- |
| `membership_id` | 가입 1건의 ID. 한 고객이 해지 뒤 다시 가입하면 행이 하나 더 생긴다 |
| `customer_id` | 고객 ID |
| `started_at` | 가입 시각 |
| `ended_at` | 해지 시각. 비어 있으면 기준일 현재 이용 중 |
| `plan` | 멤버십 이름. 모두 `잇고패스` |
| `monthly_fee` | 월 이용료 4,900원 |

## 상품

### `products`
| 컬럼 | 뜻 |
| --- | --- |
| `product_id` | 상품 ID (P101~P394) |
| `name` | 상품 이름. 같은 상품이라도 용량·입수·맛이 다르면 상품 ID가 다르다 (예: `그릭요거트 500g`, `그릭요거트 1kg`) |
| `category` | 유제품, 간편식, 베이커리, 음료, 생활 소모품, 건강식품, 간식, 반려동물, 유아식 |
| `price` | **처음 판매 가격.** 가격이 바뀐 상품은 `price_history`를 함께 봐야 한다 |
| `cost` | 원가 |
| `shelf_life_days` | 유통기한(일) |
| `launched_at` | 출시일 |

### `price_history`
| 컬럼 | 뜻 |
| --- | --- |
| `product_id` | 상품 ID |
| `changed_at` | 가격이 바뀐 시각 |
| `old_price`, `new_price` | 바뀌기 전 가격, 바뀐 가격 |

### `inventory_daily`
| 컬럼 | 뜻 |
| --- | --- |
| `date` | 날짜 |
| `product_id` | 상품 ID |
| `stock_qty` | 그날 마감 재고 수량 |
| `near_expiry_qty` | 그중 다음 날 기준으로 유통기한이 임박한 수량 |
| `disposed_qty` | 그날 폐기한 수량 |
| `clearance_discount` | 그날 임박 상품에 적용한 할인율 (0.3 = 30%). 할인하지 않은 날은 0 |

## 주문

### `orders`
| 컬럼 | 뜻 |
| --- | --- |
| `order_id` | 주문 ID |
| `customer_id` | 주문한 고객 ID. 비회원 주문은 없다 |
| `ordered_at` | 주문 시각 |
| `platform` | app, web |
| `order_type` | `일반` 또는 `정기`(정기배송으로 자동 생성된 주문) |
| `subscription_id` | 정기 주문이면 정기배송 계약 ID |
| `coupon_id` | 쿠폰을 쓴 주문이면 쿠폰 ID |
| `gross_amount` | 상품 금액 합계 (`order_items`의 단가 × 수량 합) |
| `discount_amount` | 할인 금액. **2025-04-01부터 쿠폰 할인이 빠졌다.** [caveats.md](caveats.md) |
| `shipping_fee` | 배송비 (0 또는 3,000원). 무료배송 쿠폰을 쓴 주문은 0이다 |
| `paid_amount` | 고객이 실제 결제한 금액 = 상품 금액 − 모든 할인(쿠폰 포함) + 배송비. 기간 내내 같은 기준이다 |
| `status` | `결제완료`, `반품접수`. 주문 상품 중 하나라도 반품이 접수되면 `반품접수`가 된다 |

### `order_items`
| 컬럼 | 뜻 |
| --- | --- |
| `order_id` | 주문 ID |
| `item_seq` | 주문 안에서 상품 줄 번호 (1부터) |
| `product_id` | 상품 ID |
| `quantity` | 수량 |
| `unit_price` | 그 주문에서 판 단가. 임박 할인이 적용된 상품은 할인된 단가 |

### `payments`
| 컬럼 | 뜻 |
| --- | --- |
| `payment_id` | 결제 ID. 주문 1건에 결제 1건 |
| `order_id` | 주문 ID |
| `paid_at` | 결제 시각 |
| `method` | 간편결제, 카드, 계좌이체 |
| `amount` | 결제 금액 (`orders.paid_amount`와 같다) |

### `refunds`
| 컬럼 | 뜻 |
| --- | --- |
| `refund_id` | 반품 ID |
| `order_id`, `order_item_seq` | 반품한 주문과 상품 줄 (`order_items.item_seq`) |
| `requested_at` | 반품 접수 시각. 이 시각이 되어야 테이블에 행이 생긴다 |
| `completed_at` | 처리 완료 시각. 비어 있으면 아직 처리 중 |
| `reason` | 불량·파손, 신선도·변질, 오배송, 단순 변심 |
| `resolution` | `환불` 또는 `재발송` |
| `amount` | 환불 금액. 재발송이면 0 |

### `subscriptions`
| 컬럼 | 뜻 |
| --- | --- |
| `subscription_id` | 정기배송 계약 ID |
| `customer_id` | 고객 ID |
| `product_id` | 정기배송 상품 |
| `cycle_weeks` | 배송 주기: 1, 2, 4주 |
| `started_at` | 시작 시각 |
| `canceled_at` | 해지 시각. 비어 있으면 기준일 현재 이용 중 |
| `cancel_reason` | 가격 부담, 재고가 쌓임, 다른 상품으로 변경, 서비스 이용 중단, 주기가 맞지 않음. 해지하지 않은 계약은 비어 있다 |

### `reviews`
| 컬럼 | 뜻 |
| --- | --- |
| `review_id` | 리뷰 ID |
| `order_id`, `product_id` | 리뷰를 남긴 주문과 상품 |
| `rating` | 별점 1~5 |
| `content` | 리뷰 본문. 고객이 쓴 그대로라 짧거나 띄어쓰기가 없는 글도 있다. [caveats.md](caveats.md) |
| `created_at` | 작성 시각 |

## 마케팅

### `coupons`
| 컬럼 | 뜻 |
| --- | --- |
| `coupon_id` | 쿠폰 ID |
| `name` | 쿠폰 이름 |
| `type` | `정액`(원), `정률`(%), `무료배송`(배송비 면제), `금액대별`(주문 금액 구간마다 다른 정액 할인) |
| `value` | 할인 값. 정률이면 %, 정액·무료배송이면 원. 금액대별은 비어 있고 `tiers`를 본다 |
| `min_order` | 최소 주문 금액. 카테고리 쿠폰은 그 카테고리 상품 금액 기준 |
| `max_discount` | 정률 쿠폰의 최대 할인 금액. 없으면 비어 있음 |
| `target_category` | 이 카테고리 상품 금액에만 할인. 비어 있으면 주문 전체 |
| `platform` | `app`이면 앱 주문에만 쓸 수 있다. 비어 있으면 앱·웹 모두 |
| `tiers` | 금액대별 쿠폰의 구간 (예: `30,000원 이상 4,000원, 50,000원 이상 8,000원, ...`) |
| `target_rule` | 발급 대상 규칙 |
| `valid_from`, `valid_to` | 이 쿠폰을 발급·사용하는 기간. 고객마다 쓸 수 있는 마지막 시각은 `coupon_issues.expires_at` |

### `coupon_issues`
| 컬럼 | 뜻 |
| --- | --- |
| `issue_id` | 발급 ID |
| `coupon_id`, `customer_id` | 쿠폰과 받은 고객 |
| `issued_at` | 발급 시각. 고객이 직접 받는 쿠폰(금액대별, 카테고리 기획전)은 받은 시각 |
| `expires_at` | 이 고객이 쿠폰을 쓸 수 있는 마지막 시각 |
| `used_order_id` | 쓴 주문 ID. 비어 있으면 쓰지 않음 |
| `discount_applied` | 쿠폰으로 깎인 금액. 무료배송 쿠폰은 3,000원. 쓰지 않았으면 비어 있음 |

### `campaigns`
| 컬럼 | 뜻 |
| --- | --- |
| `campaign_id` | 캠페인 ID |
| `channel` | 앱 푸시, 알림톡, 이메일 |
| `purpose` | 기획전, 카테고리 기획전, 신상품 안내, 정기배송 안내, 재방문 유도 |
| `sent_at` | 발송 시각 |
| `target_rule` | 대상 규칙 (예: 앱 푸시 수신 · 최근 30일 구매 고객 · 무작위 59%) |
| `has_holdout` | true면 대상 중 일부를 일부러 보내지 않고 대조 집단(홀드아웃)으로 남긴 캠페인 |

### `campaign_sends`
| 컬럼 | 뜻 |
| --- | --- |
| `campaign_id`, `customer_id` | 캠페인과 대상 고객 |
| `send_group` | `발송` 또는 `대조`(홀드아웃: 대상이었지만 보내지 않음) |
| `sent_at` | 발송 시각. 대조 집단은 비어 있다 |

### `campaign_events`
| 컬럼 | 뜻 |
| --- | --- |
| `campaign_id`, `customer_id` | 캠페인과 고객 |
| `event_type` | `open`(열람), `click`(클릭), `opt_out`(앱 알림 해제) |
| `event_at` | 반응 시각 |

채널마다 남는 반응이 다릅니다. 알림톡은 열람을 알 수 없어 `click`만 남고, `opt_out`은 앱 푸시에만 있습니다.

### `ad_spend_daily`
| 컬럼 | 뜻 |
| --- | --- |
| `date` | 날짜 |
| `channel` | 검색광고, SNS 광고, 제휴, 브랜드 검색 |
| `spend` | 광고비 |
| `impressions`, `clicks` | 노출 수, 클릭 수 |
| `attributed_orders` | 광고 플랫폼이 보고한 주문 수. 주문 직전 마지막으로 클릭한 광고에 주문을 붙이는 방식(마지막 클릭 기준) |

검색광고, SNS 광고, 제휴는 주간 예산을 정해 집행합니다. 브랜드 검색은 클릭할 때마다 비용이 나가서, 광고비가 검색 수요에 따라 움직입니다.

## 행동

### `app_events`
| 컬럼 | 뜻 |
| --- | --- |
| `event_id` | 이벤트 ID. **같은 ID가 두 번 들어간 행이 있다** ([caveats.md](caveats.md)) |
| `device_id` | 기기 ID. 앱을 설치한 기기 단위로 붙는다 |
| `customer_id` | 로그인한 상태면 고객 ID. 가입 전이나 가입하지 않은 방문은 비어 있다 |
| `session_id` | 방문(세션) ID |
| `event_type` | `visit`(방문), `view`(상품 조회), `cart`(장바구니), `search`(검색) |
| `product_id` | 상품 조회·장바구니면 상품 ID |
| `event_at` | 발생 시각. **UTC** |

## 집계

분석팀이 만든 테이블입니다. 매일 데이터 적재가 끝날 때 다시 만듭니다. 정의가 위키 [metrics.md](metrics.md)의 표준과 다르니 주의합니다.

### `mart_daily_sales`
| 컬럼 | 뜻 |
| --- | --- |
| `date` | 주문 날짜 |
| `category` | 카테고리 |
| `orders` | 그 카테고리 상품이 들어 있는 주문 수 |
| `units` | 판매 수량 |
| `sales` | 매출 = `gross_amount − discount_amount`를 상품 줄 금액 비율로 카테고리에 나눈 값. 테스트 계정 포함, 반품 차감 안 함, 배송비 제외 |

### `mart_cohort_monthly`
| 컬럼 | 뜻 |
| --- | --- |
| `cohort_month` | 가입 월 (YYYY-MM) |
| `order_month` | 주문 월 (YYYY-MM) |
| `month_index` | 가입 월부터 몇 달 뒤인지 (0 = 가입한 달) |
| `cohort_size` | 그 달 가입 고객 수 (테스트 계정 제외) |
| `buyers` | 그 주문 월에 한 번이라도 주문한 고객 수 |
| `retention` | `buyers / cohort_size` |

## 운영

### `etl_runs`
데이터를 적재한 실행 기록입니다. `run_at`(실행 시각), `from_date`·`to_date`(채운 기간), `new_orders`, `new_customers`.
