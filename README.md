# ai-workflow

My personal collection of Claude Code skills.

## Skills

| Skill | What it does |
| --- | --- |
| `grill-me` | Relentless interview that stress-tests a plan or design. Thin entry point; the logic lives in `grilling`. |
| `grilling` | The interview itself: builds a design tree and asks the open frontier of questions each round, with a recommended answer for each. |
| `code-review` | Two-axis review of the diff since a fixed point: Standards (repo coding standards) and Spec (originating issue), run as parallel sub-agents. |
| `unit-test-style` | How a finished unit test should read: naming grammar, spec-file layout, setup helpers, what to leave untested, ordering, and presenting a test list before code. Framework-agnostic, with an Angular/TestBed reference. |
| `acceptance-tdd` | Opt-in, started with `/acceptance-tdd`. Human-in-the-loop ATDD. You write the acceptance tests and run the watcher; the agent makes one spec test pass per cycle with the smallest change and waits for your verdict. Spec tests are read-only, enforced by an optional hook. |
| `grill-with-docs` | `grilling` plus `domain-modeling`: the same interview, writing the glossary and ADRs as decisions settle. |
| `domain-modeling` | Builds and sharpens the project's domain model: challenges terms, maintains `GLOSSARY.md` and records ADRs. |
| `codebase-design` | Shared vocabulary for designing deep modules: interface, depth, seam, adapter. Other skills here refer to it. |
| `improve-codebase-architecture` | Scans a codebase for shallow modules worth deepening, presents them as a visual HTML report, then grills you on the one you pick. |
| `to-spec` | Turns the current conversation into a spec and publishes it to the issue tracker. No interview. |
| `to-tickets` | Breaks a plan or spec into vertical-slice tickets, each declaring what blocks it. |
| `implement-spec` | Implements a spec and its tickets on one integration branch, with a sub-agent in its own worktree per ticket. |
| `tdd` | Red-green reference: what a good test is, which seams to test at, and the anti-patterns. Used by `implement-spec`. |
| `mr-replies` | **Work in progress.** Drafts replies to MR/PR review threads, checks that every change promised in an earlier reply was committed, and ends with a list of open promises. |
| `handoff` | Compacts the current conversation into a handoff document for a fresh agent. |
| `retro` | Retrospective on a coding session: what to change in the agent's environment so the next run goes better. |
| `wait-what` | Asks the agent to re-pitch its last message in simpler language, with the missing context. |
| `writing-for-agents` | Reference for writing skills, `AGENTS.md` and `CLAUDE.md`. |

## Install

Whole repo:

```bash
npx skills add kolodziejczyks/ai-workflow
```

One skill:

```bash
npx skills add kolodziejczyks/ai-workflow --skill grill-me
```

Or copy a folder from `skills/` into `~/.claude/skills/`. Some skills call others, so install these together:

| Skill | Also needs |
| --- | --- |
| `grill-me` | `grilling` |
| `grill-with-docs` | `grilling`, `domain-modeling` |
| `improve-codebase-architecture` | `codebase-design`, `grilling`, `domain-modeling` |
| `implement-spec` | `tdd`, `code-review`, `codebase-design` |
| `tdd` | `codebase-design` |
| `retro` | `writing-for-agents` |

## Attribution

`unit-test-style`, `acceptance-tdd` and `mr-replies` are my own work. All other skills are vendored from [mattpocock/skills](https://github.com/mattpocock/skills) under the MIT License. See `THIRD_PARTY_NOTICES.md` for the pinned commits and local changes.

## License

MIT, see `LICENSE`. Vendored third-party skills keep their own notices as listed above.
