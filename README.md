# Team Brokolli — HackFJFI 2026

> Our solution for **HackFJFI 2026** (FJFI ČVUT, Prague, 4–7 December 2026), a hackathon on dosimetry
> and ionizing radiation. The task will be announced at the kick-off on Friday, 4 December, 16:00.
> Until then, this repository contains only team tooling (see "Development process").

## Task

_TBD after the kick-off: which task we chose, who set it, and what the goal is._

## Approach

_TBD_

## Results

_TBD: key numbers and figures (see `results/`)._

## How to run

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
# data: see data/README.md
python scripts/run_<...>.py
```

## Repository structure

```
src/brokolli/   reusable code
scripts/        entry points that reproduce the results
notebooks/      exploration
data/           data (large files are not committed, see data/README.md)
results/        final figures and tables
coord/          team coordination notes (plan, status of each member)
docs/           hackathon information
```

<!-- B:start -->
<!-- B:end -->

## Team

| Name | Role | GitHub |
|---|---|---|
| | captain | [@EGSleger](https://github.com/EGSleger) |
| | | |

## Development process and use of AI

We are a team of two. Each of us worked with an AI coding assistant (Claude Code by Anthropic).
Commits made with its help carry a `Co-Authored-By: Claude` trailer. All design decisions,
verification of results and the final responsibility for the solution are ours.

The commits made before the kick-off contain only team tooling: collaboration rules (`CLAUDE.md`),
coordination templates (`coord/`), git hooks for the assistant (`.claude/`) and the license. They contain no solution code.

## License

MIT, as required by the HackFJFI rules (art. 8). See [LICENSE](LICENSE).
