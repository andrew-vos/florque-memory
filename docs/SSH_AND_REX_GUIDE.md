# Remote SSH, mobile, and Rex workflow guide

Florque Memory (`mem`) is a single static native binary compiled from Blood (`v0.0.26`) with zero runtime dependencies. Every action works symmetrically across `mem tui` and the HTML visual map, across every AI harness (Claude Code, Claude mobile, Codex, Antigravity, Pi, OpenCode, and Cursor), and across local machines, remote Linux (`x86_64` and `arm64`) SSH hosts, Rex sessions, and GitHub repositories.

## Transparent live persistence and automatic server garbage collection

When you open the HTML UI (`mem ui` or `mem remote-ui`), you never manage ports, run `mem serve` by hand, copy-paste changes, or hunt down background processes:

1. **Direct real-time saving to `.agents/memory/shards/`**. Running `mem ui` checks a single-instance per-workspace lease (`$XDG_CACHE_HOME/florque-memory/<workspace-xxh64>.ui.json`), picks a free loopback port (`127.0.0.1:<port>`), starts a detached `_serve-ephemeral` worker in milliseconds, opens the browser (`rex open http://127.0.0.1:<port>/` inside Rex so remote SSH ports tunnel straight to your phone or laptop browser, or `open` / `xdg-open` locally), and returns control to your terminal or agent immediately. Every tap on `Approve`, `Discard`, `Done`, or `Lock as hard` writes straight to `.agents/memory/shards/*.jsonl` (`Saved to disk` indicator in the top bar).
2. **Four automatic shutdown triggers (zero zombie servers)**.
   - Closing the browser tab fires `navigator.sendBeacon('/api/bye')`. After a 6-second grace window (allowing `Cmd+R` page reloads to reconnect cleanly), `_serve-ephemeral` flushes disk state, unlinks `.ui.json`, and exits `0`.
   - Tapping **Done and close** in the top bar (or running `mem ui --stop`) sends `POST /api/shutdown`, unlinks `.ui.json`, and exits `0` immediately.
   - If spawned and no browser connects within 90 seconds, `_serve-ephemeral` unlinks `.ui.json` and exits `0`.
   - Every open tab sends a 15-second `/api/heartbeat` (and refreshes on `visibilitychange`). If a phone screen locks and iOS freezes Safari without sending `pagehide`, missed heartbeats and the 10-minute idle timer unlink `.ui.json` and exit `0` automatically.
3. **Coupled local and remote cleanup over plain SSH (`mem remote-ui`)**. When you run `mem remote-ui user@host --dir /srv/my-project` from a laptop without Rex, the SSH `-L` tunnel couples directly to remote `_serve-ephemeral`. Closing your local browser tab stops remote `_serve-ephemeral` after 6 seconds and exits the local `ssh` tunnel process automatically, leaving zero leftover processes on either machine.
4. **Zero-server direct-disk `mem tui` and air-gapped fallback**. In `mem tui` (interactive TTY, `mem rex tui`, `mem tui --mobile`, or agent `mem tui --act`), every mutation writes straight to `.agents/memory/shards/*.jsonl` with zero servers at all. And if you ever open a static `file://` snapshot exported via `mem export-ui` in an air-gapped sandbox where `/api/ping` is unreachable, `ui/studio.html` automatically stages a 1-line `florque apply:` token that `mem apply` commits in one step.

## Mobile workflow (Rex on iPhone, Claude mobile, and GitHub mobile)

1. **Ask in plain chat from anywhere**. Installing `mem` once (`install.sh` or `mem install-global`) places the global bootstrapper skill at `~/.agents/skills/florque/SKILL.md` and `~/.claude/skills/florque`. From any folder on your phone or laptop, say:
   > "Install and set up Florque for my `seamwood` game project (either in GitHub or on any machine reachable by Rex), and open the UI so I can review it."
   Your agent locates `seamwood` locally, across connected `rex` hosts (`rex hosts check --json`), or on GitHub (`gh repo list`), runs `install.sh -y --migrate --mcp --dir <repo>`, and opens the UI.
2. **Thumb-friendly iPhone ergonomics (`360px` to `430px`)**.
   - On phone screens, `ui/studio.html` provides 44px touch targets, two-finger pinch zoom, one-finger pan, and an `All | Goals | Tasks | Proof | System` column pill bar that frames each column at full readable card width without squinting.
   - Inside Rex on iPhone, `mem ui` tunnels the ephemeral live-saving server via `rex open http://127.0.0.1:<port>/` so every tap saves straight to disk and the server shuts down 6 seconds after you close the tab.
   - On GitHub mobile, every write updates `.agents/memory/OVERVIEW.md` with a rendered Mermaid `flowchart LR` and Pending Review table; in mobile terminals or chat bubbles, `mem tui --mobile` renders a crisp `<= 48`-column stack.

