# Card Finder Mobile

Flutter 모바일 앱입니다. 현재는 소유 카드 등록, 습득 신고, 보관 위치 선택, 받은 알림 목록 화면을 포함합니다.

```bash
flutter pub get
flutter run --dart-define-from-file=env/mobile.local.json
```

실제 서버 주소는 Git에 커밋되지 않는 `env/mobile.local.json`의 `API_BASE_URL`에 입력합니다.

`env/mobile.local.json`을 수정한 뒤에는 hot reload가 아니라 앱을 완전히 다시 실행해야 값이 반영됩니다.

Flutter CLI가 정상 동작하는 환경에서 플랫폼 파일이 필요하다면 이 디렉터리에서 아래 명령을 실행해 보강할 수 있습니다.

```bash
flutter create --platforms android,ios .
```
