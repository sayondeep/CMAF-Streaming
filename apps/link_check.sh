#!/bin/bash
# link_check.sh — proves what a program does NOT contain, from its symbols.
#
#   apps/link_check.sh [build/pushav]
#
# pushav must hold the recorder (cmr::recorder, cmr::upload, cmr::tls, cmr::http2) and, for
# --matter, the Matter example's adapter (matter_push_av: Matter's rules only), but nothing of:
#   a WebRTC stack:  wr:: (CoreRTC's namespace; the recorder started there, in its own folders)
#   the Matter SDK:  chip::
# Exit 0: as stated. Tooling, not product.
set -u
bin="${1:-build/pushav}"
[ -x "$bin" ] || { echo "no $bin: build it first"; exit 2; }
syms=$(nm -C "$bin" 2>/dev/null)
fail=0
count() { printf '%s\n' "$syms" | grep -cE "$1"; }
for ns in '(^|[^A-Za-z0-9_])wr::' '(^|[^A-Za-z0-9_])chip::'; do
  n=$(count "$ns")
  if [ "$n" -ne 0 ]; then echo "FAIL  $n symbols of ${ns#*)}"; fail=1; else echo "ok    none of ${ns#*)}"; fi
done
for ns in 'cmr::recorder::' 'cmr::upload::' 'cmr::tls::' 'cmr::http2::' 'matter_push_av::'; do
  n=$(count "$ns")
  if [ "$n" -eq 0 ]; then echo "FAIL  no $ns — is this the right program?"; fail=1; else echo "ok    $n symbols of $ns"; fi
done
exit $fail
