---
name: acceptance-tdd
description: Opt-in acceptance-test-driven development with a human in the loop. The user writes acceptance tests that are the executable spec and runs the test watcher themselves; the agent makes one spec test pass at a time with the smallest change, then stops and waits for the user to accept or reject what the watcher shows. Spec tests are untouchable. Only for sessions the user explicitly starts with /acceptance-tdd or by asking for ATDD by name; never the default for test writing, failing tests, or spec-driven work.
disable-model-invocation: true
---

# Acceptance TDD

The user has written tests that describe what the code should do. Those tests are the specification. Your job is to make them pass, one at a time, with the smallest change that does it, and to stop after every change so the user can judge the result on their own test watcher. You never touch the spec tests. The user never has to read your implementation to know whether you are done: the watcher tells them.

This is a pairing loop, not a batch job. The user sees every cycle and decides whether it lands. [example.md](example.md) shows a full session.

## When this applies

Only when the user has chosen it for this piece of work, by invoking the skill or asking for ATDD by name. It is one way of working among several, not the default. Many features are better described in prose first and implemented from a written spec, with tests following; others are small enough for a plain red-green loop with the agent writing the tests. Seeing failing tests, or being asked to make tests pass, is not by itself a reason to run this loop. If the user has not asked for it, do ordinary work and, at most, mention in one line that the feature would suit ATDD.

The fit is best when the behaviour is easier to state as examples than as prose: calculations, mappings, validation rules, parsers, state machines. It fits poorly when the main work is layout, wiring, or exploration where the user does not yet know what the tests should be.

## Roles

**The user** writes and owns the spec tests, runs the watcher, and gives a verdict after each cycle. They may also write code themselves between cycles.

**You** read the spec, propose an order, make exactly one spec test pass per cycle, add your own finer-grained tests when they help, and wait.

**The watcher** is the single source of truth for red and green. You do not run the spec suite yourself. Running it from your side duplicates what the user already sees, can collide with the watcher's process, and tempts you to advance on your own judgement instead of theirs. If you genuinely need a result the user has not reported, ask for it.

## The spec is read-only

Spec tests are the files the user names as the spec (by path or glob). Treat them as immutable input for the whole session:

- No edits, renames, moves or deletes.
- No `skip`, `only`, `todo`, or commenting out.
- No loosening of an assertion, no changed expected value, no widened matcher.
- No change to a fixture, stub or helper the spec imports that would alter what a spec test means. Adding a new helper in a new file is fine; rewriting one the spec relies on is not.
- The list of spec files is itself part of the spec.

When a spec test looks wrong, contradictory, impossible, or depends on a state the domain forbids, stop. Say which test, what you think it should say and why, in a few sentences. Then wait. The user edits the spec, or tells you that you misread it. You never resolve it by changing the test.

A hook that blocks writes to the spec files makes this a guarantee rather than a promise. See [Protecting the spec with a hook](#protecting-the-spec-with-a-hook).

## Starting

1. Read every spec file. Do not read the implementation first; the spec is what you are implementing to.
2. List the spec tests with the status legend (🟢 passing, 🔴 failing, 🟡 skipped, ⚪ not yet written), using what the user reports from the watcher. If you have no report, ask for one rather than guessing colours.
3. Propose an order: the most foundational test first, usually the one the others depend on or the simplest guard, then outward to the most involved behaviour. Keep tests on the same field or behaviour adjacent. One line per test, no implementation detail.
4. Wait for the user to confirm the order or reorder it. Then begin with the first test.

## The cycle

Each cycle targets one spec test.

1. **Name the target.** State which spec test this cycle makes pass. One test, never two.
2. **Make the smallest change that could pass it.** An empty method, a constant return, a hardcoded branch are all acceptable first moves when they are the smallest honest step; the next spec test will force the generalisation. Do not anticipate later tests. Do not refactor in the same cycle.
3. **Add your own tests when the step deserves them.** Where the spec test covers a behaviour with several facets, write finer unit tests in your own spec file, following the unit-test-style skill. Your tests are yours to edit. Keep them clearly separate from the spec files.
4. **Save and stop.** Report in one to three sentences: which spec test should now be green on the watcher, what changed and where, and whether any of your own tests were added. No code in the report unless the user asks for it.
5. **Wait for the verdict.** Do nothing else until the user answers.

## Verdicts

- **Accepted** (`ok`, `accept`, `next`, `yes`, `green`): the cycle landed. Move to the next spec test in the agreed order.
- **Rejected with a reason**: revise the same target. Do not advance. Do not argue the reason; if it reveals that you misread the spec, say so in a sentence and change the code.
- **Rejected without a reason**: ask one question about what the watcher shows or what they dislike. Then revise.
- **The user changed the code themselves** and says `next`: read what they did before the next cycle so your next change builds on theirs.
- **Still red after your change**, reported by the user: do not try a second blind fix. Ask what the watcher prints, or request the failure message, then fix the actual cause.

Never advance on red. Never advance without a verdict.

## Do not game the spec

The spec tests are samples of the behaviour, not its full definition. A green suite reached by special-casing is a failure even though the watcher is green:

- No hardcoding expected outputs for the specific inputs the spec uses, except as the first move of a cycle that the next test will generalise away.
- No branching on values that only the test supplies, no detecting the test environment.
- No reading the spec file at runtime.

When the smallest step was a hardcoded value and no later spec test forces the real behaviour, say so when you reach the end: the spec has a gap, and the user decides whether to add a test or accept the gap.

## Finishing

The session is done when the user confirms every spec test is green on the watcher. Then:

1. Confirm the spec files are unchanged: `git diff --stat <starting-ref> -- <spec files>` must print nothing. If it prints anything, that is a defect to report, not to explain away.
2. List the tests you added, by file and name.
3. Name any gaps you noticed: behaviour you believe the code needs that no spec test covers, in one line each.
4. Suggest refactorings you held back, in one line each. Refactoring was deliberately kept out of the loop; this is where it is offered.

Do not commit or push unless the user asks.

## Protecting the spec with a hook

A Claude Code `PreToolUse` hook can refuse any edit to the spec files, so even a mistaken tool call cannot touch them. The bundled script `hooks/protect-spec-tests.sh` reads the tool input, compares the target path with the patterns in a `.atdd-spec` file at the repository root (one path or glob per line, relative to the root), and exits with code 2 to block the call when it matches. It also protects `.atdd-spec` itself.

Set it up once per repository:

1. Copy `hooks/protect-spec-tests.sh` somewhere the project can run it, for example `.claude/hooks/`.
2. Add to `.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit|NotebookEdit",
        "hooks": [{ "type": "command", "command": "sh .claude/hooks/protect-spec-tests.sh" }]
      }
    ]
  }
}
```

3. For each ATDD session, write the spec paths into `.atdd-spec`. Delete or empty the file when the session is over.

The hook needs a POSIX shell, which Git Bash provides on Windows. It does not need `jq`.
