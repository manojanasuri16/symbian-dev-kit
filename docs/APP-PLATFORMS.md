# Ways to build Symbian S60 3rd Edition apps

Research notes on every route to an app for S60 3rd Edition phones, all three releases.
Notes were written in November 2026, and most sources are 2007–2011 Nokia/Qt material.

## S60 3rd Edition releases

| Release | S60 version | Symbian OS | Example phones | Notes |
|---|---|---|---|---|
| 3rd Edition (initial) | 3.0 | 9.1 | N73, N80, E61, E60, N91, 3250 | Flash Lite 1.1 |
| Feature Pack 1 | 3.1 | 9.2 | N95, N82, E71, E66, E90, 6120 | new browser, Flash Lite 2.x |
| Feature Pack 2 | 3.2 | 9.3 | N79, N78, N96, 6220 Classic, 6210 Navigator | built-in Open C, Web Runtime |

- Apps written for 3.0 run on FP1 and FP2. The reverse is not guaranteed, so build against the oldest SDK you want to support.
- A phone cannot be upgraded to a newer Feature Pack.
- Check a phone's release with `*#0000#` or a spec table before you choose a route.

## Summary

| Route | Language | Package | 3.0 | FP1 (3.1) | FP2 (3.2) | Runtime on phone | System access |
|---|---|---|---|---|---|---|---|
| PyS60 | Python 2.2 / 2.5 | .sis (Ensymble) | yes | yes | yes | PyS60 runtime | good (`appuifw`, `socket`, `camera`, `e32`, ...) |
| Native Symbian C++ | C++ (Symbian idioms) | .sis/.sisx (makesis, signsis) | yes | yes | yes | none | full (limited by capabilities and signing) |
| PyS60 + native .pyd | Python + C++ | one .sis | yes | yes | yes | PyS60 runtime | full, where needed |
| Open C / Open C++ | POSIX C, STL C++ | .sis | plug-in | plug-in | built in (plug-in for newer libs) | Open C sis files (libc, libm, libpthread, stdcpp ...) | as native |
| Qt for Symbian | C++ / Qt | .sis (+ Smart Installer) | **no** | **Qt 4.6.x only** | **Qt 4.6.x only** | Qt + Open C sis files (several MB) | as native, plus Qt APIs |
| Java ME | Java (MIDP 2.0 / CLDC 1.1) | .jar/.jad | yes | yes | yes | built in | sandboxed, JSRs plus prompts |
| Flash Lite | ActionScript | .swf in .sis | 1.1 | 2.x | 3.x | built in | very limited |
| Web Runtime (WRT) widgets | HTML/CSS/JS | .wgz | no | only on some phones, after a firmware update | yes (WRT 1.0) | built in | WRT 1.0: almost none |
| Other scripting (Ruby, Lua, m/mShell) | various | .sis | mostly dead projects | | | own runtime | varies |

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
- The initial 3rd Edition (3.0) is not supported. On FP1 and FP2 the ceiling is **Qt 4.6.x** (4.6.3), delivered through the Smart Installer.
- Qt 4.7.x is officially for S60 5th Edition and newer, in firmware on Symbian Anna and Belle.
- **QML / Qt Quick (Qt 4.7) is therefore not an option on any S60 3rd Edition phone.**
- Requirements: Open C/C++ installed, and the Qt sis files (several MB) installed on the phone.
- The tooling was the Windows-only Nokia Qt SDK / Qt SDK 1.x. On Linux that means Wine or a VM, separate from GnuPoc.

### What Qt gives that PyS60 or native code don't, in practice
Qt is built on native Symbian C++, so in theory nothing is *impossible* without it. The difference is effort:
1. **Embeddable QtWebKit:** an HTML engine inside your own app, with a JS↔C++ bridge (`addToJavaScriptWindowObject`) and control over the network layer. The system browser can't be embedded and controlled that way from PyS60.
2. **A rich custom-graphics UI:** QGraphicsView, an anti-aliased QPainter, stylesheets and layouts. PyS60's `graphics` and Avkon are basic by comparison. Animated declarative UI (QML) needs Qt 4.7, which S60 3rd phones can't run.
3. **The same source on desktop and the phone:** you can develop and debug on Linux, then rebuild for Symbian.
4. **Modern C++ libraries:** QtNetwork (HTTP, SSL), XML, QtSql/SQLite, threads, and signals/slots, with no descriptors or TRAP.
5. **Qt Mobility APIs** (contacts, location, sensors, messaging, multimedia, system info) as clean wrappers. Not every Mobility version or module supported 3rd Edition, so check before you rely on one.

### Costs
- A large runtime download for users, and slower start-up and drawing than Avkon on CPUs of about 220–370 MHz, mostly with no GPU path.
- It doesn't look quite native, and it needs a second, old, Windows-centric toolchain.
- **Verdict for this kit:** use Qt only when you need an embedded browser engine you control, or a heavy custom-graphics UI. Otherwise use PyS60 with .pyd extensions, or native code.

## 6. Java ME
- MIDP 2.0 / CLDC 1.1, with Nokia JSRs: JSR-75 (files, PIM), JSR-179 (location), JSR-205 (messaging), JSR-234 (multimedia) and others.
- It's portable, and the same .jar also runs on Series 40.
- It's sandboxed: security prompts unless the app is signed, and no access to native system internals.

## 7. Flash Lite
- The player is in firmware: 1.1 on 3.0, 2.x on FP1, 3.x on FP2. It's used for games, animated UI and screensavers, with very little system access.

## 8. Web Runtime (WRT) widgets
- WRT 1.0 arrived with S60 3rd FP2, so it works on every FP2 phone.
- Some FP1 phones (N95, N82, E71, E66, E90) gained it through firmware updates, so check the phone's firmware.
- The initial 3rd Edition (3.0) doesn't have it.
- WRT 1.1 (S60 5th Edition) added JavaScript access to platform services. WRT 1.0 is close to a sandboxed web page.

## 9. Other scripting runtimes
- Ruby for Symbian, Lua ports, and m (mShell) existed. They are hard to find now, and none is worth a new project.

## Recommendation
1. **PyS60** for apps and UI.
2. **Native C++ as .pyd extensions** for speed or privileges (build against the oldest SDK you target). Use **Open C** to port C libraries.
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
- Mobile-Review, *S60 3rd FP1 review*: https://mobile-review.com/review/nokia-s60-3dfp1-en.shtml
- Mobile-Review, *S60 3rd FP2 review*: https://mobile-review.com/review/nokia-s60-fp2-full-en.shtml
- Softpedia, *Nokia updates Symbian OS (FP2)*: https://news.softpedia.com/news/Nokia-Updates-Symbian-OS-46456.shtml
