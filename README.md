# RegionCode 1.0.0

GestaltX에서 지역 코드 기능만 분리한 개인용 iPhone 앱입니다. 한국어 화면을 사용합니다.

- 현재 코드 읽기, 지역 선택·적용, 최초 기록 코드로 복원
- 미국 `LL`, 중국 본토 `CH`, 홍콩 `ZA`, 대만 `TA`, 일본 `J`, 영국 `B`
- `CacheExtra.h63QSdBCiT/z0WU6rdQv6Q` 한 필드만 변경합니다.
- 판매 지역 접미사, Apple Intelligence 지원 플래그, 다이내믹 아일랜드, CacheData 등은 유지합니다.
- 최초 읽기 시 백업, 매번 쓰기 전 백업, 전체 plist의 값·자료형 검증, 쓰기 실패 시 이전 바이트 복구를 포함합니다.
- 리스프링, 범용 필드 편집, 전체 백업 덮어쓰기, 다른 프리셋은 없습니다.

## 기기와 설치

원본이 명시한 기기 접근 지원 범위에 맞춰 **iOS 27.x**에서만 시스템 파일에 접근합니다. 사용자 환경은 iPhone 17 Pro / iOS 27.0입니다. OS 버전 일치만으로 특정 빌드에서의 접근 성공이나 Apple 서비스 활성화를 보장하지 않습니다.

**SideStore 직접 설치용**입니다. 별도 Bundle ID는 `dev.ca1ebo.regioncode.rfbb49c72327b`이고, 요청하는 전용 App Group은 `group.dev.ca1ebo.regioncode.rfbb49c72327b`입니다. 원본 GestaltX와 별개로 설치됩니다. 은행 앱 등의 현재·미래 감지 회피를 보장하는 기능은 없습니다.

SideStore가 서명하면서 Team ID 등의 접미사를 붙인 그룹도 인식합니다. 서명 후 앱 전용 그룹이 실제로 허용되고 컨테이너에 접근되는지 검사하며, 없으면 쓰지 않습니다. 프로비저닝과 설치된 서명 양쪽에 App Group이 있어야 합니다. IPA를 아래 스크립트로 만들면 SideStore가 권한 요청을 읽을 수 있도록 ad-hoc 서명을 넣습니다. 이 서명 자체로 바로 설치할 수는 없고 SideStore에서 사용자 계정으로 다시 서명해야 합니다.

LiveContainer는 게스트 IPA의 권한을 호스트에 그대로 부여하지 않습니다. 또한 원본 `worse_query`는 선택한 App Group의 `Library/Caches`를 교체합니다. 호스트나 SideStore의 공유 그룹을 재사용하면 다른 데이터에 영향을 줄 수 있으므로, 이 앱은 **전용 그룹만 선택**합니다. 일반적인 LiveContainer 내부 실행에서는 전용 그룹이 없어 접근이 차단될 수 있습니다. LiveContainer 지원은 완료/검증된 것으로 표시하지 않습니다.

### 사용 순서

1. IPA를 SideStore에 직접 설치합니다. App Group 요청을 제거하지 않습니다.
2. 앱에서 **기기 설정 다시 읽기**를 누릅니다. 최초 성공 시 현재 파일을 백업합니다.
3. **최초 백업 내보내기**로 파일 앱에 복사해 둡니다. 전체 백업은 기기 식별 정보를 포함할 수 있으니 공개하지 마세요.
4. 원하는 지역과 변경 전·후 코드를 확인하고 적용합니다.
5. 저장과 검증 성공 메시지를 확인한 후 iPhone을 직접 재부팅합니다.
6. 되돌릴 때는 **최초 기록 코드로 복원**을 사용하고 다시 재부팅합니다.

처음 읽은 값이 이미 다른 도구로 수정되어 있었다면 그 값이 최초 기록입니다. 공장 출하 코드로 추정하지 않습니다. 최초 필드가 없었다면 복원 시 필드를 제거합니다. 파일 앱의 이 앱 `Backups` 폴더에 적용 전 백업들도 저장됩니다. `OriginalBackup.plist`는 메타데이터를 포함한 앱 전용 기록이고, 내보낸 `Initial-MobileGestalt.plist`와 `Before-*.plist`는 원래 MobileGestalt 파일입니다. 앱 내 복원은 **코드 한 필드만 복원**하며 과거 전체 파일을 덮어쓰지 않습니다. 앱 삭제·Bundle ID 변경으로 별도 설치하면 이 기록에 접근하지 못하므로 먼저 내보내세요.

