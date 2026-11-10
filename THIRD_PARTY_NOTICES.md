# Third-party notices

RegionCode is a region-only UI derivative of [huamidev/GestaltX](https://github.com/huamidev/GestaltX), commit `601be665cf31a94d80480de2bdb2f2ac98829e26` (1.0.3), Copyright (C) 2026 huamidev, GPL-3.0-only. LICENSE and the in-app LICENSE.txt contain the full license.

Build 5 retains nine original core files unchanged, including GXEntitlementsReader.h/.m and worse_query.h/.m. The device-access callback and region preset table are extracted unchanged from the original manager/catalog. The complete original catalog is used only in tests, outside the app target. UPSTREAM.json records the source revision and content hashes.

Derivative changes: region-only Korean UI and model wiring; app name/icon and Bundle ID; app-local backup location and installation-ID key; signing/build packaging and tests. Original access selection, direct write, backup, readback and rollback implementations are retained. The derivative App Group restriction, LiveContainer-specific host lookup and shared-cache preservation adapter from earlier builds have been removed.

## worse_query

Copyright (C) 2026 Taj C (forcequit / forcequitOS), GPL-3.0-or-later. [Source](https://github.com/forcequitOS/worse_query). Copied unchanged from the pinned GestaltX commit, including upstream diagnostics.

## Runtime entitlement reader

GXEntitlementsReader.h/.m are unchanged GestaltX sources. Their notices attribute the entitlement-reading approach to LCSign's LCEntitlementsReader. GestaltX added bounded signature parsing and effective SecTask lookup. No LiveContainer application source is bundled.

The simple globe icon was generated for this derivative. This is not the official GestaltX app and is not affiliated with Apple. No warranty is provided.

Build 5 restores upstream UI behavior: automatic initial read, Keep Current default and full preset selection, and reset-to-keep after reading/applying. Region-only UI wiring remains derivative code.
