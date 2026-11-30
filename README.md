# symbian-dev-kit

Teach an AI coding agent (Claude Code, Codex, Cursor, ...) to build **Symbian S60 3rd Edition** apps
(Nokia N79, N82, N95, E71 ...) on modern Linux. Plain-text instructions, no magic.

| File | Purpose |
|---|---|
| `AGENTS.md` / `CLAUDE.md` | what an agent does when you say "set this up" |
| `skills/symbian-dev/SKILL.md` | the knowledge: build, package, sign, UIDs, pitfalls |
| `SETUP-WITH-AI.md` | human steps, 5 minutes |
| `tools/setup-pys60-tools.sh` | private Python 2.7 + Ensymble + PyS60 runtime |
| `templates/` | build scripts for native code and PyS60 apps |
| `examples/hello-pys60/` | a complete app that builds to a .sis: `sh examples/hello-pys60/build.sh` |
| `examples/hello-native/` | native C++ GUI app skeleton (AVKON), builds to a .sis |
| `docs/WRITING-PYS60-APPS.md` | Python 2.2 rules, `appuifw` basics, debug loop, example apps |
| `docs/APP-PLATFORMS.md` | every way to build S60 3rd apps (PyS60, native, Open C, Qt, Java ME, WRT ...), compared |
| `install.sh` | install the skill into `~/.claude/skills` |

The compiler, SDKs and GnuPoc come from
[symbian-s60v3-toolchain](https://github.com/manojanasuri16/symbian-s60v3-toolchain) (fetch + setup scripts, fixes for modern Linux).

To install, run and debug apps on the phone from the PC (adb-style, Wi-Fi or USB), see [SymbioLink](https://github.com/manojanasuri16/SymbioLink).

Start with [SETUP-WITH-AI.md](SETUP-WITH-AI.md). Licence: MIT.
