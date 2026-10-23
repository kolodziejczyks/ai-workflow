---
name: unit-test-style
description: How a finished unit test should read and be structured — test naming grammar, spec-file layout, setup helpers, what to leave untested, assertion choices, ordering, and how to present a test list before implementing. Use this whenever you write, extend, refactor, rename, reorder or review unit tests or spec files, when you plan a feature and list its tests, when the user asks "how should I name this test", and during any TDD cycle. Apply it even when the user only says "add a test" or "clean up this spec" and never mentions style.
---

# Unit test style

A TDD process skill tells you *when* to write a test and *where* the seam is. This skill is about the artefact that comes out: a spec file a reviewer can read top to bottom and understand what the code does, without opening the implementation. Every rule below exists to serve that reader. When a rule seems to conflict with a situation, pick the option that keeps the spec readable as a specification.

The rules are framework-agnostic. For Angular component and TestBed specs, read [angular.md](angular.md) after this file.

## What a test is for

A test documents one observable behaviour through a public interface. Code can be rewritten entirely and the test should still pass; if it breaks without a behaviour change, it was testing implementation. Three properties to aim for: resistant to refactoring, protects against regression, gives fast feedback.

Test units of **behaviour**, not functions. Trivial pass-through code (getters, setters, one-line delegations) earns no test.

## What not to test

Skipping these is a scope decision, not a phrasing fix. Drop them from plans silently and move on.

- **States the domain guarantees cannot happen.** "Editing a manager whose account does not exist" needs no test when the UI makes it unreachable. Defensive tests for impossible states add noise and lock in dead code paths.
- **Colours.** Never assert a colour value, a computed style colour, or a colour input on a child component. Colour tests are brittle in DOM emulation and couple the spec to the palette or the pipe that produces it. Assert the text label and non-colour affordances instead.
- **Position in the DOM.** Do not assert that X sits before Y, sibling index, or order in a list. Layout order is a template concern reviewed visually. When asked to "put X before Y", do it in the template and cover X with an is-rendered test only.
- **A child's own logic, from the host.** If a child component computes something (initials from a name, a formatted amount), that behaviour is tested once, in the child's spec. Host specs verify the child is rendered or hidden, and where it matters, that the host passes its data. Eight copies of the same initials test across host specs are seven too many.
- **The same behaviour at two layers.** Pick the outermost layer that can observe it and test it once there. When a component spec already shows "min error is visible", do not also tighten the form spec to check the error object's fields. Keep existing lower-level tests, just don't extend them to mirror the DOM test.
- **Types.** No `toBeInstanceOf`. A type check proves nothing about behaviour. Assert the exact value or instance that was passed through, or assert on fields.

## Naming

A test name is a sentence a domain expert can read without the code. Shape:

```
given <distinguishing state>, when <trigger>, <outcome>
```

- **Outcome last.** The name mirrors Arrange/Act/Assert: condition first, expected result at the end. `funds invested tile in selected currency is visible`, not `funds invested tile is visible in selected currency`.
- **Fixed outcome phrasing.** Visibility checks end with `is visible`. Non-existence checks end with `is not rendered`. These two phrases map to two matchers and a reviewer learns them once.
- **`initially,` for default state.** `initially, filters are empty`, not `given the store is freshly created, ...`.
- **Only what distinguishes the test.** Add a `given` only when it separates this test from its siblings. Do not restate arrange steps every test in the block shares, do not add qualifiers that are not asserted (`without the raw file`, `in the input`), and drop the subject when the describe already names it: `when blurred below minimum, min error is visible`. Filler makes names longer and harder to scan; the describe block and the setup call already carry the shared context.
- **Domain language, not identifiers.** No `updateFilters with new dateRange.value`. Write `given a different preset date range is applied, the change trigger increments`. Enum values that exist in the domain spec (`REJECTED`, `BUY`) are fine.
- **Precise nouns.** `a trading account id matches a money manager id`, not `a trading account matches a money manager`. Name every entity whose state the outcome depends on; if a computed compares two collections, both appear in the given.
- **Positive before negated.** `given trading accounts and no money managers`, never `given no money managers and trading accounts`, which reads as if both are absent.
- **Validity, not the violation.** For format validation write `given an incorrect avatar url`. One incorrect example per field; do not enumerate each way a value can be malformed as a separate test.
- **No "but".** Introduce a second condition with `when`, not `but`.
- **Banned words.** `verbatim`, `carries`, `correctly`, `properly`, `successfully`. They narrate the implementation's faithfulness instead of describing the behaviour. `request type in dto is NEW_MM`, not `dto carries NEW_MM type`.
- **Spinner takes no article.** `spinner is visible`, not `the spinner is visible`.
- **Regression guards name a single condition.** For a computed that combines "in list A and not in list B", the guard for the exclusion not applying is `given a trading account is not a pending MM, myManagers includes it`. Testing `myManagers` at all already implies membership in A.
- **Concise wins.** When two names are both correct, the shorter one is right. Accepted: `given a default avatar url, when method is called, the form avatar holds its name and url`. Rejected for the same test: a version twice as long that spelled out which form and which image.

## Describe blocks

`describe` groups; it never carries part of a test name.

- Never put a `given` clause in a describe title. Each `it` stands alone with its full given/when/outcome, even if that repeats a condition across siblings. Grouping by method or UI section is fine (`describe('updateFilters', ...)`, `describe('PRO view visibility', ...)`).
- No refactor history or implementation metadata in titles. `describe('post-refactor tests', ...)` tells a future reader nothing about behaviour.
- Initial-state tests sit at the top of the outer describe, next to the instantiation smoke test. No `describe('initial state', ...)` wrapper. Reserve nested describes for features and methods.

