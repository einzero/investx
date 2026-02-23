# InvestX (Rails)

주식 투자 전략을 웹에서 백테스트하는 MVP입니다.

## 구현된 기능

- 대시보드 (`/`)
  - 전략 목록 표시
  - 각 전략의 최근 수익률/실행일 표시
- 전략 상세 (`/strategies/:slug`)
  - 전략별 파라미터 입력
  - 백테스트 실행
  - 마지막 사용 파라미터 자동 저장/재사용
- 백테스트 이력 저장
  - `BacktestRun` 테이블에 실행 결과 저장

## 전략

- `buy-and-hold`
- `sma-crossover`

## 네이버 투자 API 연동

현재 `app/services/naver/market_data_client.rb`에 연동 지점을 분리했습니다.

- ENV:
  - `NAVER_INVEST_API_BASE_URL`
  - `NAVER_INVEST_CLIENT_ID`
  - `NAVER_INVEST_CLIENT_SECRET`
- `ALLOW_MOCK_NAVER_DATA` (기본값: development/test `true`, production `false`)
- development/test에서는 API 인증정보가 없거나 실패 시 폴백(mock) 시세로 동작합니다.
- production에서는 API 실패/인증 누락 시 예외를 발생시켜 문제를 숨기지 않습니다.

`/v1/invest/prices` endpoint와 응답 매핑(`prices`, `date`, `close`)은 실제 네이버 API 스펙에 맞춰 조정하면 됩니다.

## 로컬 실행

현재 프로젝트 기준 버전:
- Ruby `4.0.1`
- Rails `8.1.2` 계열

```bash
bundle install
bin/rails db:migrate db:seed
bin/rails server
```

브라우저에서 [http://localhost:3000](http://localhost:3000) 접속.

## 주요 파일

- 라우팅: `config/routes.rb`
- 대시보드: `app/controllers/dashboard_controller.rb`
- 전략: `app/controllers/strategies_controller.rb`
- 백테스트 엔진: `app/services/backtests/engine.rb`
- 네이버 데이터 클라이언트: `app/services/naver/market_data_client.rb`
- 모델: `app/models/strategy.rb`, `app/models/backtest_run.rb`
