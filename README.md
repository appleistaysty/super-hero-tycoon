# Superhero Tycoon — Rojo starter kit

Drop these files into the root of the game repo. Layout matches the
structure doc (Superhero Tycoon — Game Structure).

## What's here

```
default.project.json     the map: which folder becomes which service
src/server/              ServerScriptService (services + Plot class)
src/client/              StarterPlayerScripts (controllers)
src/shared/              ReplicatedStorage (config, remotes, utils)
src/gui/                 StarterGui (placeholder — HUD is built in code)
```

The .lua files are stubs with the rules written in as comments. They run
without errors and print a boot message, but the game logic is TODO —
that's phase 1 work.

## Setup (once)

1. Clone the repo to your PC.
2. Put these files in the repo root (default.project.json sits next to
   the src folder, not inside it).
3. Get the Rojo program: download `rojo.exe` from the Rojo GitHub
   releases page (github.com/rojo-rbx/rojo → Releases → the Windows
   zip). Easiest: drop rojo.exe in the repo folder.
4. Commit + push so everyone has the same files.

## Every work session

1. Open a terminal in the repo folder (PyCharm's terminal tab is fine).
2. Run: `.\rojo.exe serve`  (or `rojo serve` if it's on your PATH)
   Leave it running.
3. Open Roblox Studio (any baseplate), open the Rojo plugin, click
   **Connect**. The folders appear in the Explorer:
   ServerScriptService, ReplicatedStorage, StarterPlayerScripts,
   StarterGui.
4. Edit files on disk → they sync into Studio live. Press Play to test.
5. Done for the day: commit + push in the terminal
   (`git add .` → `git commit -m "..."` → `git push`).

## Rules

- Build in the FILES, not in Studio. Rojo overwrites synced instances
  in Studio with what's on disk.
- The .rbxl place file is not in the repo. Everyone opens their own
  baseplate and connects.
- If Connect fails: check `rojo serve` is still running and the project
  file is in the folder you ran it from. 9 times out of 10 it's one of
  those two.
