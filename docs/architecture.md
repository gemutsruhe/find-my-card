# Architecture

## 목표

Card Finder는 분실 카드 신고와 알림 구독을 빠르게 연결하는 서비스입니다. 첫 버전은 다음 흐름을 기준으로 합니다.

1. 사용자가 앱에서 분실 카드 정보를 신고합니다.
2. 서버는 신고를 저장하고, 알림 조건과 매칭할 수 있는 이벤트를 만듭니다.
3. 사용자는 지역, 발급사, 마지막 4자리 같은 조건으로 알림을 구독합니다.
4. 매칭되는 신고가 등록되면 추후 푸시 알림 서비스로 연결합니다.

## 컴포넌트

- `apps/mobile`: Flutter UI, 신고 폼, 알림 구독 화면, API 클라이언트
- `packages/card_finder_domain`: Flutter 앱이 사용하는 Dart 모델과 JSON 변환
- `packages/api_contract`: OpenAPI 스펙
- `services/api`: REST API, 검증, 저장소 인터페이스
- `infra`: 로컬 PostgreSQL과 Redis

## 다음 단계

- 인증과 기기 토큰 등록
- PostgreSQL 영속 저장소
- Redis 기반 알림 큐
- FCM/APNs 푸시 발송 워커
- 신고 검수와 신고 취소/해결 처리
