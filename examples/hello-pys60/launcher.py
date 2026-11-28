# Installed as default.py. Runs app.py from the app's private folder and shows any error on screen.
import sys
import appuifw

UID = "e0000001"       # must match the --uid in build.sh (lower-case hex, no 0x)
for drive in ["C", "E"]:
    p = drive + ":\\private\\" + UID + "\\"
    try:
        import os
        if os.path.exists(p + "app.py") and p not in sys.path:
            sys.path.insert(0, p)
    except:
        pass
try:
    import app
except:
    appuifw.note(u"Start failed: " + unicode(str(sys.exc_info()[1])), "error")
