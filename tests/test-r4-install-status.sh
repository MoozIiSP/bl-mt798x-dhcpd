#!/bin/sh
# Execute the actual environment strings with failures injected into I/O.
set -eu
cd "$(dirname "$0")/../uboot-mtk-20250711"
entry() { sed -n "s/^$2=//p" "bananapi_bpi-r4_$1_env"; }
fileaddr=0; part_slot_a=a; part_slot_b=b; loadaddr=0
for fail in erase write select restore none; do
 trace=''; mmc() { case "$*" in 'partconf 0 1 1 1') op=select;; 'partconf 0 1 1 0') op=restore;; *) op=$1;; esac; trace="$trace $op"; test "$op" != "$fail"; }
 if eval "$(entry snand emmc_write_bl2)"; then test "$fail" = none; else test "$fail" != none; fi
 case "$trace" in *' restore') :;; *) exit 1;; esac
done
setenv() { :; }; run() { return 1; }
if msg=$(eval "$(entry snand emmc_write_both)"); then exit 1; fi
test -z "$msg"
trace=''; run() { trace="$trace $1"; test "$1" != sdmmc_read_recovery; }; iminfo() { :; }
if eval "$(entry sdmmc ubi_init_openwrt)"; then exit 1; fi
test "$trace" = ' sdmmc_read_recovery'
echo 'PASS: BL2 failure propagation and partition cleanup; slot failure; recovery failure'
