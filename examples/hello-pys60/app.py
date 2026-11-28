# Hello PyS60: a complete minimal app (Python 2.2 syntax: no generators, no True/False, ASCII source).
import appuifw
import e32

VERSION = u"0.1.0"

lock = e32.Ao_lock()
count = [0]


def show():
    appuifw.app.body = appuifw.Text(u"Hello from Symbian!\nVersion %s\nTapped: %d times" % (VERSION, count[0]))


def tap():
    count[0] = count[0] + 1
    show()


def ask_name():
    name = appuifw.query(u"Your name?", "text", u"")
    if name:
        appuifw.note(u"Hi " + name, "info")


def quit():
    lock.signal()


appuifw.app.title = u"Hello PyS60"
appuifw.app.menu = [(u"Tap", tap), (u"Say hi", ask_name), (u"Exit", quit)]
appuifw.app.exit_key_handler = quit
show()
lock.wait()
