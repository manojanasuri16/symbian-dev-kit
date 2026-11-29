# Ways to build Symbian S60 3rd Edition apps

Research notes on every route to an app for S60 3rd Edition phones. They focus on
the N79 (S60 3rd **FP2**, S60 3.2) and the N82 (S60 3rd **FP1**, S60 3.1).
Notes were written in November 2026, and most sources are 2007–2011 Nokia/Qt material.

## Summary

| Route | Language | Package | N82 (FP1) | N79 (FP2) | Runtime on phone | System access |
|---|---|---|---|---|---|---|
| PyS60 | Python 2.2 / 2.5 | .sis (Ensymble) | yes | yes | PyS60 runtime | good (`appuifw`, `socket`, `camera`, `e32`, ...) |
| Native Symbian C++ | C++ (Symbian idioms) | .sis/.sisx (makesis, signsis) | yes | yes | none | full (limited by capabilities and signing) |
| PyS60 + native .pyd | Python + C++ | one .sis | yes | yes | PyS60 runtime | full, where needed |
| Open C / Open C++ | POSIX C, STL C++ | .sis | yes (plug-in) | yes (built in, plug-in for newer libs) | Open C sis files (libc, libm, libpthread, stdcpp ...) | as native |
| Qt for Symbian | C++ / Qt | .sis (+ Smart Installer) | **Qt 4.6.x only** | **Qt 4.6.x only** | Qt + Open C sis files (several MB) | as native, plus Qt APIs |
| Java ME | Java (MIDP 2.0 / CLDC 1.1) | .jar/.jad | yes | yes | built in | sandboxed, JSRs plus prompts |
| Flash Lite | ActionScript | .swf in .sis | yes | yes | built in (Flash Lite 2.x/3.x) | very limited |
| Web Runtime (WRT) widgets | HTML/CSS/JS | .wgz | only on some phones, after a firmware update | yes (WRT 1.0) | built in | WRT 1.0: almost none |
| Other scripting (Ruby, Lua, m/mShell) | various | .sis | mostly dead projects | – | own runtime | varies |

## 1. Python for S60 (PyS60)
- This is the main route in this kit (see [WRITING-PYS60-APPS.md](WRITING-PYS60-APPS.md)).
- It's fast to iterate on, and you package with Ensymble with no compiler needed.
- Limits: the old Python language, slow start-up, the runtime must be installed on the phone, and no access beyond the bundled modules.

## 2. Native Symbian C++
- Uses the S60 SDK with GCCE through GnuPoc: `.mmp`, `bld.inf`, `bldmake`/`abld`, `makesis`, `signsis`.
- It gives full API access: background servers, key capture, low-level hardware, and anything PyS60 lacks.
- The cost is Symbian idioms: leaves/TRAP, the cleanup stack, two-phase construction, descriptors and active objects.
- See `examples/hello-native/`.

## 3. Hybrid: PyS60 plus native .pyd extensions
- The UI and logic stay in Python, and C++ modules handle the heavy or privileged parts (crypto, TLS, codecs).
- It's usually the best trade-off: quick UI work, native speed where it matters, and one .sis to ship.

## 4. Open C / Open C++
- These are Nokia's POSIX layers: libc, libm, libpthread, libz, libcrypto/libssl, libglib, plus the Open C++ STL, iostreams and Boost subset.
- The 2007 plug-in targeted S60 3rd Edition and FP1 phones. Open C became a native part of the platform from FP2. Newer library versions still ship as signed .sis files that must be installed on the phone.
- **libc is the one library you must always link.** The C++ runtime ships separately (`stdcpp_s60_<ver>.sis`).
- Best for porting existing C libraries (zlib, SQLite, BearSSL and so on) without rewriting them in Symbian idioms. A port can still be wrapped as a .pyd.

## 5. Qt for Symbian
### What runs on these phones
- On S60 3rd FP1 and FP2, the ceiling is **Qt 4.6.x** (4.6.3), delivered through the Smart Installer.
- Qt 4.7.x is officially for S60 5th Edition and newer, in firmware on Symbian Anna and Belle.
- **QML / Qt Quick (Qt 4.7) is therefore not an option on the N79 or N82.**
- Requirements: Open C/C++ installed, and the Qt sis files (several MB) installed on the phone.
- The tooling was the Windows-only Nokia Qt SDK / Qt SDK 1.x. On Linux that means Wine or a VM, separate from GnuPoc.

