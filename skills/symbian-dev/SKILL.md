---
name: symbian-dev
description: Build apps for Symbian S60 3rd Edition phones (Nokia N79, N82, N95, E71 ...) on modern Linux. Use whenever the user wants to set up, build, package, sign or install anything for Symbian/S60, PyS60 (Python for S60), native .pyd/.exe/.dll, .sis/.sisx files, GnuPoc, or the S60 SDK. Knows the toolchain layout, build commands, packaging flow and the pitfalls, so nothing is rediscovered.
---

# Symbian S60 3rd Edition development (Linux)

Target: S60 3rd Edition, FP1 (Symbian 9.2, e.g. N82/N95/E51) and FP2 (9.3, e.g. N79/N85/E75).
Screen 240x320 on most. Python for S60 **1.4.5 = Python 2.2**. Native code: C++ with GCCE 3.4.3.

Paths below use `$KIT` (this repo) and `$TC` (the toolchain repo, default `$KIT/../symbian-s60v3-toolchain`).
Find them first (`ls`, or ask the user). Never hard-code someone else's home directory.

## 1. Setup (once per machine)
If `$TC/s60_32/epoc32` does not exist, the toolchain is not installed:
1. `git clone https://github.com/manojanasuri16/symbian-s60v3-toolchain $TC`
2. Read `$TC/README.md` "Host packages", install them (needs `unshield`, 32-bit glibc, perl, gcc, make).
3. `cd $TC && sh fetch.sh && sh setup.sh` (about 1 min after the ~900 MB download; FP1 SDK optional: `WITH_FP1=0`).
4. Verify: build `$TC/examples/hellopyd` (see section 2).
5. For PyS60 apps also run `sh $KIT/tools/setup-pys60-tools.sh` (private Python 2.7 + Ensymble).
Everything installs inside the repo folder, nothing system-wide. Do not reinstall or re-download if it already exists.

## 2. Build native code (.pyd / .exe / .dll)
```sh
. $TC/env.sh            # FP2: EPOCROOT=$TC/s60_32/   (use env-fp1.sh for FP1)
cd <project>/group && bldmake bldfiles && abld build gcce urel
# output: $EPOCROOT/epoc32/release/gcce/urel/
```
`EPOCROOT` must end with `/`. See `templates/native-build.sh`. For one binary on both FP1 and FP2, build against FP1.

## 3. Python for S60 apps
- Phone needs `PythonForS60_1_4_5_3rdEd.sis` (setup-pys60-tools.sh downloads it).
- Python 2.2 limits: no `<<` on big values, no long ints, no step slices, no non-ASCII source. Lint before building.
- Package with Ensymble: `templates/pys60-build-sis.sh` is a working pattern (self-signed cert, caps, UID, version).
- Native `.pyd`: needs the right UID and an **ordinal-1 init export** (freeze with a `.def`); goes in `\sys\bin`, loaded with `imp.load_dynamic` on 3rd Ed.
- GCCE exports vtables first, so mind `.def` ordering. Big stacks need a thread with a larger stack.

Start new apps from `examples/hello-pys60/` (Python) or `examples/hello-native/` (C++ GUI app; packaged with Ensymble `simplesis`, since GnuPoc makesis is not built); UI and Python 2.2 details: `docs/WRITING-PYS60-APPS.md`.

## 4. Signing, UIDs, capabilities
- Self-signed cert works only on an **unlocked phone** (Open4All, e.g. RomPatcher+ "Open4All rp+" / EasyHackKit). Install failures like "access not granted" / "Update error" usually mean it is off: ask first.
- Make the cert valid 2008-2037 so it still installs when the phone's date is set back.
- Use the **unprotected test range 0xE0000000-0xEFFFFFFF** or your own allocated UIDs. **Two binaries with the same UID/SID give "Unable to install"**: keep one UID registry file in your project (UID, project, binary or package, status: active/retired/reserved) and a small script that greps every `.mmp`, `.pkg`, build script and source file for your UID prefix, fails on clashes or unregistered UIDs, and prints the next free UID. Run it before assigning a UID and before every release build. Never reuse a retired UID: old versions may still be installed on someone's phone.
- Depend only on platform UID `0x101F7961` (S60 3rd Edition, any version) in the `.pkg`, never FP1/FP2 alone.
- Capabilities beyond user-grantable (e.g. MultimediaDD, ReadDeviceData) need the unlocked phone.

## 5. Known pitfalls
- PyS60 app installed to the memory card dies at start: `appuifwmodule.rsc` loads from the app's own drive. Ship a small native helper exe run on install that copies the rsc to `<drive>:\resource\apps\`.
- `abld` output files in `group/` are per-EPOCROOT: use a scratch copy to compile-check against the other SDK.
- FP2-only APIs (e.g. ECam advanced settings) do not exist on FP1: make an `_fp1` variant.
- Modern host tools: GnuPoc needs the compat wrappers/patches from the toolchain repo; if a new distro breaks a tool, fix it there.
- `.c` files in an `.mmp` are compiled by `g++ -x c` with the C++-only `-Wno-ctor-dtor-privacy`, so cc1 warns once per C file, and makmake warns that it cannot find GCC's own `stddef.h`/`limits.h`/`stdbool.h`. For warning-free C99 code (e.g. a vendored C library) compile it in `build.sh` with `arm-none-symbianelf-gcc -std=gnu99 -march=armv5t -mapcs -msoft-float -O2 -fno-unit-at-a-time -nostdinc -I<shims> -I<gcc include>`, `ar` it into `epoc32/release/armv5/urel/<name>.lib` and link it with `STATICLIBRARY`. There is no libc unless you link estlib/Open C: small shim headers that map `malloc`/`memcpy`/`sqrt` to `User::Alloc`/`Mem::` wrappers work.
- `arm-none-symbianelf-gcc: No such file` although it exists = 32-bit loader missing (`lib32-glibc` / `libc6:i386`).

## 6. Testing on the phone without touching it
If the user has [SymbioLink](https://github.com/manojanasuri16/SymbioLink) on the phone (`pipx install symbiolink`, needs Open4All): `symdb install app.sis [--drive C]` (silent), `symdb uninstall 0x<uid>`, `symdb shell am start <uid|name>`, `symdb shell ps` / `kill`, `symdb logcat -f [file]`, `symdb push` / `pull`, `symdb screencap`, `symdb input key <name>`, `symcast` for a live mirror. Use it for the build-install-run-read-log loop instead of asking the user to copy and tap.

## 7. Working rules
Put build steps in a `build.sh` per project, rather than running tools ad hoc. Bump the app version for every build handed over. Keep keys and certs out of git.
