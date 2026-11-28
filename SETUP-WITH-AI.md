# Set up with an AI agent (5 minutes of your time)

1. Install an agent, e.g. [Claude Code](https://claude.com/claude-code) (Codex, Cursor, Gemini CLI work too: they read `AGENTS.md`).
2. Clone this repo and start the agent inside it:
   ```sh
   git clone https://github.com/manojanasuri16/symbian-dev-kit && cd symbian-dev-kit
   claude        # or your agent
   ```
3. Tell it: **"Set up the Symbian toolchain for me and build the hello example."**
   It will clone the toolchain repo, download the SDKs (~900 MB, mostly from archive.org), build everything and verify.
4. Optional, Claude Code: `sh install.sh` so the skill works from any folder.

Then ask for apps: "make a PyS60 app that ...", "build my .pyd for N79 and N82", "package and sign it".

## You also need
- Linux x86_64 with sudo for a few packages (the agent will list them).
- A Symbian phone, **unlocked** (Open4All) for self-signed apps with broad capabilities. See the toolchain README and the guides on RetroArchive.
- Nokia's SDK is proprietary: the toolchain downloads it from archive.org and does not re-host it.