## One test, one behaviour

Each test asserts one observable behaviour. When a behaviour has several facets (type A included, type B included through a mapping, type C excluded), write one test per facet. Failures then name the facet, and the list of test names becomes a checklist of what the code does.

Cover every meaningful branch, not just the happy path. For a filter that takes an array: empty array passes everything, one value filters to it, several values filter to any match, no match yields empty. A suite that only verifies the easy case is a suite that will miss the regression.

## Spec file structure

### The setup helper

Every spec has one `setup()` that builds the environment. It is the single place where state is arranged and dependencies are faked.

```ts
const setup = ({ operations = operationsStub, isMobile = false } = {}) => {
  // configure, instantiate, return the system under test
  return store;
};
```

- **Parameters with defaults; no explicit type block.** Destructured defaults already tell the compiler the types. Repeating them in `{ operations?: Operation[] }` is noise. The exception is a parameter with no sensible default, where the type is genuinely needed.
- **Defaults are real stub data**, never `[] as Position[]` or `{} as Record<string, X>`. Real stubs make the default case meaningful and remove the need for `let` declarations at the top of the file.
- **Returns only the system under test.** `const store = setup()`, not `const { store, operationsSignal } = setup()`. If a test wants to poke a source the feature reads, that is the signal to restructure the test around the public API, not to expose internals from setup.
- **No conditionals.** No `if` in setup or in test bodies. Setup is linear: providers plus baseline state. A test that needs special state arranges it in its own Arrange block, or through a small shared helper such as `enterEditMode(fixture)`. Branches in setup hide which state a test actually runs under.
- **Every varied input is a setup parameter.** Never flip an input mid-test after construction. If a test needs the `md` size, call `setup({ size: 'md' })`.
- **Arrange only what the outcome depends on.** A size-modifier test does not also set a custom avatar. Bundled, unrelated state hides which input drives the result and prompts the reviewer to ask "why is this combined with that?".

### Mocking

All faking goes through `setup()` parameters that feed the providers. Do not re-mock a collaborator inside a test body with `mockReturnValue` or a second spy. If a behaviour cannot be arranged through a setup parameter, either the setup needs a new parameter or the test is redundant with one that already covers the shared path.

Mock at the boundary you own. In a store spec the data provider is the boundary: assert that `provider.save$` was called with the arguments the store computed. HTTP verb, URL and headers are the provider spec's business; repeating them in the store spec duplicates one test and couples the other to transport.

When the setup helper already installs a spy, reference the spied method directly in `expect(...)`. Do not call `spyOn` again just to "get the spy"; the framework tracks it on the target. Re-spy only when this one test needs a different return value.

### Variable names

The system under test is `store`, `fixture`, `helper`, or the plain noun of what it is. Never `flaggedStore` or `mobileFixture` to signal the setup options; the setup call already shows them. When a group of tests needs different options from a shared `beforeEach`, give it a sibling describe with its own `beforeEach`, or call `setup({...})` inside the test.

### Arrange, Act, Assert spacing

Exactly one blank line between the three sections, and none inside a section.

```ts
it('given the rejected status filter, only rejected operations remain', () => {
  const store = setup();

  store.updateFilters({ status: ['REJECTED'] });

  const result = store.filteredEntities();
  expect(result.every((op) => op.status === 'REJECTED')).toBe(true);
});
```

An intermediate `const result = ...` belongs to Assert, not to its own block. A test with only Arrange and an inline Assert has one blank line between them. No extra ceremony either way.

## Assertions

- Visible text: use a text-content matcher that collapses whitespace (`toHaveTextContent`), never `textContent.trim()` compared with `toBe` or `toContain`. Better failure messages, less brittle on whitespace.
- Enabled/disabled: prefer DOM matchers (`toBeDisabled`, `toBeEnabled`) over reading a boolean off a harness and comparing with `toBe(true)`, for the same reason.
- Structured values: `toStrictEqual` or `toMatchObject` on fields, or `toBe` on the exact instance you created in the test.
- Expected values come from an independent source: a literal, a worked example, the spec. Never recompute them the way the code does.

## Ordering within a file

- Tests that touch the same field or behaviour sit together. Boundary tests for a field are not separated from that field's empty-value test.
- Within a group, invalid and error cases first, the valid case last.
- Every validated field has a positive "is valid" test, not only its error cases.
- Across a describe: `initially,` tests first, then simplest guard to most involved multi-condition test.

## Presenting tests before code

Tests are the densest way to communicate intended behaviour, so they lead.

- In any plan, each section lists its tests (given/when/outcome names) before the implementation notes for that section. Do not collect tests into one "Testing" section at the end.
- Show the test list in chat for reaction before writing implementation. Reordering a list is cheaper than rewriting code.
- During TDD go one test at a time: name exactly one failing test and the smallest change that makes it pass, even if that is an empty method. Do not lay out a ten-step roadmap. The point of one-at-a-time is to let the natural split in the code emerge.
- Report status with a fixed legend: 🟢 passing, 🔴 failing, 🟡 skipped, ⚪ not written yet. If a status is unverified, say so rather than guessing.

## Review checklist

When reviewing a spec, flag:

- A name with the outcome in the middle, a `given` in a describe title, filler words, code identifiers, "but", or a banned word.
- More than one behaviour asserted in one test.
- `if` anywhere in the file.
- Mocking inside a test body instead of through setup.
- Setup returning more than the system under test, or using typed empty literals as defaults.
- An input flipped after construction instead of passed to setup.
- Colour, DOM-order, type, or impossible-state tests.
- Child logic tested from a host.
- Extra or missing blank lines between Arrange, Act and Assert.
- A field with error-case tests and no valid-case test.
