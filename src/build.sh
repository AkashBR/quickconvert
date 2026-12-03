#!/bin/bash
# Generates one .workflow Quick Action per line in formats.conf, plus the
# `quickconvert` command-line tool. Output goes to ./build/.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
CORE="$ROOT/src/core.zsh"
CONF="$ROOT/formats.conf"

rm -rf "$BUILD"
mkdir -p "$BUILD"

uuid() {
  if command -v uuidgen >/dev/null 2>&1; then
    uuidgen
  else
    tr 'a-f' 'A-F' < /proc/sys/kernel/random/uuid
  fi
}

# The embedded script must be XML-safe. We never use '<' or '&' in core.zsh,
# so the text can be dropped into the plist verbatim. Verify that holds.
if LC_ALL=C grep -q '[<&]' "$CORE"; then
  echo "error: src/core.zsh contains '<' or '&', which would break the plist XML" >&2
  exit 1
fi

CORE_BODY="$(cat "$CORE")"
COUNT=0

while IFS='|' read -r key fmt ext label skips; do
  case "$key" in ''|\#*) continue ;; esac

  WF="$BUILD/Convert to $label.workflow"
  mkdir -p "$WF/Contents"

  SCRIPT="FMT=\"$fmt\"
EXT=\"$ext\"
LABEL=\"$label\"
SKIP_EXTS=\"$skips\"

$CORE_BODY

msg=\"\$ok converted to $label\"
if [ \$skip -gt 0 ]; then
  msg=\"\$msg, \$skip skipped\"
fi
if [ \$fail -gt 0 ]; then
  msg=\"\$msg, \$fail failed\"
fi
/usr/bin/osascript -e \"display notification \\\"\$msg\\\" with title \\\"QuickConvert\\\"\""

  cat > "$WF/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>NSServices</key>
	<array>
		<dict>
			<key>NSMenuItem</key>
			<dict>
				<key>default</key>
				<string>Convert to $label</string>
			</dict>
			<key>NSMessage</key>
			<string>runWorkflowAsService</string>
			<key>NSRequiredContext</key>
			<dict>
				<key>NSApplicationIdentifier</key>
				<string>com.apple.finder</string>
			</dict>
			<key>NSSendFileTypes</key>
			<array>
				<string>public.image</string>
			</array>
		</dict>
	</array>
