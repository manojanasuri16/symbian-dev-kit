# Writing PyS60 apps (Python for S60 1.4.5 = Python 2.2)

Start from `examples/hello-pys60/` (builds to a .sis with `sh examples/hello-pys60/build.sh`).
Real, bigger apps to copy patterns from (all open source, same author):
[RetroSend](https://github.com/manojanasuri16/RetroSend) (sockets, HTTP, file transfer, settings),
[RetroTorch](https://github.com/manojanasuri16/RetroTorch) (native `.pyd`, camera LED, SIS packaging),
[RetroTele](https://github.com/manojanasuri16/RetroTele) (crypto, threads, big UI).
Reusable parts: [pys60-toolbox](https://github.com/manojanasuri16/pys60-toolbox) (Python 2.2 checkers, notes).

## Python 2.2 rules (the phone's interpreter)
- No `True`/`False` (use 1/0), no generators, no `enumerate`, no `sum`, no `sorted`, no `set`, no decorators, no `with`, no `x if c else y`.
- No long ints, no `<<` on large values, no step slices (`a[::2]`).
- Source must be ASCII. Text shown on screen must be `unicode` (`u"..."`).
- Modules that exist: `os`, `sys`, `socket`, `time`, `struct`, `thread`, `e32`, `appuifw`, `graphics`, `audio`, `camera`, `sysinfo`, `messaging`, `inbox`, `contacts`. No `json`, `urllib2`, `threading` niceties: use `thread` and `e32.Ao_lock`.
- Lint on the PC before building; Python 2.7 will accept things 2.2 rejects.

## The UI toolkit: `appuifw`
```python
import appuifw, e32
appuifw.app.title = u"My app"
appuifw.app.menu = [(u"Do it", handler), (u"Exit", quit)]       # Options menu
appuifw.app.exit_key_handler = quit
appuifw.note(u"Saved", "info")                                  # also "error", "conf"
name = appuifw.query(u"Name?", "text", u"")                     # "number", "date", "query" (yes/no)
i = appuifw.popup_menu([u"One", u"Two"], u"Pick")               # index or None
body: appuifw.Text()  | appuifw.Listbox([u"a", u"b"], on_select) | appuifw.Canvas(redraw_callback=f)
appuifw.app.body = body
appuifw.app.screen = "normal"    # "large", "full" for more room
lock = e32.Ao_lock(); ...; lock.wait()                          # keep the app alive; lock.signal() to exit
```
Use `appuifw.Form` for settings screens, tabs via `appuifw.app.set_tabs(...)`.
Draw with `graphics.Image` on a `Canvas` for games and custom UI.

## Files, network, threads
- Private data folder: `C:\Data\<yourapp>\` (or `E:\...`). Log to a text file on the card root while developing: easiest debugging.
- Sockets: `socket.socket()`, set an access point first: `socket.set_default_access_point(socket.access_point(id))` or use `socket.select_access_point()`.
- Never block the UI thread: run work with `thread.start_new_thread` and post results back with `e32.ao_callgate(fn)` (UI calls are only safe from the main thread).
- Memory is small (the heap is what `--heapsize` sets): avoid large strings and lists.

## Debug loop that works
1. Lint and run logic in PC tests (Python 2.7 with the Python 2.2 checks).
2. Build the .sis, copy it to the card's `Install` folder, install on the phone.
3. App errors: have `launcher.py` catch the exception and show/log it (see the example), then read the log file from the card.
4. Hands-off alternative (unlocked phone): [SymbioLink](https://github.com/manojanasuri16/SymbioLink) (`pipx install symbiolink`) is adb for S60v3 over Wi-Fi or USB. `symdb install app.sis` installs silently, `symdb shell am start <uid>` starts the app, `symdb logcat -f` follows its log, `symdb pull` fetches files and `symcast` mirrors the screen with keypad control, so an agent can run the whole loop without touching the phone.
5. "Unable to install": duplicate UID. "Update error"/"access not granted": capabilities need an Open4All phone.

## Going native
Speed or system APIs (camera LED, crypto, audio hardware) need a Symbian C++ `.pyd` extension: see the toolchain README, "Writing a native PyS60 module", and `symbian-torch-pyd` for a worked, device-tested one.
