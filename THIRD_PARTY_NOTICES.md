# Third-party notices

RegionCode is a derivative of [huamidev/GestaltX](https://github.com/huamidev/GestaltX) at
`601be665cf31a94d80480de2bdb2f2ac98829e26` (Copyright (C) 2026 huamidev).
GestaltX application code is GPL-3.0-only; full text is in LICENSE and in the app.

Changes dated 2026-11-10: region-code-only UI and document model; restricted write flow;
dedicated App Group selection; distinct app identity; Korean interface; tests and packaging.
The application is not the official GestaltX release and is not affiliated with Apple.

## worse_query

Copyright (C) 2026 Taj C (forcequit / forcequitOS).
Source: https://github.com/forcequitOS/worse_query
License: GPL-3.0-or-later, as preserved in worse_query.h and worse_query.m.
Copied from the above GestaltX revision, including its diagnostic modifications.

## App Group entitlement reader

GXEntitlementsReader.h/.m: Copyright (C) 2026 huamidev, GPL-3.0-only.
The retained source notices attribute the runtime entitlement-reading approach to LCSign's
LCEntitlementsReader (Sources/LCEntitlementsReader). GestaltX added bounded signature parsing
and effective SecTask lookup. RegionCode retains dedicated-group selection for standalone execution. LiveContainer build 3
selects its signed host group using the host runtime interface and preserves the host cache
around upstream access. No LiveContainer source is bundled.

In 1.0.1, the original GestaltDocument, DeviceCacheOptions, MobileGestaltCacheLayout and GXMobileGestaltImage files are bundled unchanged as dependencies of the original storage engine. The upstream capability catalog is a test-only fixture. NeoSpring, the generic field-editor UI and original application artwork are not bundled. The simple globe icon is generated for
this derivative. No warranty is provided.

1.0.1 (2026-11-10): restored unchanged upstream storage and required helpers; region-only UI adapter and legacy 1.0.0 metadata import remain derivative code.

1.0.1 build 3 (2026-11-10): LiveContainer host-group discovery and cache-preserving access adapter; original seven storage/access core files remain unchanged.
