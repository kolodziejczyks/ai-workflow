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

## Install

Whole repo:

```bash
npx skills add kolodziejczyks/ai-workflow
```

One skill:

```bash
npx skills add kolodziejczyks/ai-workflow --skill grill-me
```

Or copy a folder from `skills/` into `~/.claude/skills/`. Install `grill-me` and `grilling` together.

## Attribution

`unit-test-style` and `acceptance-tdd` are my own work. `grill-me`, `grilling` and `code-review` are vendored from [mattpocock/skills](https://github.com/mattpocock/skills) under the MIT License. See `THIRD_PARTY_NOTICES.md` for the pinned commit and local changes.

## License

MIT, see `LICENSE`. Vendored third-party skills keep their own notices as listed above.
