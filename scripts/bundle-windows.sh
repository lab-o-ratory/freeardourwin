#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 4 ]; then
  echo "Usage: $0 <ardour-source-dir> <waf-stage-dir> <bundle-dir> <major-version>" >&2
  exit 1
fi

SRC_DIR="$1"
STAGE_DIR="$2"
DESTDIR="$3"
MAJOR_VERSION="$4"

LOWERCASE_DIRNAME="ardour${MAJOR_VERSION}"
ALIBDIR="${DESTDIR}/lib/${LOWERCASE_DIRNAME}"

rm -rf "$DESTDIR"
mkdir -p \
  "$DESTDIR/bin" \
  "$DESTDIR/share" \
  "$DESTDIR/lib/gtk-2.0/engines" \
  "$ALIBDIR/surfaces" \
  "$ALIBDIR/backends" \
  "$ALIBDIR/panners" \
  "$ALIBDIR/vamp" \
  "$ALIBDIR/suil" \
  "$ALIBDIR/LV2"

shopt -s nullglob

copy_if_exists() {
  local dest="$1"
  shift
  local files=("$@")
  if [ "${#files[@]}" -gt 0 ]; then
    cp -a "${files[@]}" "$dest"
  fi
}

# Core Ardour shared libraries (match both unversioned *.dll and versioned *-*.dll)
copy_if_exists "$DESTDIR/bin/" \
  "$SRC_DIR"/build/libs/gtkmm2ext/gtkmm2ext*.dll \
  "$SRC_DIR"/build/libs/midi++2/midipp*.dll \
  "$SRC_DIR"/build/libs/evoral/evoral*.dll \
  "$SRC_DIR"/build/libs/ardour/ardour*.dll \
  "$SRC_DIR"/build/libs/temporal/temporal*.dll \
  "$SRC_DIR"/build/libs/aaf/aaf*.dll \
  "$SRC_DIR"/build/libs/canvas/canvas*.dll \
  "$SRC_DIR"/build/libs/widgets/widgets*.dll \
  "$SRC_DIR"/build/libs/waveview/waveview*.dll \
  "$SRC_DIR"/build/libs/pbd/pbd*.dll \
  "$SRC_DIR"/build/libs/tk/ztk/ztk*.dll \
  "$SRC_DIR"/build/libs/tk/ydk/ydk*.dll \
  "$SRC_DIR"/build/libs/tk/ytk/ytk*.dll \
  "$SRC_DIR"/build/libs/tk/ytkmm/ytkmm*.dll \
  "$SRC_DIR"/build/libs/tk/ydkmm/ydkmm*.dll \
  "$SRC_DIR"/build/libs/tk/ztkmm/ztkmm*.dll \
  "$SRC_DIR"/build/libs/tk/ydk-pixbuf/ydk-pixbuf*.dll \
  "$SRC_DIR"/build/libs/tk/suil/suil.dll \
  "$SRC_DIR"/build/libs/tk/suil/suil-*.dll \
  "$SRC_DIR"/build/libs/ctrl-interface/midi_surface/ardour*.dll \
  "$SRC_DIR"/build/libs/ctrl-interface/control_protocol/ardour*.dll \
  "$SRC_DIR"/build/libs/ptformat/ptformat*.dll \
  "$SRC_DIR"/build/libs/audiographer/audiographer*.dll

