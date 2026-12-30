# Remote SSH and Rex workflow guide

Florque Memory (`mem`) is a single static native binary compiled from Blood (`v0.0.26`) with zero runtime dependencies. That makes remote Linux (`x86_64` and `arm64`) and macOS SSH hosts work identically to your local laptop, whether you drive your work inside Rex (`rex`), a plain SSH terminal, or a Desktop Remote-SSH editor.

## When to stay in chat vs open `mem tui` vs open the HTML map

You do not need a visual window open all day to get full value from Florque:

1. **90% of daily work stays invisible in chat**: Your coding agent runs one `mem brief "<topic>"` lookup (`<350` tokens) before planning changes, saves uncertain ideas as `proposed` drafts, and runs `mem done <id> --head` when commits land.
2. **9% happens in a live `mem tui` split pane inside Rex over SSH**: Open `mem rex tui` (or `mem tui`) beside Claude Code, Codex, Antigravity, Pi, or OpenCode to watch cards update live every 250 ms and approve pending items with one keypress (`a`) or mouse click without leaving your terminal.
3. **1% uses the HTML map (`mem remote-ui`, `mem rex ui`, or `mem export-ui --stdout`)**: Open the browser canvas when panning across 50+ cards during system design, editing custom domain schemas visually, or attaching a standalone `.html` snapshot to a pull request.

## Step 1: Install on a remote SSH host in one command

Open a terminal or Rex pane on the remote machine (`Linux x86_64`, `Linux arm64`, or `macOS arm64`) and run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh
```

To install the binary, run brownfield migration on the current repository, and generate `.mcp.json` in one step:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp
```

Or push Florque to a remote SSH host directly from your local Mac without logging in first:

```sh
mem push-ssh user@host --dir /srv/my-project --migrate
```

What the installer puts on disk:
1. Downloads the matching static release binary (`mem-linux-x86_64`, `mem-linux-arm64`, or `mem-macos-arm64`) from `https://github.com/andrew-vos/florque-memory/releases/latest/download/`, verifies its SHA-256 checksum against `checksums.txt`, and smoke-tests `mem --version` before promoting symlinks.
2. Stores versioned binaries under `~/.local/share/memory-engine/bin/<version>/mem` and links `~/.local/bin/mem`.
3. Checks whether `~/.local/bin` is on `$PATH`. On bare Ubuntu or Debian SSH boxes where `~/.local/bin` is missing from non-interactive shells, add it once:

```sh
export PATH="$HOME/.local/bin:$PATH"
printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> ~/.profile
```

## Step 2: Automatic pickup by every AI harness (TUI and Desktop Remote-SSH)

Running `mem install -y` or `mem migrate .` inside a repository writes three relative, Git-portable integration points so every coding agent on that machine picks up Florque immediately:

| Harness | Mode over SSH | How it discovers Florque |
|---|---|---|
| Claude Code | Terminal TUI over SSH & IDE extension | Reads `.claude/skills/<slug>-memory` (relative symlink to `../../.agents/skills/<slug>-memory`) and `.mcp.json` (`florque-memory` stdio MCP) |
| Codex, Pi, OpenCode | Terminal TUI over SSH | Reads canonical `.agents/skills/<slug>-memory/SKILL.md` and executes `./.agents/skills/<slug>-memory/scripts/mem` |
| Google Antigravity | CLI / TUI over SSH & Desktop workspace | Reads `.agents/skills/<slug>-memory/SKILL.md` and `.mcp.json` (or `.agents/plugins/florque-memory/`) |
| Cursor | Desktop Remote-SSH & local workspace | Reads `.agents/skills/<slug>-memory/SKILL.md` and project `.mcp.json` on the remote host |

### Cross-OS binary self-healing across macOS and Linux

`.mcp.json` and `SKILL.md` both invoke the relative POSIX launcher `./.agents/skills/<slug>-memory/scripts/mem` instead of hardcoding `/Users/...` or `/home/...`. Whenever a repository initialized on macOS (`arm64`) is cloned or synced onto a Linux (`x86_64` or `arm64`) SSH machine, `scripts/mem` checks `uname -sm` on first call and automatically downloads and SHA-256-verifies the matching `mem-<os>-<arch>` binary into `~/.local/share/memory-engine/bin/`.

## Step 3: One-command brownfield onboarding (`mem migrate .`)

Inside any existing project folder over SSH, run:

```sh
cd /srv/my-project
mem migrate .
```

`mem migrate .` handles both documentation-heavy repositories and code-only repositories:
1. Infers a tailored `domain.yaml` and `bridges.yaml` (`mem infer-domain --apply`) from repository markers such as `Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`, `package.blood`, `game.project`, or `project.godot`.
2. Imports existing Markdown architecture docs (`GLOSSARY.md`, `docs/adr/*.md`, `DESIGN.md`, `ARCHITECTURE.md`, `PLAN.md`, `CLAUDE.md`, `AGENTS.md`), turning `[label](./path.md)` and `[[WikiLink]]` references into typed graph edges and recording `doc_sha256` hashes so `mem brief` and `mem doctor` flag `stale_docs` whenever a Markdown file drifts on disk.
3. Discovers code packages and modules (`src/*/`, `crates/*/`, `cmd/*/`, workspace manifests) and seeds clean `Component` cards even when a repository has zero `.md` documentation files, giving you an actionable map on minute one.

