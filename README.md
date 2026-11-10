# RegionCode 1.0.1 — LiveContainer build 3

지역 코드만 변경하는 한국어 iPhone 앱입니다. Bundle ID는 `dev.ca1ebo.regioncode.rfbb49c72327b`입니다.

## LiveContainer용 변경

1.0.1 build 2에서 앱 전용 App Group만 허용하던 조건 때문에 LiveContainer에서 기기 읽기가 중단됐습니다. build 3은 LiveContainer의 `LCSharedUtils.appGroupID`로 실제 호스트 그룹을 찾고, 그 그룹이 실행 프로세스의 서명에도 있는지 확인합니다. 게스트 앱의 가상 그룹을 사용하지 않습니다. 일반 실행에서는 기존 전용 그룹 조건을 유지합니다.

원본 `worse_query`가 사용하는 그룹의 `Library/Caches`를 접근 전에 같은 Library 안의 `.RegionCode-Caches-backup`으로 옮기고, 접근 직후 복원합니다. 작업 잠금으로 RegionCode끼리의 동시 접근을 막습니다. 남은 백업은 다음 접근 때 먼저 복원하며, 알 수 없는 링크는 삭제하지 않습니다. 접근 중 생긴 새 캐시도 별도 폴더에 보관하고 중단합니다. 이 호환 처리는 파생 앱에서 작성한 코드입니다. 다른 LiveContainer 앱은 이 잠금을 따르지 않으므로 모두 닫고 사용하세요. 원본 접근이 실행되는 짧은 동안 호스트 캐시 경로가 바뀌며, 프로세스 강제 종료나 기기 전원 차단까지 안전을 보장하지 않습니다.

실제 지역 코드 저장·백업·쓰기 검증·실패 복구는 GestaltX 1.0.3 커밋 `601be665cf31a94d80480de2bdb2f2ac98829e26`의 원본 코드를 수정 없이 사용합니다. 동일한 7개 파일은 `GestaltDocument.swift`, `DeviceCacheOptions.swift`, `MobileGestaltCacheLayout.swift`, `GXMobileGestaltImage.h/.m`, `worse_query.h/.m`입니다. 원본 저장 코드가 참조하는 보조 코드도 포함하지만 화면에서는 지역 코드만 조작합니다. 원본 프리셋 목록은 tests 폴더의 테스트용 파일입니다.

## 설치와 사용

LiveContainer의 + 버튼으로 `RegionCode-1.0.1-LiveContainer.ipa`를 가져옵니다. 기존 RegionCode가 있으면 같은 앱 항목을 업데이트하고 기존 데이터 컨테이너를 유지하세요. LiveContainer 자체에는 유효한 App Group 권한이 필요하며, 이 게스트 IPA만으로 호스트의 권한을 추가할 수는 없습니다. 앱을 여는 것과 시스템 파일 접근 성공은 별개입니다. 실제 iOS 27.0 기기에서 성공한 결과는 아직 없습니다.

다른 내부 앱을 닫은 뒤 RegionCode에서 `기기 설정 다시 읽기` → 원하는 지역 선택·적용 → 성공 메시지 확인 → 기기 직접 재부팅 순서로 사용합니다. 미국 LL, 중국 CH, 홍콩 ZA, 대만 TA, 일본 J, 영국 B를 선택할 수 있습니다. 판매 지역과 다른 기기 설정은 변경하지 않습니다.

최초 읽기와 변경 전에 자동 백업하며, 복원은 이 앱에서 기록한 원래 지역 코드로만 되돌립니다. 공장 출하 값을 추정하지 않습니다. 1.0.0의 `OriginalBackup.plist`가 있으면 최초 코드를 원본 저널 형식으로 이전합니다. 앱 삭제나 데이터 컨테이너 변경 전에 백업을 내보내세요. 전체 백업에는 기기 식별 정보가 있을 수 있습니다.

기기 접근 대상은 iOS 27.x입니다. OS 일치만으로 접근 성공이나 서비스 활성화를 보장하지 않습니다. 오류 시 반복 적용하지 말고 오류 내용을 확인하세요. 은행 앱 감지 여부는 미검증입니다.

## 빌드·검증

Mac과 Xcode 26 이상에서 `bash scripts/build-ipa.sh`를 실행하면 `build/RegionCode-1.0.1-LiveContainer.ipa`를 만듭니다. 버전은 1.0.1, 빌드 번호는 3입니다. IPA의 ad-hoc 서명은 단독 iOS 설치용 개발자 서명이 아닙니다.

원본 DocumentTests, 지역 전용 연결·백업 이전 테스트, 호스트 캐시 보관·복원 테스트, LiveContainer 그룹 발견 테스트를 실행합니다. 결과와 미검증 범위는 VALIDATION.md를 확인하세요.

## 라이선스

[GestaltX](https://github.com/huamidev/GestaltX), Copyright (C) 2026 huamidev, GPL-3.0-only를 기반으로 합니다. [worse_query](https://github.com/forcequitOS/worse_query)는 Taj C / forcequitOS의 GPL-3.0-or-later 코드입니다. 원본 출처 주석과 LICENSE를 유지하고 대응 소스를 함께 제공합니다. LiveContainer 호환 방식은 [공식 코드](https://github.com/LiveContainer/LiveContainer/blob/main/LiveContainer/Tweaks/NSFileManager%2BGuestHooks.m)와 [호스트 그룹 인터페이스](https://github.com/LiveContainer/LiveContainer/blob/main/LiveContainer/LCSharedUtils.h)를 확인했습니다. LiveContainer 소스를 이 앱에 포함하지 않습니다.
