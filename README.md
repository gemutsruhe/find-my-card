# Card Finder

소유 카드를 미리 등록하고, 누군가 습득 신고를 하면 카드 소유자에게 알림을 보내는 서비스의 모노레포입니다.

## 구조

```text
apps/mobile                  Flutter 모바일 앱
packages/card_finder_domain  앱에서 쓰는 Dart 도메인 모델
packages/api_contract        서버와 앱이 공유하는 OpenAPI 계약
services/api                 TypeScript API 서버
infra                        로컬 인프라 구성
docs                         아키텍처와 의사결정 기록
```

## 시작하기

```bash
npm install
npm run api:dev
```

Flutter 앱은 아래처럼 의존성을 받은 뒤 실행합니다.

```bash
npm run mobile:pub-get
npm run mobile:run
```

앱 서버 주소와 네이버 지도 Client ID는 Git에 커밋되지 않는 `apps/mobile/env/mobile.local.json`의 `API_BASE_URL`, `NAVER_MAP_CLIENT_ID`에 입력합니다.
이 값은 컴파일 시점에 주입되므로 파일을 수정한 뒤에는 hot reload가 아니라 앱을 완전히 다시 실행해야 합니다.

지도에서 선택한 좌표를 주소로 바꾸려면 API 서버 환경 변수에 `NAVER_MAP_CLIENT_ID`, `NAVER_MAP_CLIENT_SECRET`도 설정해야 합니다. Client Secret은 모바일 앱 env에 넣지 않습니다.
사용 중인 네이버 클라우드 애플리케이션에서 Reverse Geocoding API가 선택되어 있어야 하며, 필요하면 `NAVER_REVERSE_GEOCODE_URL`로 엔드포인트를 지정할 수 있습니다.

## MVP 흐름

1. 앱의 `내 카드` 탭에서 카드번호 16자리와 카드사를 등록하고, 필요하면 카드 별칭, 이름, 영문 이름을 추가합니다.
2. 서버는 카드번호 원문을 저장하지 않고 fingerprint와 마지막 4자리만 보관합니다.
3. `습득 신고` 탭에서 습득한 카드번호, 카드사, 보관 위치를 입력하고, 필요하면 이름과 영문 이름을 추가합니다.
4. 서버는 등록 카드와 습득 신고가 매칭되면 `/v1/notifications`에 소유자 알림을 남깁니다.

## 개인정보 원칙

- 카드 전체 번호는 요청 처리 중 fingerprint 생성에만 사용하고 저장하지 않습니다.
- 실제 배포 전에는 `CARD_FINGERPRINT_SECRET` 관리, 인증, 신고 남용 방지, 삭제 요청, 로그 마스킹을 반드시 추가해야 합니다.