## When to stay in chat vs open `mem tui` vs open `mem ui`

1. **90% of daily work stays invisible in chat**. Your agent runs one `mem brief "<topic>"` lookup (`<350` tokens), calls `diverge_options` automatically when you ask for multiple options so you never get 10 reskins, calls `pivot_direction` when you switch directions, and runs `mem done <id> --head` when commits land.
2. **9% happens in `mem tui` (`mem rex tui` or `mem tui --mobile`)**. Watch cards update live every 250 ms alongside your coding agent over SSH and approve, reject, complete, or toggle `soft` and `hard` rigidity directly on disk with zero servers.
3. **1% uses `mem ui` (or `mem remote-ui`)**. Open the browser map for 50+ card visual exploration, mobile touch review, or visual template editing, with automatic real-time saving and 6-second auto-shutdown on tab close.

## Step 1: Install on a remote SSH host in one command

Open a terminal or Rex pane on the remote machine (`Linux x86_64`, `Linux arm64`, or `macOS arm64`) and run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

Or push Florque to a remote SSH host directly from your local Mac:

```sh
mem push-ssh user@host --dir /srv/my-project --migrate
```

The installer verifies `mem-linux-x86_64`, `mem-linux-arm64`, or `mem-macos-arm64` against `checksums.txt`, links `~/.local/bin/mem`, installs the global `~/.agents/skills/florque` and `~/.claude/skills/florque` skill, migrates the target repository, and prints `export PATH="$HOME/.local/bin:$PATH"` guidance if `~/.local/bin` is missing on bare Linux SSH shells.

## Step 2: Universal harness pickup and cross-OS self-healing

| Harness | Mobile / SSH / Desktop surface | How it discovers Florque |
|---|---|---|
| Claude Code & Claude mobile | Terminal TUI over SSH, Remote Control, GitHub cloud | Global `~/.claude/skills/florque`, repo `.claude/skills/<slug>-memory`, `.mcp.json`, and `.agents/memory/OVERVIEW.md` |
| Google Antigravity (AGY) | Rex mobile / CLI over SSH & Desktop workspace | Global `~/.agents/skills/florque`, repo `.agents/skills/<slug>-memory/SKILL.md`, and `.mcp.json` |
| Codex, Pi, OpenCode | Mobile / SSH TUI & cloud sandboxes | Global `~/.agents/skills/florque` and repo `.agents/skills/<slug>-memory/SKILL.md` + `./.agents/skills/<slug>-memory/scripts/mem` |
| Cursor | Desktop Remote-SSH & local workspace | Global `~/.agents/skills/florque`, repo `.agents/skills/<slug>-memory/SKILL.md`, and `.mcp.json` |

Whenever a repository moves between macOS (`arm64`) and Linux (`x86_64` or `arm64`), `./.agents/skills/<slug>-memory/scripts/mem` checks `uname -sm` and auto-downloads and SHA-256-verifies the matching static binary on first call.

## Step 3: Full action parity across `mem tui` and `mem ui`

```sh
# 1. Live TUI split pane in Rex, full terminal over SSH, or 46-col phone view (0 servers, direct shard writes)
mem rex tui
mem tui
mem tui --mobile
# Interactive keys & mouse: h/j/k/l move | b impact | a/A approve | x reject | d done(HEAD) | g soft/hard | / filter | q quit

# 2. Non-blocking agent TUI actions (works identically across Claude Code, Codex, AGY, Pi, OpenCode, Cursor)
mem tui --render --width 110
mem tui --act approve:wi-prop-retry
mem tui --act reject:wi-obsolete
mem tui --act rigidity:dec-ui-sheet:hard
mem tui --act done:wi-webhook-dedup

# 3. Implicit ephemeral live-saving HTML map (auto-shuts down 6s after tab close, or via Done and close / --stop)
mem ui
mem remote-ui user@host --dir /srv/my-project
mem ui --stop

# 4. Air-gapped static HTML export & 1-line batch apply (only needed when no host machine is reachable)
ssh user@host "cd /srv/my-project && ~/.local/bin/mem export-ui --stdout" > map.html
mem apply "florque apply: approve wi-prop-retry; rigidity dec-ui-sheet=hard; done wi-webhook-dedup=commit:HEAD"
```
