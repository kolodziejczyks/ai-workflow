# Example session

A cart total with two discounts. The user wrote five acceptance tests in `src/cart/total.acceptance.spec.ts` before the session and listed that path in `.atdd-spec`. The implementation file does not exist yet.

```ts
describe('cart total', () => {
  it('given an empty cart, total is 0', ...);
  it('given one unit of one item, total is its price', ...);
  it('given several items with quantities, total sums price times quantity', ...);
  it('given 10 or more units of one item, that line is discounted by 10%', ...);
  it('given a subtotal above 500 after line discounts, a further 5% is taken off', ...);
});
```

---

**User:** Watcher is running on `src/cart/total.acceptance.spec.ts`. That file is the spec. Make it pass.

**Agent:** Read the spec. Five tests, all 🔴 by your watcher. Proposed order:

1. given an empty cart, total is 0
2. given one unit of one item, total is its price
3. given several items with quantities, total sums price times quantity
4. given 10 or more units of one item, that line is discounted by 10%
5. given a subtotal above 500 after line discounts, a further 5% is taken off

Starting with 1 unless you reorder.

**User:** ok

**Agent:** Target: test 1. Created `src/cart/total.ts` with a `total` function that returns 0. Test 1 should be green.

**User:** next

**Agent:** Target: test 2. `total` now returns the sum of item prices. Tests 1 and 2 should be green.

**User:** next

**Agent:** Target: test 3. Each line now contributes price times quantity. Tests 1 to 3 should be green.

**User:** no, 3 is still red. Expected 60, received 20.

**Agent:** I summed prices and multiplied the sum by the first quantity. Fixed: the multiplication is per line, inside the sum. Test 3 should be green.

**User:** next

**Agent:** Target: test 4. Lines with quantity of 10 or more are multiplied by 0.9. Added `src/cart/total.spec.ts` with two tests of my own, since the spec test only uses quantity 12: `given 9 units, the line is not discounted` and `given exactly 10 units, the line is discounted`. Test 4 should be green, plus my two.

**User:** no. Boundary tests are fine but put the 0.9 behind a named constant, I don't want magic numbers.

**Agent:** Done: `LINE_DISCOUNT_RATE = 0.9` at the top of `total.ts`, used in the line calculation. Same tests should be green.

**User:** ok

**Agent:** Target: test 5. After summing the discounted lines, a subtotal above 500 is multiplied by `ORDER_DISCOUNT_RATE = 0.95`. All five spec tests should be green, plus my two.

**User:** all green

**Agent:** Spec files unchanged: `git diff --stat HEAD -- src/cart/total.acceptance.spec.ts` prints nothing.

Tests I added, in `src/cart/total.spec.ts`:
- given 9 units, the line is not discounted
- given exactly 10 units, the line is discounted

Gaps I noticed, no spec test covers them:
- a subtotal of exactly 500: the spec says "above", my code treats 500 as not discounted, nothing pins that
- a line with quantity 0

Refactorings held back:
- extract `lineTotal(item)` from the reduce callback

Nothing committed.

---

## Variations

**A spec test looks wrong.** During cycle 4 the agent notices test 4's fixture has 12 units but asserts a price that only works for 10% off 10 units. Instead of changing the test it says: "Test 4 expects 90 for 12 units at 10 each. With a 10% line discount that is 108. Either the fixture should have 10 units or the expected value should be 108. Which is it?" and waits.

**Still red after a revision.** The agent does not try a second guess. It asks for the watcher's failure message and fixes the cause it names.

**The user writes the code themselves.** After cycle 3 the user says "I wrote cycle 4 myself, next". The agent reads `total.ts`, notes the constant the user introduced, and uses the same style for cycle 5.
