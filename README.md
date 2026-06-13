# term

Persistent terminal sessions for AI agents and scripts, backed by an isolated
[tmux](https://github.com/tmux/tmux) server.

Most agents run each shell command in a fresh process, so `cd`, environment
variables, an open SSH connection, an activated virtualenv, a `sudo` session — none
of it survives between commands. `term` gives you **named, long-lived shells** you
can open once and drive command by command, like a human keeping a terminal open.
Completion and exit-code detection are marker-based, so they work **through SSH**.

It's a single ~150-line script. The only runtime dependency is `tmux`.

## Install

```sh
git clone https://github.com/mediavee/term.git
cd term
./install.sh
```

This symlinks `term` into `~/.local/bin` and the Claude Code skill into
`~/.claude/skills`. Make sure `~/.local/bin` is on your `PATH`. Or just copy the
`term` script anywhere on your `PATH`.

`tmux` must be installed (`brew install tmux`, `apt install tmux`, ...).

## Usage

```
term open  <name> [command...]        create a session; optional first command (e.g. ssh host)
term run   <name> [-t SECS] <command> send a command, wait, print its output + exit code
term send  <name> <text...>           type a line + Enter (prompts: passwords, y/n, REPL input)
term key   <name> <key...>            send raw tmux keys (e.g. C-c, Up, Enter, C-d)
term read  <name> [lines]             show the last N lines on screen (default 60)
term list                             list open sessions
term close <name>                     kill a session
term reset                            kill all sessions
```

### Example: a single SSH connection across many commands

```sh
term open prod ssh deploy@host        # opens the connection (state persists below)
term run  prod 'cd /srv/app && git pull'
term run  prod 'docker compose up -d' # still in /srv/app, same connection
term run  prod -t 600 './deploy.sh'   # longer timeout for slow commands
term close prod
```

Pair it with SSH connection multiplexing (`ControlMaster auto` / `ControlPersist`
in `~/.ssh/config`) for instant reconnections.

## Agent integration

- **Any agent** (Codex, Cursor, Copilot, Gemini CLI, Aider, ...): [`AGENTS.md`](AGENTS.md)
  documents the CLI in the cross-tool standard format.
- **Claude Code**: [`skill/SKILL.md`](skill/SKILL.md) is auto-installed and triggers
  whenever a task needs a persistent terminal.

## How it works

Sessions live on a dedicated tmux server (`-L term`), isolated from any tmux you run
yourself. `run` types `<command>` framed by unique start/end markers; the end marker
carries the command's exit code. The output is read back with `capture-pane` and
sliced between the markers. Because the markers are just text the shell prints, the
mechanism is transparent to whatever runs in the pane — a local shell or a remote one
over SSH.

## Notes

- `run` expects a POSIX/bash/zsh shell and one logical command (chain with `&&`, `;`, `|`).
  For `fish` or a raw REPL/TUI, drive it with `send` + `key` + `read`.
- A command that waits for input (sudo/ssh password) won't complete a `run`; use
  `send` + `read`, or expect the timeout. The command keeps running — poll with `read`.
- Tune via env vars: `TERM_TIMEOUT`, `TERM_HISTORY`, `TERM_POLL`, `TERM_SOCKET`.

## License

MIT
