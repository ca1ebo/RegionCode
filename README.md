# RegionCode 1.0.1

지역 코드만 변경하는 한국어 iPhone 앱입니다. 개인 Bundle ID는 `dev.ca1ebo.regioncode.rfbb49c72327b`로 1.0.0과 같습니다. 기존 앱을 삭제하지 않고 SideStore에서 업데이트하세요.

## 1.0.1 변경

- 실제 시스템 파일 쓰기·백업·검증·실패 복구는 GestaltX 원본 `GestaltDocument.swift`의 `GestaltFileStore`를 수정 없이 사용합니다.
- GestaltX 1.0.3 기반 커밋: `601be665cf31a94d80480de2bdb2f2ac98829e26`.
- 원본 그대로인 파일: `GestaltDocument.swift`, `DeviceCacheOptions.swift`, `MobileGestaltCacheLayout.swift`, `GXMobileGestaltImage.h/.m`, `worse_query.h/.m`.
- 원본 저장 코드가 참조하는 캐시 검증 보조 코드도 포함합니다. 해당 기능을 조작하는 화면·프리셋은 노출하지 않습니다. 원본 프리셋 목록은 원본 테스트 실행용으로만 tests 폴더에 있습니다.
- 별도 UI 연결 코드가 지역 코드 하나만 편집한 뒤 원본 `commit`을 호출합니다. 화면, 지역 외 변경 차단, 전용 App Group 선택 제한은 파생 앱의 코드입니다.
- 1.0.0의 `OriginalBackup.plist`가 있으면 최초 코드를 원본 형식의 `OriginalValues.plist`로 이전합니다. 기기 파일은 이전 중 수정하지 않습니다. 이 이전 코드는 1.0.0 호환을 위해 작성한 코드입니다.

## 사용

SideStore 직접 설치를 기준으로 합니다. App Group 권한 요청을 유지하세요. `기기 설정 다시 읽기` → `최초 백업 내보내기` → 원하는 지역 선택·적용 → 성공 메시지 확인 → 기기 직접 재부팅 순서입니다. 미국 LL, 중국 CH, 홍콩 ZA, 대만 TA, 일본 J, 영국 B를 선택할 수 있습니다. 판매 지역과 다른 기기 설정은 변경하지 않습니다.

복원은 이 앱에서 기록한 원래 지역 코드로만 되돌립니다. 공장 출하 값을 추정하지 않습니다. 앱 삭제나 Bundle ID 변경 전에 백업을 내보내세요. 전체 백업에는 기기 식별 정보가 있을 수 있습니다.

기기 접근 대상은 iOS 27.x입니다. OS 일치만으로 접근 성공이나 서비스 활성화를 보장하지 않습니다. LiveContainer의 호스트 공유 App Group은 사용하지 않으므로 내부 실행을 보장하지 않습니다. 복구 실패 메시지가 표시되면 반복 적용·재부팅 전에 백업을 보존하고 복구가 필요합니다. 전원 차단이나 프로세스 강제 종료 중 쓰기까지 보장하지는 않습니다.

## 빌드·검증

Mac과 Xcode 26 이상에서 `bash scripts/build-ipa.sh`를 실행하면 `build/RegionCode-1.0.1.ipa`를 만듭니다. SideStore가 재서명할 수 있도록 App Group 요청을 담은 ad-hoc 서명을 포함합니다. 실제 설치 때는 사용자 계정으로 재서명이 필요합니다.

`bash scripts/test.sh`는 원본 DocumentTests를 그대로 실행한 뒤 지역 전용 연결과 1.0.0 백업 이전을 검사합니다. `.github/workflows/build.yml`은 같은 테스트와 빌드를 실행합니다. 실행 결과와 실기기 미검증 범위는 VALIDATION.md를 확인하세요.

## 라이선스

[GestaltX](https://github.com/huamidev/GestaltX), Copyright (C) 2026 huamidev, GPL-3.0-only를 기반으로 합니다. [worse_query](https://github.com/forcequitOS/worse_query)는 Taj C / forcequitOS의 GPL-3.0-or-later 코드입니다. 원본 출처 주석과 LICENSE를 유지합니다. 대응 소스도 함께 제공합니다.
