#!/usr/bin/env bash
# Verify that libnode.so targets the expected ABI, is 16 KB aligned on arm64,
# exports node::Start and N-API symbols, and reports the expected Node version.
# Usage: tools/verify-libnode.sh <libnode.so> <abi> <expected-version> [libc++_shared.so]
set -euo pipefail

if [ "$#" -lt 3 ] || [ "$#" -gt 4 ]; then
  echo "Usage: $0 <libnode.so> <abi> <expected-version> [libc++_shared.so]" >&2
  exit 2
fi

LIB="$1"
ABI="$2"
EXPECTED="$3"
LIBCXX="${4:-}"
READELF="${READELF:-readelf}"

die() { echo "ERROR: $*" >&2; exit 1; }

check_abi_and_align() {
  local file="$1" label="$2"
  local min_align=16384
  if [ "$ABI" = "armeabi-v7a" ]; then min_align=4096; fi
  [ -f "$file" ] || die "missing file: $file"

  local machine
  machine="$("$READELF" -h "$file" | awk -F: '/Machine:/ {sub(/^[ \t]+/, "", $2); print $2}')"
  case "$ABI" in
    arm64-v8a)
      [[ "$machine" == AArch64* ]] || die "$label: machine '$machine', expected AArch64"
      ;;
    armeabi-v7a)
      [[ "$machine" == ARM ]] || die "$label: machine '$machine', expected ARM"
      ;;
    *) die "unsupported ABI: $ABI" ;;
  esac

  local aligns
  aligns="$("$READELF" -lW "$file" | awk '$1 == "LOAD" {print $NF}' | sort -u)"
  [ -n "$aligns" ] || die "$label: no PT_LOAD segments found"
  local a
  for a in $aligns; do
    case "$a" in
      0x*) ;;
      *) die "$label: unexpected LOAD alignment: $a" ;;
    esac
    if [ $((a)) -lt "$min_align" ]; then
      die "$label: LOAD alignment $a is smaller than required $min_align bytes for $ABI"
    fi
  done
  echo "OK  $label: $machine, LOAD align: $(echo "$aligns" | tr '\n' ' ') (min $min_align)"
}

check_abi_and_align "$LIB" "libnode.so"

if [ -n "$LIBCXX" ]; then
  check_abi_and_align "$LIBCXX" "libc++_shared.so"
fi

NEEDED="$("$READELF" -dW "$LIB" | grep -F 'libc++_shared.so' || true)"
[ -n "$NEEDED" ] || die "libnode.so does not depend on libc++_shared.so"

DYN="$("$READELF" --dyn-syms -W "$LIB")"
grep -Eq ' _ZN4node5StartEiPPc$' <<< "$DYN" || die "node::Start(int, char**) is not exported"
grep -Eq ' napi_create_object$' <<< "$DYN" || die "napi_create_object is not exported"
grep -Eq ' napi_get_cb_info$' <<< "$DYN" || die "napi_get_cb_info is not exported"
NAPI_COUNT="$(grep -c ' napi_' <<< "$DYN" || true)"
[ "$NAPI_COUNT" -ge 100 ] || die "too few N-API symbols exported: $NAPI_COUNT"

grep -aFq "node.js/v${EXPECTED}" "$LIB" || die "libnode.so does not contain node.js/v${EXPECTED}"

echo "OK  libnode.so exports node::Start and $NAPI_COUNT napi_* symbols, version string node.js/v$EXPECTED"