쓰기 검증 실패 시 이전 파일 복구를 시도합니다. 복구까지 실패했다는 메시지가 나타나면 반복 적용하거나 재부팅하기 전에 백업을 보관하고 기기 파일 복구가 필요합니다. 이 앱은 전원 차단·프로세스 강제 종료 중 쓰기까지 원자적으로 보장하지 않습니다.

## 빌드

Windows에서는 iOS 앱을 빌드할 수 없습니다. **Mac + Xcode 26 이상 및 iOS 26 이상 SDK**가 필요합니다. iOS 26 SDK로 빌드해도 접근 코드는 실행 중 iOS 27.x만 허용합니다. 외부 Swift 패키지는 없습니다.

```bash
bash scripts/build-ipa.sh
```

산출물: `build/RegionCode-1.0.0.ipa`. 스크립트는 임시 파일 기반 코어 테스트 → iPhone용 Release 빌드 → App Group 요청을 담은 ad-hoc 서명 → 서명 검사 → IPA 포장을 수행합니다. Apple ID·인증서·비밀번호는 빌드에 필요하지 않습니다. 설치할 때 SideStore가 서명합니다.

`.github/workflows/build.yml`도 같은 스크립트를 실행합니다. 비공개 저장소 `ca1ebo/RegionCode`에서 Actions의 **Build RegionCode IPA → Run workflow**로 실행하고 결과 artifact를 내려받을 수 있습니다. 러너에 Xcode 26 이상이 설치되어 있어야 합니다. 실제 빌드 결과는 `VALIDATION.md`를 확인하세요.

Bundle ID를 직접 바꾸려면 `RegionCode.xcodeproj/project.pbxproj`의 Debug/Release `PRODUCT_BUNDLE_IDENTIFIER` 두 곳을 같은 값으로 변경합니다. App Group과 Info.plist는 해당 값을 참조합니다. 기존 설치의 백업은 새 ID로 자동 이전하지 않습니다.

## 검증 상태

`tests/RegionTests.swift`는 임시 파일만 사용하며 지역 외 값 보존, 여섯 지역, 자료형, 백업, 재실행 후 복원, 오래된 스냅샷 거부, 실패 후 복구, 타 기기 기록 거부, 원래 없던 필드 복원을 검사합니다.

```bash
bash scripts/test.sh
```

작성 환경은 Windows이며, GitHub Actions의 macOS/Xcode 26.3 환경에서 Swift 코어 테스트와 iPhone arm64 Release 빌드를 통과했습니다. IPA 생성·ad-hoc 서명 검증·실제 바이너리의 App Group 요청도 확인했습니다. [성공한 빌드](https://github.com/ca1ebo/RegionCode/actions/runs/42655906973)에서 artifact를 받을 수 있습니다. 실기기 쓰기·SideStore 설치 후 App Group·LiveContainer·실제 서비스 활성화는 아직 검증되지 않았습니다. `VALIDATION.md`에 자세한 검사 결과를 기록합니다.

## 출처와 라이선스

[GestaltX](https://github.com/huamidev/GestaltX), 기반 커밋 `4b3b25fd1dae16154858b834c6dc7bca666016e2`, Copyright (C) 2026 huamidev, GPL-3.0-only. 타입 보존 비교, 기기 식별 키, 백업/쓰기/검증/복구 흐름을 지역 코드 전용으로 축소·수정했습니다 (2026-11-10).

[worse_query](https://github.com/forcequitOS/worse_query), Taj C / forcequitOS, GPL-3.0-or-later. GestaltX에 포함된 접근 구현을 사용합니다. App Group 서명 파서는 GestaltX의 `GXEntitlementsReader`이며 LCSign의 구현을 참고한 출처 주석을 유지했습니다. 자세한 내용은 `THIRD_PARTY_NOTICES.md`와 `LICENSE`를 확인하세요. 배포 시 GPL 조건에 따라 대응 소스를 함께 제공해야 합니다.