All graph records live as plain text in `.agents/memory/shards/*.jsonl`, while the derived binary search and TUI session caches live outside the repository in `$XDG_CACHE_HOME/florque-memory/` (or `~/Library/Caches/florque-memory/`).

## Step 4: Live Truecolor TUI inside Rex (`mem rex tui` and `mem tui`)

### Open a live side-by-side HUD split pane in Rex

While working in a Rex terminal pane (`$REX_BLOCK`) next to Claude Code, Codex, Antigravity, Pi, or OpenCode, pop open the live Florque TUI right beside your agent without losing focus:

```sh
mem rex tui
```

Under the hood, `mem rex tui` runs the verified `rex` split command in your active session:

```sh
rex split -b "$REX_BLOCK" --split=right --ratio 42 --label "Florque TUI" --focus=false -c "$PWD" -- mem tui
```

If you prefer a full-width Rex tab (`window`) instead of a side split:

```sh
rex window new "Florque TUI" -c "$PWD" -- mem tui
```

From your local Mac, you can also open `mem tui` on a named remote Rex host (`rex hosts`):

```sh
rex -S devbox window new "Florque TUI" -- sh -c 'cd -- "$HOME/code/my-project" && exec ~/.local/bin/mem tui'
```

### What `mem tui` gives you over SSH

1. **24-bit Truecolor obsidian theme with clean fallback**: Renders `#0b0d12` slate cards, active `┏━━━┓` selection borders, status glyphs (`●` active, `◐` pending, `◆` system, `❖` decision, `▲` risk), relationship tags (`─targets─▶`), and a bottom split inspector and impact tree in Rex, Ghostty, Kitty, WezTerm, and iTerm2, with DEC Mode 2026 (`\x1b[?2026h`) zero-flicker synchronized frame updates and automatic monochrome fallback when `NO_COLOR` or `--plain` is set.
2. **Responsive narrow-split layout**: At `>= 108` terminal columns, `mem tui` renders all four rounded `╭───╮` swimlanes (`1 Goals`, `2 Tasks`, `3 Proof`, `4 System & ADRs`) side by side. Below `108` columns (such as a 40% Rex side split), it switches automatically to Focused Column Tabs + Card List + Detail Pane so box borders never wrap.
3. **SGR mouse + vim keyboard controls over SSH**: Click any card to inspect it, scroll with your trackpad or mouse wheel, click top filter or impact pills, and click `[Approve]` or `[Done HEAD]` directly in the terminal, or use keys: `h/j/k/l` or arrows to move, `b` to toggle downstream impact, `a` to approve selected, `A` to approve all pending, `d` to mark a task done from Git `HEAD`, `/` to filter, `1-3` to switch views, `r` to reload, and `q` to quit.
4. **Live 250 ms file-watch sync**: `mem tui` polls shard `(mtime_ns, size)` fingerprints every ~250 ms using non-blocking TTY reads, so the split pane updates automatically the instant your coding agent writes a draft or completes a task.
5. **Non-blocking agent mode**: When invoked from an AI agent tool call (`!isatty`, `--render`, `--act`, or MCP `rex_open_tui` / `tui_render` / `tui_act`), `mem tui` defaults to token-clean `--plain` output (pass `--ansi` for color), updates session state in `$XDG_CACHE_HOME/florque-memory/*.tui.json`, prints the board, and exits `0` in ~3 ms.

## Step 5: Open the HTML visual map from a remote SSH machine

When you want the full browser canvas (`Memory map`, inline `Pending review` drawer, visual `Templates` schema editor, or `Setup`) for a repository living on a remote SSH box, pick whichever path fits your setup:

### Path A: Inside a Rex SSH session (`mem rex ui` and `rex open`)

`rex open` opens URLs and remote files directly on your local Rex desktop client, automatically forwarding `localhost` ports across the Rex connection:

```sh
# Option 1: Live HTTP + SSE map forwarded automatically to your local browser
mem rex ui
# (or start `mem serve --port 8420` in a background tab and run: rex open http://127.0.0.1:8420/)

# Option 2: Zero-server static snapshot downloaded to your Mac and opened locally
mem export-ui --out /tmp/florque-map.html && rex open /tmp/florque-map.html
```

### Path B: From your local Mac over plain SSH (`mem remote-ui`)

If you are not running a Rex server on the remote machine, run one command on your local Mac:

```sh
mem remote-ui user@host --dir /srv/my-project --port 8420
```

`mem remote-ui` opens an SSH `-L 8420:127.0.0.1:<remote_port>` tunnel running remote `mem serve`, waits for `/api/graph` readiness, and opens `http://127.0.0.1:8420/` in your local browser.

### Path C: Rex port forwarding from outside (`rex forward open`)

If `mem serve --port 8420` is already running inside a pane on a Rex host labeled `devbox`:

```sh
rex -S devbox forward open 8420
```

### Path D: Zero-port, zero-tunnel static HTML pipe over SSH (`export-ui --stdout`)

On locked-down jump hosts or firewalled containers where TCP port forwarding is disabled, stream a self-contained `142 KB` HTML snapshot straight over `ssh` standard output:

```sh
ssh user@host "cd /srv/my-project && ~/.local/bin/mem export-ui --stdout" > map.html && open map.html
```