</dict>
</plist>
PLIST

  cat > "$WF/Contents/document.wflow" <<WFLOW
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>AMApplicationBuild</key>
	<string>528</string>
	<key>AMApplicationVersion</key>
	<string>2.10</string>
	<key>AMDocumentVersion</key>
	<string>2</string>
	<key>actions</key>
	<array>
		<dict>
			<key>action</key>
			<dict>
				<key>AMAccepts</key>
				<dict>
					<key>Container</key>
					<string>List</string>
					<key>Optional</key>
					<true/>
					<key>Types</key>
					<array>
						<string>com.apple.cocoa.string</string>
					</array>
				</dict>
				<key>AMActionVersion</key>
				<string>2.0.3</string>
				<key>AMApplication</key>
				<array>
					<string>Automator</string>
				</array>
				<key>AMParameterProperties</key>
				<dict>
					<key>COMMAND_STRING</key>
					<dict/>
					<key>CheckedForUserDefaultShell</key>
					<dict/>
					<key>inputMethod</key>
					<dict/>
					<key>shell</key>
					<dict/>
					<key>source</key>
					<dict/>
				</dict>
				<key>AMProvides</key>
				<dict>
					<key>Container</key>
					<string>List</string>
					<key>Types</key>
					<array>
						<string>com.apple.cocoa.string</string>
					</array>
				</dict>
				<key>ActionBundlePath</key>
				<string>/System/Library/Automator/Run Shell Script.action</string>
				<key>ActionName</key>
				<string>Run Shell Script</string>
				<key>ActionParameters</key>
				<dict>
					<key>COMMAND_STRING</key>
					<string>$SCRIPT</string>
					<key>CheckedForUserDefaultShell</key>
					<true/>
					<key>inputMethod</key>
					<integer>1</integer>
					<key>shell</key>
					<string>/bin/zsh</string>
					<key>source</key>
					<string></string>
				</dict>
				<key>BundleIdentifier</key>
				<string>com.apple.RunShellScript</string>
				<key>CFBundleVersion</key>
				<string>2.0.3</string>
				<key>CanShowSelectedItemsWhenRun</key>
				<false/>
				<key>CanShowWhenRun</key>
				<true/>
				<key>Category</key>
				<array>
					<string>AMCategoryUtilities</string>
				</array>
				<key>Class Name</key>
				<string>RunShellScriptAction</string>
				<key>InputUUID</key>
				<string>$(uuid)</string>
				<key>Keywords</key>
				<array>
					<string>Shell</string>
					<string>Script</string>
					<string>Command</string>
					<string>Run</string>
					<string>Unix</string>
				</array>
				<key>OutputUUID</key>
				<string>$(uuid)</string>
				<key>UUID</key>
				<string>$(uuid)</string>
				<key>UnlocalizedApplications</key>
				<array>
					<string>Automator</string>
				</array>
				<key>arguments</key>
				<dict>
					<key>0</key>
					<dict>
						<key>default value</key>
						<integer>0</integer>
						<key>name</key>
						<string>inputMethod</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>0</string>
					</dict>
					<key>1</key>
					<dict>
						<key>default value</key>
						<false/>
						<key>name</key>
						<string>CheckedForUserDefaultShell</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>1</string>
					</dict>
					<key>2</key>
					<dict>
						<key>default value</key>
						<string></string>
						<key>name</key>
						<string>source</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>2</string>
					</dict>
					<key>3</key>
					<dict>
						<key>default value</key>
						<string></string>
						<key>name</key>
						<string>COMMAND_STRING</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>3</string>
					</dict>
					<key>4</key>
					<dict>
						<key>default value</key>
						<string>/bin/sh</string>
						<key>name</key>
						<string>shell</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>4</string>
					</dict>
				</dict>
				<key>isViewVisible</key>
				<integer>1</integer>
				<key>location</key>
				<string>309.000000:253.000000</string>
				<key>nibPath</key>
				<string>/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib</string>
			</dict>
			<key>isViewVisible</key>
			<integer>1</integer>
		</dict>
	</array>
	<key>connectors</key>
	<dict/>
	<key>workflowMetaData</key>
	<dict>
		<key>serviceApplicationBundleID</key>
		<string>com.apple.finder</string>
		<key>serviceApplicationPath</key>
		<string>/System/Library/CoreServices/Finder.app</string>
		<key>serviceInputTypeIdentifier</key>
		<string>com.apple.Automator.fileSystemObject.image</string>
		<key>serviceOutputTypeIdentifier</key>
		<string>com.apple.Automator.nothing</string>
		<key>serviceProcessesInput</key>
		<integer>0</integer>
		<key>workflowTypeIdentifier</key>
		<string>com.apple.Automator.servicesMenu</string>
	</dict>
</dict>
</plist>
WFLOW

  COUNT=$((COUNT+1))
  echo "  built  Convert to $label.workflow"
done < "$CONF"

# ---- command-line tool ---------------------------------------------------
# The single-quoted strings below are emitted as literal shell source for the
# generated CLI. They are meant NOT to expand here.
# shellcheck disable=SC2016
{
  echo '#!/bin/zsh'
  echo '# quickconvert - convert images from the command line.'
  echo '# Usage: quickconvert FORMAT file [file ...]'
  echo '# Generated by src/build.sh - do not edit directly.'
  echo 'if [ $# -lt 2 ]; then'
  echo '  echo "usage: quickconvert FORMAT file [file ...]"'
  printf '  echo "formats: '
  awk -F'|' '!/^#/ && NF {printf "%s ", $1}' "$CONF"
  echo '"'
  echo '  exit 1'
  echo 'fi'
  echo 'target="$1"'
  echo 'shift'
  echo 'case "$target" in'
  while IFS='|' read -r key fmt ext label skips; do
    case "$key" in ''|\#*) continue ;; esac
    echo "  $key) FMT=\"$fmt\"; EXT=\"$ext\"; LABEL=\"$label\"; SKIP_EXTS=\"$skips\" ;;"
  done < "$CONF"
  echo '  *) echo "unknown format: $target"; exit 1 ;;'
  echo 'esac'
  cat "$CORE"
  echo 'echo "$ok converted to $LABEL, $skip skipped, $fail failed"'
  echo 'if [ $fail -gt 0 ]; then'
  echo '  exit 1'
  echo 'fi'
} > "$BUILD/quickconvert"
chmod +x "$BUILD/quickconvert"

echo "built $COUNT Quick Actions + quickconvert CLI into build/"