# Helper executables and main Ardour binary
copy_if_exists "$DESTDIR/bin/" \
  "$SRC_DIR"/build/libs/fst/ardour-vst-scanner.exe \
  "$SRC_DIR"/build/libs/fst/ardour-vst3-scanner.exe \
  "$SRC_DIR"/build/session_utils/*-*.exe \
  "$SRC_DIR"/build/luasession/ardour*-lua.exe

ARDOUR_EXE="$(ls -t "$SRC_DIR"/build/gtk2_ardour/ardour-*.exe 2>/dev/null | head -n1 || true)"
if [ -z "$ARDOUR_EXE" ]; then
  echo "ERROR: Could not find built ardour-*.exe in $SRC_DIR/build/gtk2_ardour/" >&2
  exit 1
fi
cp -a "$ARDOUR_EXE" "$DESTDIR/bin/Ardour.exe"

# Theme engine
if [ -f "$SRC_DIR/build/libs/clearlooks-newer/clearlooks.dll" ]; then
  cp -a "$SRC_DIR/build/libs/clearlooks-newer/clearlooks.dll" "$DESTDIR/lib/gtk-2.0/engines/libclearlooks.la"
fi

# Surfaces, backends, panners
while IFS= read -r -d '' dll; do
  cp -a "$dll" "$ALIBDIR/surfaces/"
done < <(find "$SRC_DIR/build/libs/surfaces" -iname '*.dll' -print0 2>/dev/null || true)

while IFS= read -r -d '' dll; do
  cp -a "$dll" "$ALIBDIR/backends/"
done < <(find "$SRC_DIR/build/libs/backends" -iname '*.dll' -print0 2>/dev/null || true)

while IFS= read -r -d '' dll; do
  cp -a "$dll" "$ALIBDIR/panners/"
done < <(find "$SRC_DIR/build/libs/panners" -iname '*.dll' -print0 2>/dev/null || true)

# Built-in LV2 plugins and system LV2 core metadata (.ttl)
if [ -d "$SRC_DIR/build/libs/LV2" ]; then
  cp -a "$SRC_DIR/build/libs/LV2/." "$ALIBDIR/LV2/"
fi
for lv2_dir in /ucrt64/lib/lv2/*.lv2; do
  bn="$(basename "$lv2_dir")"
  mkdir -p "$ALIBDIR/LV2/$bn"
  copy_if_exists "$ALIBDIR/LV2/$bn/" "$lv2_dir"/*.ttl
done

# Built-in Vamp plugins
vamp_main=("$SRC_DIR"/build/libs/vamp-plugins/*ardourvampplugins*.dll)
if [ "${#vamp_main[@]}" -gt 0 ]; then
  cp -a "${vamp_main[0]}" "$ALIBDIR/vamp/libardourvampplugins.dll"
fi
vamp_pyin=("$SRC_DIR"/build/libs/vamp-pyin/*ardourvamppyin*.dll)
if [ "${#vamp_pyin[@]}" -gt 0 ]; then
  cp -a "${vamp_pyin[0]}" "$ALIBDIR/vamp/libardourvamppyin.dll"
fi

# SUIL Windows-in-GTK2 wrapper
if [ -f "$SRC_DIR/build/libs/tk/suil/suil_win_in_gtk2.dll" ]; then
  cp -a "$SRC_DIR/build/libs/tk/suil/suil_win_in_gtk2.dll" "$ALIBDIR/suil/"
fi

# Data, config, translations, license, icons, and Windows square cursors
if [ -d "$STAGE_DIR/share/$LOWERCASE_DIRNAME" ]; then
  cp -a "$STAGE_DIR/share/$LOWERCASE_DIRNAME" "$DESTDIR/share/"
fi
if [ -d "$STAGE_DIR/share/locale" ]; then
  cp -a "$STAGE_DIR/share/locale" "$DESTDIR/share/"
fi
if [ -d "$STAGE_DIR/etc/$LOWERCASE_DIRNAME" ]; then
  cp -a "$STAGE_DIR/etc/$LOWERCASE_DIRNAME/." "$DESTDIR/share/$LOWERCASE_DIRNAME/"
fi

cp -a "$SRC_DIR/COPYING" "$DESTDIR/share/"
cp -a "$SRC_DIR/gtk2_ardour/icons/Ardour.ico" "$DESTDIR/share/"
if [ -f "$SRC_DIR/gtk2_ardour/icons/ArdourBug.ico" ]; then
  cp -a "$SRC_DIR/gtk2_ardour/icons/ArdourBug.ico" "$DESTDIR/share/"
fi
if [ -d "$SRC_DIR/gtk2_ardour/icons/cursor_square" ] && [ -d "$DESTDIR/share/$LOWERCASE_DIRNAME/icons" ]; then
  cp -a "$SRC_DIR/gtk2_ardour/icons/cursor_square/." "$DESTDIR/share/$LOWERCASE_DIRNAME/icons/"
fi

# Remove import libraries that do not belong in the runtime bundle
find "$DESTDIR" -name '*.dll.a' -delete

# Resolve and copy transitive UCRT64 runtime DLL dependencies via ldd
echo "Resolving UCRT64 runtime DLL dependencies..."
while true; do
  copied=0
  while IFS= read -r dll_path; do
    [ -f "$dll_path" ] || continue
    bn="$(basename "$dll_path")"
    # Prefer system-wide JACK and Windows debug helpers
    case "${bn,,}" in
      libjack*.dll|dbghelp*.dll|dbgcore*.dll) continue ;;
    esac
    if [ ! -f "$DESTDIR/bin/$bn" ]; then
      cp -a "$dll_path" "$DESTDIR/bin/$bn"
      copied=1
    fi
  done < <(
    find "$DESTDIR" \( -iname '*.exe' -o -iname '*.dll' -o -iname 'libclearlooks.la' \) -print0 \
      | xargs -0 -r ldd 2>/dev/null \
      | awk '/=> \/ucrt64\/bin\// { print $3 }' \
      | sort -u
  )
  [ "$copied" -eq 0 ] && break
done

# Ensure libwinpthread-1.dll is always bundled
if [ -f /ucrt64/bin/libwinpthread-1.dll ] && [ ! -f "$DESTDIR/bin/libwinpthread-1.dll" ]; then
  cp -a /ucrt64/bin/libwinpthread-1.dll "$DESTDIR/bin/"
fi

# Verify Ardour.exe has no unresolved DLL dependencies (other than optional system JACK)
echo "Verifying Ardour.exe DLL dependencies..."
LDD_BIN="$(command -v ldd)"
missing_dlls="$(
  PATH="$DESTDIR/bin:/c/Windows/System32:/c/Windows" "$LDD_BIN" "$DESTDIR/bin/Ardour.exe" 2>&1 \
    | grep -i 'not found' \
    | grep -iv 'libjack' \
    || true
)"
if [ -n "$missing_dlls" ]; then
  echo "ERROR: Unresolved DLL dependencies for Ardour.exe:" >&2
  echo "$missing_dlls" >&2
  exit 1
fi

echo "Bundled Ardour size: $(du -sh "$DESTDIR" | cut -f1)"
