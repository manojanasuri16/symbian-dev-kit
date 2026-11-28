#!/bin/sh
# Template: build a native S60 module/exe. Set TC to your symbian-s60v3-toolchain checkout.
set -e
TC=${TC:-$(cd "$(dirname "$0")/../../symbian-s60v3-toolchain" && pwd)}
. "$TC/env.sh"            # use env-fp1.sh for FP1 / one binary for both phones
cd "$(dirname "$0")/group"
bldmake bldfiles
abld build gcce urel
mkdir -p ../out
cp "$EPOCROOT"epoc32/release/gcce/urel/*.pyd "$EPOCROOT"epoc32/release/gcce/urel/*.exe ../out/ 2>/dev/null || true
ls -la ../out
