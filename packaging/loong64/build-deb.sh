#!/usr/bin/env bash
# Reproducible loong64/Deepin deb packaging for acdcGGE/dux-shell.
# Source: port/loong64-deepin at 1c06a7f8 (merge of upstream master ee50dfb).
set -euo pipefail

VERSION='2.2~beta+loong64.4'
TAG='loong64-deepin-v2.2-beta.4'
SRC='/tmp/dux-port'
TEMPLATE='/tmp/dux-deb-template/dms_2.2-beta+loong64.3_loong64.deb'
WORK='/tmp/dux-loong64-deb-v4'
OUT='/home/yuri/WorkBuddy/2026-12-15-19-27-36/dux-shell-loong64-port/out'

rm -rf "$WORK"
mkdir -p "$WORK" "$OUT"
dpkg-deb -R "$TEMPLATE" "$WORK/root"
root="$WORK/root"

# Freshly built Go binaries (Go 1.27.3, linux/loong64).
install -m 0755 "$SRC/core/bin/dms" "$root/usr/bin/dms"
install -m 0755 "$SRC/core/bin/duxinstall" "$root/usr/bin/duxinstall"

# Refresh the QML tree from the merged source, dereferencing the DCommon symlink
# into dux-qml-common so the package is self-contained.
rm -rf "$root/usr/share/quickshell/dms"
mkdir -p "$root/usr/share/quickshell/dms"
tar -C "$SRC/quickshell" \
  --exclude=.qmlls.ini \
  --exclude-from="$SRC/scripts/shell-test-excludes.txt" \
  -chf - . | tar -C "$root/usr/share/quickshell/dms" -xf -
rm -rf "$root/usr/share/quickshell/dms/.git"* \
       "$root/usr/share/quickshell/dms/.github" \
       "$root/usr/share/quickshell/dms/tests" \
       "$root/usr/share/quickshell/dms/.claude" \
       "$root/usr/share/quickshell/dms/.vscode"
rm -f "$root/usr/share/quickshell/dms/AGENTS.md" \
      "$root/usr/share/quickshell/dms/qmlformat-all.sh" \
      "$root/usr/share/quickshell/dms/scripts/i18nsync.py" \
      "$root/usr/share/quickshell/dms/scripts/build-vscode-vsix.sh" \
      "$root/usr/share/quickshell/dms/scripts/qmllint-entrypoints.sh" \
      "$root/usr/share/quickshell/dms/scripts/spam-notifications.sh" \
      "$root/usr/share/quickshell/dms/scripts/verify-notifications.sh" \
      "$root/usr/share/quickshell/dms/translations/"*.py \
      "$root/usr/share/quickshell/dms/translations/WORKFLOW.md"

# Updated upstream assets.
install -Dm 0644 "$SRC/assets/dev.duxlabs.shell.desktop" \
  "$root/usr/share/applications/dev.duxlabs.shell.desktop"
install -Dm 0644 "$SRC/assets/dev.duxlabs.shell.notepad.desktop" \
  "$root/usr/share/applications/dev.duxlabs.shell.notepad.desktop"
install -Dm 0644 "$SRC/assets/dms-open.desktop" \
  "$root/usr/share/applications/dms-open.desktop"
install -Dm 0644 "$SRC/assets/dev.duxlabs.shell.svg" \
  "$root/usr/share/icons/hicolor/scalable/apps/dev.duxlabs.shell.svg"
install -Dm 0644 "$SRC/assets/polkit/dev.duxlabs.shell.rules" \
  "$root/usr/share/polkit-1/rules.d/dev.duxlabs.shell.rules"

# Keep the patched loong64 unit/hook/setup scripts from v3, only refresh docs.
python3 - "$root" "$VERSION" <<'PY'
import pathlib, sys
root = pathlib.Path(sys.argv[1])
version = sys.argv[2]
readme = root / 'usr/share/doc/dms/README.loong64'
text = readme.read_text()
text = text.replace('deb v2 recipe, loong64.3', f'deb v4 recipe, loong64.4')
text += (
    '\nBuild provenance\n'
    '  source: acdcGGE/dux-shell port/loong64-deepin @ 1c06a7f8\n'
    '  upstream: duxlabs-dev/dux-shell master @ ee50dfb\n'
    f'  package version: {version}\n'
)
readme.write_text(text)
PY

installed_kb=$(du -sk --exclude=DEBIAN "$root" | cut -f1)
python3 - "$root/DEBIAN/control" "$VERSION" "$installed_kb" <<'PY'
import pathlib, sys
path = pathlib.Path(sys.argv[1])
version, kb = sys.argv[2], sys.argv[3]
lines = path.read_text().splitlines()
out = []
for line in lines:
    if line.startswith('Version:'):
        out.append(f'Version: {version}')
    elif line.startswith('Installed-Size:'):
        out.append(f'Installed-Size: {kb}')
    else:
        out.append(line)
path.write_text('\n'.join(out) + '\n')
PY

chmod 0755 "$root/DEBIAN"
chmod 0644 "$root/DEBIAN/control"
chmod 0755 "$root/DEBIAN/postinst"

# GitHub silently rewrites "~" to "." in release asset names; use the final
# asset spelling locally so SHA256SUMS and the uploaded file agree.
deb="$OUT/dms_2.2-beta+loong64.4_loong64.deb"
rm -f "$deb"
dpkg-deb -b --root-owner-group "$root" "$deb"

echo "tag=$TAG"
echo "deb=$deb"
echo "size=$(stat -c %s "$deb")"
sha256sum "$deb" > "$deb.sha256"
cat "$deb.sha256"

echo '--- metadata ---'
dpkg-deb -I "$deb" | grep -E '^( Package| Version| Architecture| Installed-Size| Maintainer):'
echo '--- binaries ---'
file "$root/usr/bin/dms" "$root/usr/bin/duxinstall" "$root/usr/bin/quickshell"
echo '--- entry count ---'
dpkg-deb -c "$deb" | wc -l
