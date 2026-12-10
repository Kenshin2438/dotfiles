# AGENTS.md

Personal dotfiles repo (Linux/macOS/WSL/Windows), symlinked into place via `just` recipes (see `README.md`).

## Commit convention

Use [Conventional Commits](https://www.conventionalcommits.org/) with the affected app/area as scope:

## Documentation constraints

- Limit changes to `docs/` and `README.md`, including creation and deletion, to the exact edits explicitly requested by the user.
- If you find other errors, stale content, or broken links, finish the current task first. Then consolidate the findings into one report naming each file, problem, and proposed edit; wait for explicit approval before editing.
- Store proactively created long-lived notes, such as research, test results, and review material, under `temp/`.
- Ensure `temp/.gitignore` contains exactly `*` on a single line so Git ignores everything in that directory.

## Code style

- Use descriptive names. Avoid short or unclear abbreviations unless they are conventional.
- Split code by responsibility and keep local helper layers shallow.
- Prefer early returns over deep nesting; give each block one responsibility.

## Comments

- Code must be self-explanatory.
- Keep only necessary comments. Explain WHY, not WHAT.
- Comments are maintained with the code.

## Post-coding report

- For executable code, explain the main execution path from the entry point through the modified code, including relevant callers and callees.
- For declarative configuration, explain the load or dependency path and the affected runtime behavior.
- Include a D2 source diagram when the execution or dependency path benefits from visualization, using ELK for layout.