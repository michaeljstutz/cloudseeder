# Workflow

How work is split into workspaces, branches and pull requests so that several changes can move at once.

## One workspace, one branch, one pull request

- Give each change its own worktree and branch, started from `origin/main`.
- Keep the main checkout on `main`. Use it for planning, triage and creating worktrees, not for edits.
- Write down the purpose of the change in one sentence before starting. If the sentence needs an "and", consider two pull requests.
- Name branches `<type>/<area>-<short-description>`, for example `feat/templates-default-values`. Types are `feat`, `fix`, `docs`, `test`, `build`, `ci` and `deps`.

With Paseo:

```bash
paseo workspace create --isolation worktree --mode branch-off \
  --new-branch feat/templates-default-values --base origin/main
```

With Git alone:

```bash
git fetch origin
git worktree add -b feat/templates-default-values ../cloudseeder-default-values origin/main
```

## When you find something else

| What you found | What to do |
|---|---|
| An unrelated bug or cleanup | Open an issue or start another workspace. Leave it out of this branch. |
| A problem that blocks this change | Fix it in its own pull request, merge that, then update this branch from `main`. |
| A failing check this change did not cause | Treat it as a blocking problem. Do not copy the same fix into several pull requests. |
| The change is larger than expected | Split it. Merge the part that stands alone first. |

Bot pull requests follow the same rule. A Dependabot branch should contain only the dependency update and the changes needed to make that update work.

## What can run in parallel

Changes in different areas rarely conflict:

| Area | Main files |
|---|---|
| Configuration | `src/config.rs` |
| Templates | `src/templates.rs`, `tests/templates.rs`, `examples/` |
| Routes and server | `src/lib.rs`, `tests/health.rs` |
| Command line | `src/main.rs`, `tests/cli.rs` |
| CI and releases | `.github/workflows/`, `Dockerfile` |

Some files are shared by many changes. Keep one open pull request at a time for each of these:

- `Cargo.toml` and `Cargo.lock`
- `.mise.toml`, `mise.lock` and the mise version pinned in `ci.yml` and `release.yml`

`README.md` is also shared. Edit only the section that your change affects.

Builds compete for CPU and disk. Around three workspaces building at once is a reasonable limit on a 4-core machine.

## Finish

1. Run the format, lint and test commands listed in the README.
2. Open the pull request as a draft. Say what changed, how it was tested, and what was left out.
3. After it merges, delete the branch and archive the workspace, or run `git worktree remove`.
