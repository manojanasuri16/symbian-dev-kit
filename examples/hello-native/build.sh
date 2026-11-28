#!/bin/sh
# Builds dist/HelloNative.sis. Needs the toolchain (env.sh) and tools/setup-pys60-tools.sh (for signing).
# TC = your symbian-s60v3-toolchain checkout (default: next to this kit). FP1=1 builds against the FP1 SDK.
set -e
cd "$(dirname "$0")"
KIT=$(cd ../.. && pwd)
TC=${TC:-$(cd "$KIT/../symbian-s60v3-toolchain" && pwd)}
if [ "$FP1" = 1 ]; then . "$TC/env-fp1.sh"; else . "$TC/env.sh"; fi
(cd group && bldmake bldfiles && abld build gcce urel)
mkdir -p dist cert
# Stage the files in the layout they get on the phone, then let Ensymble make the .sis
# (GnuPoc's makesis needs wine/OpenSSL 1.0, so it is not used).
R=$EPOCROOT"epoc32"
rm -rf build/stage && mkdir -p build/stage/sys/bin build/stage/resource/apps build/stage/private/10003a3f/import/apps
cp $R/release/gcce/urel/hellonative.exe build/stage/sys/bin/
cp $R/data/z/resource/apps/hellonative.rsc build/stage/resource/apps/
cp $R/data/z/private/10003a3f/import/apps/hellonative_reg.rsc build/stage/private/10003a3f/import/apps/
PY=$KIT/tools/mamba/py27/bin/python2; ENS=$KIT/tools/ensymble/src/ensymble.py
if [ ! -f cert/key.pem ]; then   # self-signed, valid 2008-2037 (never commit cert/)
  openssl req -x509 -newkey rsa:1024 -sha1 -nodes -not_before 20080101000000Z -not_after 20371231000000Z \
    -subj "/CN=HelloNative" -keyout cert/key.pem -out cert/cert.pem
  openssl rsa -in cert/key.pem -traditional -out cert/key.pem
fi
$PY $ENS simplesis --uid=0xE0000002 --caption=HelloNative --version=0.1.0 \
  --vendor=Example --cert=cert/cert.pem --privkey=cert/key.pem --drive=any build/stage dist/HelloNative.sis </dev/null
ls -la dist
