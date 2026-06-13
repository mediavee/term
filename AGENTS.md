# term

Persistent terminal sessions backed by an isolated tmux server. Each session is a
long-lived shell whose state (cwd, env, sudo, an open SSH connection, a REPL) survives
between commands — unlike one-shot shells. Completion and exit-code detection work
through SSH.

Requires `tmux`. The `term` CLI must be on PATH.

## Commands

- `term open <name> [command...]` — start a session; optional first command (e.g. `ssh host`)
- `term run <name> [-t SECS] <command>` — send a command, wait, print output + `--- exit: N ---`
- `term send <name> <text...>` — type a line + Enter (prompts, passwords, REPL input)
- `term key <name> <key...>` — raw tmux keys (C-c, Up, Enter, C-d)
- `term read <name> [lines]` — show the last N lines on screen
- `term list` / `term close <name>` / `term reset`

## Example

```
term open prod ssh deploy@host
term run  prod 'cd /srv/app && git pull'
term run  prod 'docker compose up -d'
term close prod
```

## Rules

- `run` expects a POSIX shell and one logical command (chain with `&&`, `;`, `|`).
- A command that waits for input won't complete a `run`; use `send` + `read`, or expect a timeout.
- If `run` times out, the command keeps running — poll with `read`, don't re-send it.
