# term

Persistent terminal sessions for AI agents, backed by an isolated
[tmux](https://github.com/tmux/tmux) server.

Agents run each shell command in a fresh process, so `cd`, env vars, an open SSH
connection, an activated venv — none of it survives between commands. `term` gives
you **named, long-lived shells** you drive command by command, like a human keeping
a terminal open. Completion and exit-code detection are marker-based, so they work
**through SSH**.

It's a single script (`scripts/term`) packaged as an [Agent Skill](https://agentskills.io).
The only runtime dependency is `tmux`.

## Install

One-liner (installs into each detected agent — Claude Code, Codex):

```sh
curl -fsSL https://raw.githubusercontent.com/mediavee/term/main/install.sh | sh
```

Add `| sh -s -- --cli` to also expose a `term` command on your `PATH` for manual use.

Or use the standard Agent Skills tooling:

```sh
gh skill install mediavee/term term --agent claude-code   # or: --agent codex
git clone https://github.com/mediavee/term ~/.claude/skills/term
```

`tmux` must be installed (`brew install tmux`, `apt install tmux`, ...).

## Usage

```
term open   <name> [command...]        create a session; optional first command (e.g. ssh host)
term run    <name> [-t SECS] <command> send a command, wait, print output + exit code (exit-coded)
term wait   <name> [-t SECS] <pattern> wait until <pattern> (regex) appears on screen
term send   <name> <text...>           type a line + Enter (prompts: passwords, y/n, REPL input)
term key    <name> <key...>            send raw tmux keys (e.g. C-c, Up, Enter, C-d)
term read   <name> [lines]             show the last N lines on screen (default 60)
term attach <name>                     attach to a session (human, needs a TTY)
term list                              list open sessions
term close  <name>                     kill a session
term reset                             kill all sessions
```

### Example: one SSH connection across many commands

```sh
term open prod ssh deploy@host        # state persists below
term run  prod 'cd /srv/app && git pull'
term run  prod 'docker compose up -d' # still in /srv/app, same connection
term close prod
```

Pair it with SSH multiplexing (`ControlMaster auto` / `ControlPersist` in
`~/.ssh/config`) for instant reconnections.

## How it works

Sessions live on a dedicated tmux server (`-L term`), isolated from any tmux you run
yourself. `run` types the command framed by unique start/end markers; the end marker
carries the exit code. Output is read back with `capture-pane` and sliced between the
markers — transparent to whatever runs in the pane, local or remote over SSH.

## Notes

- `run` expects a POSIX/bash/zsh shell and one logical command (chain with `&&`, `;`, `|`).
  For `fish` or a raw REPL/TUI, drive it with `send` + `key` + `read`.
- A command that waits for input (sudo/ssh password) won't complete a `run`; use
  `send` + `read`, or expect the timeout — the command keeps running, poll with `read`.
- A malformed command (e.g. an unbalanced quote) leaves the shell at a continuation
  prompt; recover with `term key <name> C-c` or `term reset`.
- Tune via env vars: `TERM_TIMEOUT`, `TERM_HISTORY`, `TERM_POLL`, `TERM_SOCKET`.

## License

MIT
