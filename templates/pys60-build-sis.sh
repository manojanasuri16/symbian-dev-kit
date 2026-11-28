#!/bin/sh
# Template: package a PyS60 app (Python 2.2) into a self-signed .sis with Ensymble.
# Layout: app.py (your code), launcher.py -> becomes default.py, icon.svg. Run tools/setup-pys60-tools.sh first.
set -e
cd "$(dirname "$0")"
KIT=${KIT:-$(cd ../symbian-dev-kit && pwd)}
PY=$KIT/tools/mamba/py27/bin/python2
ENS=$KIT/tools/ensymble/src/ensymble.py
NAME=MyApp; UID=0xE0000001          # pick a UID that no other binary of yours uses
VERSION=$(sed -n 's/^VERSION = u"\([0-9.]*\)".*/\1/p' app.py)
mkdir -p build/app dist cert
if [ ! -f cert/key.pem ]; then      # self-signed, valid 2008-2037; never commit cert/
  openssl req -x509 -newkey rsa:1024 -sha1 -nodes -not_before 20080101000000Z -not_after 20371231000000Z \
    -subj "/CN=$NAME" -keyout cert/key.pem -out cert/cert.pem
  openssl rsa -in cert/key.pem -traditional -out cert/key.pem
fi
cp launcher.py build/app/default.py; cp app.py build/app/
$PY $ENS py2sis --uid=$UID --appname=$NAME --version=$VERSION --caption=$NAME --vendor=$NAME \
  --icon=icon.svg --caps=LocalServices+NetworkServices+ReadUserData+WriteUserData \
  --heapsize=4k,4M --cert=cert/cert.pem --privkey=cert/key.pem build/app dist/$NAME.sis </dev/null
ls -la dist
