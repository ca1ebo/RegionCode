from pathlib import Path
import hashlib
import json
import plistlib
import re

root = Path(__file__).resolve().parents[1]
manifest = json.loads((root / 'UPSTREAM.json').read_text())
def digest(text): return hashlib.sha256(text.encode()).hexdigest()
for entry in manifest['unchanged']:
    assert hashlib.sha256((root / entry['path']).read_bytes()).hexdigest() == entry['sha256'], entry['path']
capabilities = (root / 'GestaltX/Capabilities.swift').read_text(encoding='utf-8')
korea = '        .init(id: "KR", title: "South Korea", code: "KH", info: "KH/A"),\n'
assert capabilities.count(korea) == 1
assert digest(capabilities.replace(korea, '')) == manifest['capabilities_upstream_sha256'], 'Only the Korean preset may differ in Capabilities'
branding = (root / 'GestaltX/Localization.swift').read_text(encoding='utf-8')
assert 'static let projects = URL(string: "https://github.com/ca1ebo/RegionCode")!' in branding
about = (root / 'GestaltX/AboutView.swift').read_text(encoding='utf-8')
assert 'Section(L("Special Thanks"))' not in about
assert 'Link(destination: GestaltBrand.projects)' in about
manager = (root / 'GestaltX/GestaltManager.swift').read_text(encoding='utf-8')
manager = manager.replace('RegionCode.installationID', 'GestaltX.installationID').replace('.documentDirectory', '.applicationSupportDirectory').replace('"Backups"', '"GestaltX/Backups"')
assert digest(manager) == manifest['manager_upstream_sha256'], 'Only backup location and installation ID may differ in GestaltManager'
view = (root / 'GestaltX/ContentView.swift').read_text(encoding='utf-8')
regions = view.split('            Group {\n', 1)[1].split('            }.disabled(!model.hasDocument || model.isBusy)', 1)[0]
assert digest(''.join(regions.split())) == manifest['region_sections_sha256']
review = 'struct ChangeReviewView: View {' + view.split('struct ChangeReviewView: View {', 1)[1].split('struct BackupsView: View {', 1)[0]
assert digest(review) == manifest['review_sha256']
assert re.findall(r'selection: \$model\.(\w+)', view) == ['regionCodeID', 'regionID']
for removed in ['CategoryView', 'FieldsView', 'FieldEditorView', 'AdditionalOptionsRow', 'WAPIPresetRow', 'NeoSpringView', 'SessionLogView', '.onOpenURL', 'checkSharedImport', 'openBackup(record)']:
    assert removed not in view, removed
assert 'await model.connect(showErrorAlert: false)' in view
assert 'if acceptedWelcome { await autoRead() }' in view
assert not (root / 'RegionCode/RegionModel.swift').exists()
project = (root / 'GestaltX.xcodeproj/project.pbxproj').read_text()
assert project.count('isa = PBXNativeTarget;') == 1
assert 'GestaltXShare' not in project
assert project.count('CURRENT_PROJECT_VERSION = 7;') == 2
assert project.count('MARKETING_VERSION = 1.0.1;') == 2
assert project.count('PRODUCT_BUNDLE_IDENTIFIER = dev.ca1ebo.regioncode.rfbb49c72327b;') == 2
definitions = set(re.findall(r'^\t\t([A-F0-9]{24})(?: /\*.*?\*/)? =', project, re.M))
references = set(re.findall(r'\b[A-F0-9]{24}\b', project))
assert references == definitions, references - definitions
info = plistlib.loads((root / 'Configuration/App-Info.plist').read_bytes())
assert 'CFBundleURLTypes' not in info and 'CFBundleDocumentTypes' not in info
print(f"PASS: {len(manifest['unchanged'])} unchanged upstream files, original manager logic, regional pickers, review, startup and single-target project")
