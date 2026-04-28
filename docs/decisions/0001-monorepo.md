# 0001. Monorepo Layout

## 결정

Flutter 앱, API 서버, 공유 계약을 하나의 저장소에서 관리합니다.

## 이유

- 앱과 서버 API 계약을 함께 변경할 수 있습니다.
- 초기 제품 단계에서 배포 단위보다 개발 속도와 일관성이 더 중요합니다.
- 서버는 `npm workspaces`, 앱은 Flutter/Dart 패키지 경로 의존성으로 분리합니다.

## 영향

- 루트 명령으로 서버 개발과 앱 의존성 설치를 실행할 수 있습니다.
- Flutter 플랫폼 파일은 `apps/mobile` 아래에 추가됩니다.
- API 계약은 `packages/api_contract/openapi.yaml`을 기준으로 관리합니다.
