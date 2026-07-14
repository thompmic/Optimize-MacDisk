# Optimize-MacDisk

A safe, transparent disk cleanup and analysis tool for **macOS** — built to help you *understand where your space actually went* before you delete anything.

It's built around a simple truth most "cleaner" apps ignore: on a nearly-full drive, cache junk is usually a rounding error. The real space is sitting in a handful of large files and folders you forgot about. So this tool measures first, cleans the safe stuff, and helps you find and remove the big stuff yourself — with confirmations and a Trash safety net.

## Why this exists

This came out of a real cleanup of a 113 GB MacBook Air that was down to 11 GB free. A generic cache clean recovered only a couple of GB. The real culprit turned out to be a single 10 GB app sandbox folder buried in `~/Library/Application Support`. Clearing that plus caches nearly **doubled** the free space, to 25 GB.

The lesson baked into this script: **diagnose before you delete.**

## The methodology

The tool follows the same steps that actually worked, in order:

1. **Measure.** How much is free vs. total — so you know your target.
2. **Clean the safe junk.** User caches, logs, and the Trash. Always safe, rebuildable.
3. **Analyze.** List the biggest folders and largest files. **Read-only** — deletes nothing. This is how you find the real culprits.
4. **Remove the big stuff, deliberately.** Delete specific folders you identify, with a size preview, a typed confirmation, and a move to the Trash where possible.

## Features

| Menu option | What it does |
|---|---|
| Show free space | `df -h /`, plus a note about macOS Purgeable space (read-only) |
| Clean junk | Clears `~/Library/Caches`, `~/Library/Logs`, and empties the Trash (after typed `YES`) |
| Analyze disk | Biggest folders in `$HOME`, common Mac space hogs, and largest files (read-only) |
| Delete a folder | Sends a folder you specify to the Trash, after a size preview and typed `YES` |

## Requirements

- macOS (Apple silicon or Intel)
- The built-in `bash`/`zsh` shell and standard tools (`du`, `df`, `find`, `osascript`) — nothing to install

## Usage

1. Download `Optimize-MacDisk.sh`.
2. Open Terminal and run:
   ```bash
   cd ~/Downloads
   chmod +x Optimize-MacDisk.sh
   ./Optimize-MacDisk.sh
   ```
3. The first time it moves something to the Trash, macOS may ask Terminal for permission to control Finder — click OK.
4. A typical first run: **1** (measure) → **3** (analyze) → **2** (clean) → **4** (delete what you found).

## Where space hides on a Mac

The analyzer flags these specifically:

- **Xcode** — `DerivedData`, `iOS DeviceSupport`, and `CoreSimulator` device images can total 20–80 GB. Safe to delete; Xcode rebuilds them.
- **Electron/app sandboxes** — some apps keep large local VM/sandbox bundles under `~/Library/Application Support/<App>`. These are regenerable; deleting them (with the app quit) reclaims space and the app rebuilds what it needs.
- **Old iOS backups** — `~/Library/Application Support/MobileSync/Backup`, often tens of GB.
- **Docker** — one big `Docker.raw` image; reclaim with `docker system prune -a` rather than deleting the file.
- **Browser caches, Downloads, Photos library, and `node_modules`.**

> **Purgeable space:** on macOS, part of "used" space is APFS snapshots and caches the system reclaims automatically. Finder's free number can differ from `df`. The built-in **System Settings → General → Storage** gives the fullest picture.

## Safety notes

- Destructive actions require typing a confirmation word; nothing dangerous happens silently.
- Folder deletion goes to the **Trash** (recoverable until you empty it).
- Junk cleanup only clears the **contents** of cache/log locations — never Documents, Desktop, Downloads, or apps.
- Quit an app before deleting its data, and read the analyzer output before removing anything.

## Worked example

On the drive this was built from — a 113 GB MacBook Air, from 11 GB free to 25 GB free:

| Step | Action | Recovered |
|---|---|---|
| Remove app sandbox | regenerable VM/sandbox bundle | ~10 GB |
| Clean junk | caches, logs, Trash | ~3 GB |

The cache clean alone would have been a disappointment. The analysis is what made the difference.

## See also

A Windows counterpart with the same design lives in a separate repo: **Optimize-WindowsDisk**.

## License

MIT — free to use, modify, and share. Provided as-is, with no warranty. You are responsible for what you delete on your own machine; when in doubt, run the analyzer and read before you remove.
