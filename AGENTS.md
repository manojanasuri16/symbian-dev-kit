# Symbian S60 dev kit: instructions for AI coding agents

Goal: let the user build Symbian S60 3rd Edition apps (Nokia N79/N82/N95 ...) on Linux.
The knowledge is in `skills/symbian-dev/SKILL.md`: read it first and follow it.

When the user says "set this up":
1. Check what exists (`ls ../symbian-s60v3-toolchain`, `which unshield`). Do not redo finished steps.
2. Clone `https://github.com/manojanasuri16/symbian-s60v3-toolchain` next to this repo, install its host packages, run `sh fetch.sh && sh setup.sh`.
3. Run `sh tools/setup-pys60-tools.sh` for Python-for-S60 apps.
4. Verify by building `../symbian-s60v3-toolchain/examples/hellopyd`, then say what works.
5. Build `examples/hello-pys60/build.sh` to verify the packaging chain. New Python apps: copy that folder. New native C++ apps: copy `examples/hello-native/` (its README lists the 4 places the UID lives).
6. Optional: `sh install.sh` installs the skill for Claude Code.

Rules: ask before installing system packages with sudo; everything else stays inside the repo folders.
Never commit certificates/keys. Never hard-code absolute home paths into scripts.
Check UID uniqueness before assigning one (see the skill). Templates are in `templates/`, app-writing help in `docs/WRITING-PYS60-APPS.md`.
