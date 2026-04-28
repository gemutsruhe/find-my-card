# Card Finder

분실 카드를 신고하고, 조건에 맞는 신고가 올라오면 알림을 받을 수 있는 서비스의 모노레포입니다.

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
cd apps/mobile
flutter run --dart-define API_BASE_URL=http://10.0.2.2:4000
```

Android 에뮬레이터에서는 호스트 머신의 `localhost`를 `10.0.2.2`로 접근합니다. iOS 시뮬레이터나 데스크톱에서 실행한다면 `http://localhost:4000`을 넘기면 됩니다.

## 개인정보 원칙

- 카드 전체 번호는 저장하지 않습니다.
- 신고와 알림 조건에는 발급사, 마지막 4자리, 위치 설명, 연락 채널만 사용합니다.
- 실제 배포 전에는 인증, 신고 남용 방지, 삭제 요청, 로그 마스킹을 반드시 추가해야 합니다.
