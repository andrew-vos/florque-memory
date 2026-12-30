---
name: florque
description: Install, migrate, query, and open Florque Memory (mem) for any project anywhere (local folders, remote SSH hosts, Rex sessions, or GitHub repositories) from mobile or desktop chat. Uses direct-disk mem tui or mem ui's implicit ephemeral auto-garbage-collected live server so every UI edit saves automatically and shuts down cleanly when closed.
---

# Florque global bootstrapper and anywhere workflow

Use this skill whenever a user asks from a mobile or desktop session (in Rex, Antigravity, Claude Code, Claude mobile, Codex, Pi, OpenCode, or Cursor) to install, set up, inspect, or open Florque Memory on any project.

## 1. Find the requested project anywhere (local, Rex hosts, or GitHub)

When the user names a project (for example "install and set up Florque for my `seamwood` game project on GitHub or via Rex, and open the UI") from any directory:

1. Check local paths first (`$PWD`, `~/Projects/<name>`, `~/code/<name>`, `~/<name>`).
2. If `rex` is installed, check connected machines with `rex hosts check --json` and inspect sessions with `rex ls --json` or `rex -S <host> ls --json` (follow `rex __internal skill --feature-session-naming=false` for exact `rex` flags). When the project lives on a Rex host, run setup and UI commands on that host.
3. If the project is on GitHub (or you are running in Claude mobile or a cloud container), locate it with `gh repo list --limit 50 --json nameWithOwner,url` or `gh search repos <name>` and clone or open that repository.

## 2. Install and migrate in one zero-dependency command

On the machine holding the repository (Linux `x86_64`, Linux `arm64`, or macOS `arm64`), run:

```sh
curl -fsSL https://raw.githubusercontent.com/andrew-vos/florque-memory/develop/packaging/install.sh | sh -s -- -y --migrate --mcp --dir "<project_dir>"
```

If `~/.local/bin/mem` is already installed on that machine, run `~/.local/bin/mem migrate "<project_dir>"`. This infers `domain.yaml` and `bridges.yaml` (recognizing Defold, Godot, Rust, Node, Python, Go, and Blood projects), imports Markdown ADRs, `GLOSSARY.md`, and code modules into `.agents/memory/shards/*.jsonl`, generates `.agents/memory/OVERVIEW.md`, and writes `.agents/skills/<slug>-memory/`, `.claude/skills/<slug>-memory`, and portable relative `.mcp.json`.

## 3. Open the UI anywhere with automatic persistence and automatic cleanup

Every review action (`Approve`, `Reject`, `Done`, and `soft` / `hard` rigidity toggle) persists directly to `.agents/memory/shards/*.jsonl` without manual copy-paste:

1. **Implicit ephemeral HTML UI (`mem ui`, local or remote SSH via Rex)**. Run `mem ui` inside the project directory. `mem ui` reuses or spawns a single per-workspace ephemeral loopback server (`$XDG_CACHE_HOME/florque-memory/<hash>.ui.json` on a free `127.0.0.1:<port>`), calls `rex open http://127.0.0.1:<port>/` inside Rex (which forwards the remote port straight to the user's phone or laptop browser) or `open` / `xdg-open` locally, and returns `0` immediately. Every tap in the browser saves straight to `.agents/memory/shards/` in real time (`Saved to disk`). When the user closes the browser tab (or taps `Done and close`), `navigator.sendBeacon('/api/bye')` triggers a 6-second refresh grace window and the ephemeral server unlinks its lease and exits `0` automatically (also backed by a 90s unconnected timeout and a 10m mobile-lock idle timeout so zero zombie processes ever remain).
2. **Plain SSH from a laptop without Rex (`mem remote-ui`)**. Run `mem remote-ui user@host --dir <remote_dir>`. The local SSH tunnel couples directly to remote `_serve-ephemeral` and exits `0` automatically on both machines 6 seconds after the browser tab closes.
3. **Direct-disk TUI anywhere (`mem tui`, `mem rex tui`, `mem tui --mobile`)**. Every action in `mem tui` writes directly to `.agents/memory/shards/*.jsonl` with zero servers at all (`a`/`A` approve, `x` reject, `d` done from Git `HEAD`, `g` toggle `soft` and `hard` rigidity, `b` impact, `/` search). Use `mem rex tui` for a side split pane in Rex, `mem tui --mobile` (`<= 48` columns) for phone terminals, or non-blocking `mem tui --render` and `mem tui --act <op>` (`approve`, `reject`, `done`, `rigidity`, `blast`, `filter`, or MCP `tui_act`) from any coding agent.
4. **Air-gapped static snapshots and GitHub mobile**. On GitHub mobile, `.agents/memory/OVERVIEW.md` renders an always-current Mermaid graph and Pending table. In air-gapped sandboxes where only a static `.html` attachment can be viewed (`mem export-ui`), tapping actions stages a `florque apply: ...` line that `mem apply "<line>"` (`apply_review_patch`) executes in one atomic write.

## 4. Zero-command anti-reskin options and conversational pivots

Whenever the user asks in plain chat for multiple options, variants, or redesigns, call `diverge_options` (`mem diverge "<user words>" -n <N>`) so `soft` decisions are masked into `anti_anchors` and every option uses a distinct orthogonal mechanism instead of 10 reskins. When they pick a new direction, call `pivot_direction` (`mem pivot "<chosen option>"`).
