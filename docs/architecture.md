# Architecture

## 목표

Card Finder는 분실 카드 신고와 알림 구독을 빠르게 연결하는 서비스입니다. 첫 버전은 다음 흐름을 기준으로 합니다.

1. 사용자가 앱에서 소유 카드를 등록합니다.
2. 서버는 카드번호 원문 대신 HMAC fingerprint와 마지막 4자리만 저장합니다.
3. 습득자는 앱에서 카드번호, 카드 표기 이름, 보관 위치를 입력해 습득 신고를 접수합니다.
4. 서버는 fingerprint와 영문 이름을 기준으로 등록 카드와 신고를 매칭합니다.
5. 매칭되면 인앱 알림을 생성하고, 추후 FCM/APNs 푸시 발송 워커로 연결합니다.

## 컴포넌트

- `apps/mobile`: Flutter UI, 카드 등록, 습득 신고, 보관 위치 선택, 알림 수신 화면, API 클라이언트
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
- 지도 SDK 기반 보관 위치 선택
