# Third-party notices

RegionCode is a derivative of [huamidev/GestaltX](https://github.com/huamidev/GestaltX) at
`4b3b25fd1dae16154858b834c6dc7bca666016e2` (Copyright (C) 2026 huamidev).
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
and effective SecTask lookup. RegionCode limits group selection to its own dedicated group
and recognized signing suffixes, to avoid using a host/store shared cache directory.

The old preset catalog, NeoSpring, MobileGestalt cache-layout scanning, generic field editor,
and original application artwork are not bundled. The simple globe icon is generated for
this derivative. No warranty is provided.
