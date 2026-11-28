#!/bin/sh
# Builds dist/HelloPyS60.sis. Run ../../tools/setup-pys60-tools.sh once first.
set -e
cd "$(dirname "$0")"
KIT=$(cd ../.. && pwd)
PY=$KIT/tools/mamba/py27/bin/python2
ENS=$KIT/tools/ensymble/src/ensymble.py
UID_=0xE0000001        # unprotected test range; change it for every new app
VERSION=$(sed -n 's/^VERSION = u"\([0-9.]*\)".*/\1/p' app.py)
mkdir -p build/app dist cert
if [ ! -f cert/key.pem ]; then   # self-signed, valid 2008-2037 (never commit cert/)
  openssl req -x509 -newkey rsa:1024 -sha1 -nodes -not_before 20080101000000Z -not_after 20371231000000Z \
    -subj "/CN=HelloPyS60" -keyout cert/key.pem -out cert/cert.pem
  openssl rsa -in cert/key.pem -traditional -out cert/key.pem
fi
rm -rf build/app && mkdir -p build/app
cp launcher.py build/app/default.py
cp app.py build/app/
$PY $ENS py2sis --uid=$UID_ --appname=HelloPyS60 --version=$VERSION --caption="Hello PyS60" \
  --vendor=Example --icon=icon.svg --caps=LocalServices+NetworkServices+ReadUserData+WriteUserData \
  --heapsize=4k,4M --cert=cert/cert.pem --privkey=cert/key.pem build/app dist/HelloPyS60.sis </dev/null
ls -la dist
