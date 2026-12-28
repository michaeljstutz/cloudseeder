# Development

How to set up a checkout, run the server, and work in several worktrees at once.

## First-time setup

You need [mise](https://mise.jdx.dev) and [BindPort](https://github.com/bindport/bindport). [Paseo](https://github.com/getpaseo/paseo) is optional.

Run this once in the main checkout:

```bash
mise trust
./scripts/setup-worktree
```

- `scripts/setup-worktree` installs the pinned tools and fetches dependencies. Run it in any worktree you create without Paseo.
- In a new worktree, the script reuses the main checkout's `mise trust` approval only if `.mise.toml` is identical. If the file differs, review it and run `mise trust` yourself.
- `mise install` adds download metadata to `mise.lock`. The script discards that change unless you had already edited the file.
- Prefix Cargo commands with `mise exec --` if your shell does not activate mise. Without it you may get a different Rust version from the one CI uses.

## Run the server

```bash
bindport run server
bindport open server --print
```

The first command builds and starts the server on a port that BindPort assigns. The second prints its address. Each worktree gets its own port and keeps it across restarts.

The dev server reads `dev/cloudseeder.toml`, which sets the prefix to `dev` and serves `examples/templates`. Open `/dev/example/` on the printed address to see the example template.

Without BindPort, `cargo run` still works. It listens on `127.0.0.1:8080`, so only one copy can run at a time.

## Paseo worktrees

`paseo.json` configures new worktrees. Setup runs `scripts/setup-worktree`. These scripts are available in each workspace:

| Script | What it does |
|---|---|
| `server` | Runs the dev server on the workspace's BindPort port |
| `check` | Runs the format, Clippy, actionlint and test steps |
| `coverage` | Runs the tests with the 90% line coverage gate |

Paseo reads the setup commands from the branch a worktree starts from, so changes to them apply to new worktrees after they merge.

`scripts/bindport-port` connects the two tools. Paseo runs it to choose a service port, and it returns the port BindPort has reserved for that worktree.

## Build output

Each worktree has its own `target` directory, which can reach several gigabytes. Do not point worktrees at a shared `CARGO_TARGET_DIR`: builds would wait on each other and overwrite the same binary. Archiving a Paseo worktree deletes its build output.

## Troubleshooting

| Problem | What to do |
|---|---|
| `Config files ... are not trusted` | Review `.mise.toml`, then run `mise trust` in that checkout |
| `Tool not installed for shim: cargo` | Run `./scripts/setup-worktree` |
| The server has no port or the wrong one | Run `bindport doctor` and `bindport status` in that worktree |
| `stale` entries in `bindport status` | Expected after Paseo stops a server. The next start reuses the port. To remove leftover entries, preview with `bindport clean --stale --dry-run` first, because it covers every project on the machine |
