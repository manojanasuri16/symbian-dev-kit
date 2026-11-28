# hello-native: a minimal native S60 3rd Edition GUI app (Symbian C++)

A real AVKON application: menu (Tap / About / Exit), a control that draws text and counts key presses,
an information note. No capabilities needed, so it installs on any S60 3rd Edition phone, no unlock required.

```sh
sh examples/hello-native/build.sh        # -> examples/hello-native/dist/HelloNative.sis  (FP2 SDK)
FP1=1 sh examples/hello-native/build.sh  # build against the FP1 SDK (one binary for N82 and N79)
```
Needs the toolchain (`../symbian-s60v3-toolchain`, see the main README) and `tools/setup-pys60-tools.sh` (used for signing/packaging).

## The files
| File | What it is |
|---|---|
| `group/bld.inf`, `group/hellonative.mmp` | build description: target, UIDs, capabilities, libraries, resource files |
| `inc/hellonative.h` | the four classes every GUI app has: Application, Document, AppUi, Control |
| `src/hellonative.cpp` | `E32Main` entry point, Application and Document |
| `src/appui.cpp` | AppUi: creates the control, handles menu commands |
| `src/container.cpp` | the control: `Draw()` and key handling |
| `data/hellonative.rss` | menu, softkeys, app name; compiled to `hellonative.rsc` |
| `data/hellonative_reg.rss` | app registration (makes it show up in the menu) |
| `build.sh` | build, stage files like on the phone, package and sign with Ensymble |

## Making your own app from it
1. Pick a new UID in `0xE0000000-0xEFFFFFFF` that no other binary of yours uses. Change it in **four** places:
   `hellonative.mmp` (UID and SECUREID), `hellonative.h` (`KUidHelloNative`), `hellonative_reg.rss` (UID3), `build.sh` (`--uid`).
2. Rename the files and `hellonative` in the `.mmp`, `.rss` (also the `NAME` line and `.rsg` include), `build.sh`.
3. Put your logic in the control (or add views); add menu items in the `.rss` plus a command in `hellonative.hrh`.

## Notes
- Capabilities: `CAPABILITY None` here. Add only what you need; some (e.g. MultimediaDD) need an Open4All phone.
- No icon: the phone shows a default one. A custom icon needs an `.mif` made with `mifconv` from SVGs and an `icon_file` entry in the `.rss`.
- Packaging uses Ensymble `simplesis`: GnuPoc's `makesis` is not built (it needs OpenSSL 1.0).
- Compile-checked against FP2 (S60 3.2) and FP1 (S60 3.1) with the toolchain. **Not yet run on a phone.**