### What Qt gives that PyS60 or native code don't, in practice
Qt is built on native Symbian C++, so in theory nothing is *impossible* without it. The difference is effort:
1. **Embeddable QtWebKit:** an HTML engine inside your own app, with a JS↔C++ bridge (`addToJavaScriptWindowObject`) and control over the network layer. The system browser can't be embedded and controlled that way from PyS60.
2. **A rich custom-graphics UI:** QGraphicsView, an anti-aliased QPainter, stylesheets and layouts. PyS60's `graphics` and Avkon are basic by comparison. Animated declarative UI (QML) needs Qt 4.7, which these phones can't run.
3. **The same source on desktop and the phone:** you can develop and debug on Linux, then rebuild for Symbian.
4. **Modern C++ libraries:** QtNetwork (HTTP, SSL), XML, QtSql/SQLite, threads, and signals/slots, with no descriptors or TRAP.
5. **Qt Mobility APIs** (contacts, location, sensors, messaging, multimedia, system info) as clean wrappers. Not every Mobility version or module supported 3rd Edition, so check before you rely on one.

### Costs
- A large runtime download for users, and slower start-up and drawing than Avkon on a CPU around 370 MHz with no GPU path.
- It doesn't look quite native, and it needs a second, old, Windows-centric toolchain.
- **Verdict for this kit:** use Qt only when you need an embedded browser engine you control, or a heavy custom-graphics UI. Otherwise use PyS60 with .pyd extensions, or native code.

## 6. Java ME
- MIDP 2.0 / CLDC 1.1, with Nokia JSRs: JSR-75 (files, PIM), JSR-179 (location), JSR-205 (messaging), JSR-234 (multimedia) and others.
- It's portable, and the same .jar also runs on Series 40.
- It's sandboxed: security prompts unless the app is signed, and no access to native system internals.

## 7. Flash Lite
- 2.x/3.x player in firmware. It's used for games, animated UI and screensavers, with very little system access.

## 8. Web Runtime (WRT) widgets
- WRT 1.0 arrived with S60 3rd FP2, which makes it available on the N79.
- Some FP1 phones (N95, N82, E71, E66, E90) gained it through firmware updates, so check the N82's firmware.
- WRT 1.1 (S60 5th Edition) added JavaScript access to platform services. WRT 1.0 is close to a sandboxed web page.

## 9. Other scripting runtimes
- Ruby for Symbian, Lua ports, and m (mShell) existed. They are hard to find now, and none is worth a new project.

## Recommendation
1. **PyS60** for apps and UI.
2. **Native C++ as .pyd extensions** for speed or privileges. Use **Open C** to port C libraries.
3. **A standalone native .exe** for background servers and key hooks, or anything PyS60 can't host.
4. **Java ME** only if Series 40 phones matter.
5. **Qt 4.6** only for an embedded WebKit or a heavy custom UI, after accepting the runtime and toolchain cost.

## Sources
- Qt wiki, *Support for Symbian*: https://wiki.qt.io/Support-for-Symbian
- Qt 4.8 *Platform notes – Symbian*: https://doc.qt.io/qt-4.8/platform-notes-symbian.html
- Qt 4.8 *Requirements – Symbian* (Open C/C++, stdcpp sis): https://doc.qt.io/qt-4.8/requirements-symbian.html
- Qt 4.8 *Deploying on Symbian*: https://doc.qt.io/qt-4.8/deployment-symbian.html
- Qt blog, *Qt 4.7.4 release bundle for Symbian*: https://qt.io/blog/2011/11/08/qt-4-7-4-release-bundle-for-symbian-news
- Dr. Dobb's, *Open C: paving the way for porting*: https://drdobbs.com/cpp/open-c-paving-the-way-for-porting/198702204
- All About Symbian, *Open C SDK plug-in available*: https://allaboutsymbian.com/news/item/5117_Open_C_SDK_plug-in_now_availab.php
- All About Symbian, *S60 Widgets and Web Run-Time*: https://allaboutsymbian.com/news/item/5152_S60_Widgets_and_Web_Run-Time.php
- WebKit-dev, *S60 FP1 vs S60WebKit*: https://lists.webkit.org/pipermail/webkit-dev/2008-July/004426.html
