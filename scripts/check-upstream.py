"""Check the pinned original implementation before testing or packaging."""
import hashlib
import json
from pathlib import Path

root = Path(__file__).resolve().parent.parent
manifest = json.loads((root / "UPSTREAM.json").read_text(encoding="utf-8"))
for entry in manifest["files"]:
    content = (root / entry["path"]).read_bytes().replace(b"\r\n", b"\n")
    blob = b"blob " + str(len(content)).encode() + b"\0" + content
    assert hashlib.sha1(blob).hexdigest() == entry["git_blob_sha1"], entry["path"]

model = (root / "RegionCode/RegionModel.swift").read_text(encoding="utf-8")
access = model[model.index("acquire: {"):model.index("\n    }\n\n    init(files:")]
assert hashlib.sha256(access.encode()).hexdigest() == manifest["manager_access_sha256"], "Original access callback changed"
preset = (root / "RegionCode/RegionPreset.swift").read_text(encoding="utf-8")
preset = preset[preset.index("struct RegionPreset:"):].strip()
assert hashlib.sha256(preset.encode()).hexdigest() == manifest["region_preset_sha256"], "Original region table changed"

for path in (root / "RegionCode").glob("*"):
    if path.suffix in (".swift", ".h", ".m", ".plist"):
        source = path.read_text(encoding="utf-8")
        for removed in ("AppGroupAccess", "RegionStore", "RegionCodeAppGroup", "LC_HOME_PATH", "LP_HOME_PATH", "liveContainerAppGroup"):
            assert removed not in source, f"Removed adapter returned: {path.name}: {removed}"
print(f"PASS: {len(manifest['files'])} exact upstream Git blobs, original access callback and region table; custom access adapters absent")
