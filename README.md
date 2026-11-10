# RegionCode 1.0.1 — build 5

목표: LiveContainer에서 정상 작동하는 GestaltX 원본의 기기 접근·저장 방식을 유지하고, 지역 코드 변경·복원 화면만 남깁니다.

## 이번 수정

- 원본처럼 실행 시 자동으로 한 번 기기 설정을 읽습니다. 화면이 다시 나타나도 중복으로 읽거나 선택 중인 내용을 덮어쓰지 않습니다.
- 원본의 전체 지역 목록과 기본값인 `현재 설정 유지`를 복원했습니다. 직접 다시 읽거나 적용한 뒤에도 선택은 유지 항목으로 돌아갑니다. KH처럼 선택 목록에 없는 현재 코드도 그대로 유지합니다.
- 국가 표시도 원본처럼 국가 이름으로 선택합니다. 유지 항목을 고르면 변경 후 값은 현재 값으로 표시되고 적용 버튼은 비활성화됩니다.
- 원본의 초기 자동 읽기처럼 첫 실패에 팝업을 띄우지 않습니다. 수동 `기기 설정 다시 읽기`로 재시도하면 오류를 표시합니다.

App Group 선택·기기 접근·파일 저장·백업·검증·실패 복구 코드는 빌드 4에서 복원한 원본 그대로입니다. 별도 그룹 제한·LiveContainer 전용 분기·캐시 관리 코드는 포함하지 않습니다. 한국어 지역 전용 화면과 원본 함수 호출 연결은 파생 앱 코드입니다.

기반은 GestaltX 1.0.3 커밋 `601be665cf31a94d80480de2bdb2f2ac98829e26`입니다. 다음 9개 파일은 원본 Git blob과 일치합니다: `GestaltDocument.swift`, `DeviceCacheOptions.swift`, `MobileGestaltCacheLayout.swift`, `GXMobileGestaltImage.h/.m`, `worse_query.h/.m`, `GXEntitlementsReader.h/.m`. 원본 저장 코드의 의존성 파일은 함께 유지하며, 원본 기능 목록은 테스트용으로만 사용합니다.

## 설치와 사용

LiveContainer에서 `RegionCode-1.0.1-build5.ipa`를 가져와 기존 RegionCode를 업데이트합니다. Bundle ID는 `dev.ca1ebo.regioncode.rfbb49c72327b`로 유지하며, 기존 데이터 컨테이너를 유지하세요. 버전은 1.0.1, 빌드 번호는 5입니다.

앱 실행 후 자동 읽기 완료 → 지역 선택 → 적용·확인 → 기기 직접 재부팅 순서입니다. 기본 선택은 `현재 설정 유지`입니다. 미국 LL, 홍콩 ZA, 일본 J, 중국 CH, 대만 TA, 영국 B를 선택할 수 있습니다. 판매 지역과 다른 설정은 변경하지 않습니다. 복원은 원본 저장 코드가 기록한 최초 지역 코드로 돌아갑니다. 필드가 원래 없었으면 그 상태로 복원합니다.

원본처럼 최초 읽기·쓰기 전에 자동 백업하고 실패 시 변경 직전 파일을 복구합니다. 기존 1.0.1의 백업 위치와 설치 식별 기록을 유지합니다. 앱·데이터 컨테이너를 삭제하면 내부 백업도 사라질 수 있습니다. 내보낸 전체 백업에는 기기 식별 정보가 포함될 수 있습니다.

원본의 기기 접근 범위는 iOS 27.x입니다. 사용자는 이전 빌드에서 기기 읽기 성공을 보고했습니다. 이번 빌드 5의 자동 시작·지역 선택 동작은 아직 실기기에서 확인하지 않았습니다. 접근 성공, 무음 효과, 금융 앱 호환성을 보장하지 않습니다.

## 빌드와 검증

Mac과 Xcode 26 이상에서 `bash scripts/build-ipa.sh`를 실행합니다. 결과는 `build/RegionCode-1.0.1-build5.ipa`입니다. LiveContainer 가져오기용 ad-hoc 서명을 포함하며, 이 서명만으로 iOS에 단독 설치할 수는 없습니다.

`python3 scripts/check-upstream.py`가 원본 9개 파일의 Git blob, 접근 콜백, 지역 목록의 일치와 별도 접근 래퍼 제거를 검사합니다. `bash scripts/test.sh`는 이 검사와 수정하지 않은 원본 테스트, 실제 지역 화면 모델의 읽기·변경·복원·백업 내보내기 테스트를 실행합니다. 실행 결과는 VALIDATION.md에 기록합니다.

## 라이선스

[GestaltX](https://github.com/huamidev/GestaltX), Copyright (C) 2026 huamidev, GPL-3.0-only 기반입니다. [worse_query](https://github.com/forcequitOS/worse_query)는 Taj C / forcequitOS의 GPL-3.0-or-later 코드입니다. 출처·라이선스와 대응 소스를 함께 제공합니다.
