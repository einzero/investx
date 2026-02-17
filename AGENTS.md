# AGENTS.md

## 목적
이 문서는 `investx` 프로젝트에서 작업하는 에이전트(사람/AI)를 위한 기본 작업 가이드다.

## 프로젝트 개요
- 프로젝트명: `InvestX`
- 플랫폼: `Ruby on Rails`
- 목표: 주식 투자 전략 백테스트 웹페이지 구축
- 외부 데이터: 네이버 투자 API (현재는 연동 지점 + mock 폴백 구현)

## 현재 구현 범위
- 대시보드 페이지(`/`)
  - 전략 목록
  - 전략별 최근 수익률/실행일
- 전략 상세 페이지(`/strategies/:slug`)
  - 전략 파라미터 입력
  - 백테스트 실행
  - 마지막 사용 파라미터 저장/재사용
- 백테스트 결과 저장
  - `backtest_runs` 테이블에 실행 이력 저장

## 주요 도메인/파일
- 라우팅: `config/routes.rb`
- 대시보드 컨트롤러: `app/controllers/dashboard_controller.rb`
- 전략 컨트롤러: `app/controllers/strategies_controller.rb`
- 백테스트 엔진: `app/services/backtests/engine.rb`
- 네이버 데이터 클라이언트: `app/services/naver/market_data_client.rb`
- 모델: `app/models/strategy.rb`, `app/models/backtest_run.rb`
- 마이그레이션: `db/migrate/*create_strategies*`, `db/migrate/*create_backtest_runs*`

## 개발 환경 제약
- Ruby: `2.6.10`
- Rails: `5.2.8.1`
- gem 설치 경로는 로컬 워크스페이스 사용
  - `.gem`, `vendor/bundle`
- macOS 기본 Ruby/OpenSSL 호환 이슈 대응으로 개발 환경에서만 쿠키 암호화를 legacy 설정 사용
  - `config/environments/development.rb` 참고

## 실행 명령
```bash
GEM_HOME=$PWD/.gem GEM_PATH=$PWD/.gem BUNDLE_PATH=$PWD/vendor/bundle bundle install
GEM_HOME=$PWD/.gem GEM_PATH=$PWD/.gem BUNDLE_PATH=$PWD/vendor/bundle bundle exec bin/rails db:migrate db:seed
GEM_HOME=$PWD/.gem GEM_PATH=$PWD/.gem BUNDLE_PATH=$PWD/vendor/bundle bundle exec bin/rails server
```

## 네이버 API 작업 규칙
- 실제 API 연결 변경 시 수정 시작점:
  - `app/services/naver/market_data_client.rb`
- 다음 항목을 실제 스펙으로 맞춘다:
  - endpoint
  - 인증 헤더
  - 응답 JSON 매핑(`prices`, `date`, `close`)
- API 키가 없을 때 화면 흐름이 깨지지 않도록 mock 폴백은 유지한다.
  - 단, production 기본값은 mock 폴백 비활성(`ALLOW_MOCK_NAVER_DATA=false`)

## 기능 확장 시 기본 원칙
- 전략 추가 시
  - `db/seeds.rb`에 전략 메타데이터 추가
  - `Backtests::Engine`에 전략 계산 로직 추가
  - 전략 상세 폼(`app/views/strategies/show.html.erb`)에 필요한 파라미터 반영
- 파라미터는 `Strategy#last_params`에 저장되어 재사용됨을 깨지 않게 유지한다.
- 사용자 입력 검증 로직은 `StrategiesController#normalize_params!`를 기준으로 확장한다.

## 변경 후 최소 확인 체크리스트
- `bundle exec bin/rails routes` 정상 출력
- `bundle exec bin/rails db:migrate db:seed` 성공
- 대시보드 접속 확인
- 전략 상세 접속 및 백테스트 실행 확인

## 브랜치 전략
- 기본 브랜치에서 직접 작업하지 않는다.
- 기능/수정 단위로 브랜치를 만든다.
  - 예: `feature/dashboard-metrics`, `fix/backtest-validation`
- 하나의 브랜치에는 하나의 목적(기능 또는 버그 수정)만 담는다.

## 커밋 규칙
- 커밋 메시지는 변경 의도가 바로 보이게 작성한다.
- 권장 형식:
  - `feat: ...` 기능 추가
  - `fix: ...` 버그 수정
  - `refactor: ...` 구조 개선(동작 동일)
  - `docs: ...` 문서 변경
- 큰 변경은 의미 단위로 커밋을 분리한다.

## PR 체크리스트
- PR 설명에 아래를 포함한다:
  - 변경 목적
  - 주요 변경 파일
  - 사용자 영향(화면/API/DB)
  - 테스트 방법 및 결과
- DB 스키마 변경이 있으면:
  - 마이그레이션 포함 여부 확인
  - 롤백 가능 여부 확인
- UI 변경이 있으면:
  - 주요 화면 스크린샷 또는 동작 설명 추가

## 테스트 정책
- 변경 후 최소 실행:
  - `bundle exec bin/rails routes`
  - `bundle exec bin/rails db:migrate db:seed`
- 로직 변경 시:
  - 가능하면 `service/model/controller` 단위 테스트 추가
  - 백테스트 계산식 변경 시 기존 전략 결과 회귀 여부 확인
- 버그 수정 시:
  - 동일 케이스 재현 테스트(또는 실행 시나리오)를 남긴다.

## 배포 정책(기본)
- 배포 전 확인:
  - 마이그레이션 적용 순서 검토
  - 필수 ENV 존재 확인 (`NAVER_INVEST_CLIENT_ID`, `NAVER_INVEST_CLIENT_SECRET`)
  - mock 폴백 동작 여부 확인(키 없을 때도 앱이 깨지지 않아야 함)
- 배포 직후 확인:
  - 대시보드 진입
  - 전략 상세 진입
  - 백테스트 1회 실행 및 결과 저장 확인

## 문서 동기화
- 구조/실행 방법/제약이 바뀌면 다음 문서를 함께 업데이트한다:
  - `README.md`
  - `AGENTS.md`
