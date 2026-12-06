---
name: add-leetcode-problem
description: Scaffolds the black-box test harness for a LeetCode solution file that was just added under Leetcode/solutions/{pattern}/ (problem comment + the user's class/function only, LeetCode-editor style). Reads the problem comment and the code to generate the matching Leetcode/basecode/{pattern}/ driver with the example plus derived corner-case tests, wires it to the shared TestUtils helper, builds it, and reports pass/fail. Use when the user says they've added, pasted, or written a new LeetCode solution file and wants it wired up / tested, or asks to scaffold tests for one.
---

# Add LeetCode Problem

Wires a bare LeetCode solution snippet into this repo's black-box test setup, matching the structure already established for `Leetcode/solutions/prefixsum/RangeSumQueryImmutable303.cpp` /
`Leetcode/basecode/prefixsum/RangeSumQueryImmutable303Runner.cpp`. Read those two files first if they still exist — they're the reference example for every convention below.

## Repo layout this skill maintains

```
Leetcode/
├── solutions/{pattern}/{Name}.cpp       ← problem comment + user's class/function ONLY
├── basecode/
│   ├── common/TestUtils.h               ← shared pass/fail helper(s), reused across problems
│   └── {pattern}/{Name}Runner.cpp       ← black-box driver: includes, the example, corner
│                                            cases, main() — pulls in the solution .cpp directly
└── scripts/run.sh                       ← already generic; do not edit for a new problem
```

`scripts/run.sh` resolves a `solutions/{pattern}/{Name}.cpp` to its driver by globbing
`basecode/{pattern}/{Name}*.cpp`, and the VS Code task "Run LeetCode Solution" (in the real
workspace root's `.vscode/tasks.json`, i.e. `/Users/arpitroy/VSCode/.vscode/tasks.json`, **not**
inside `Leetcode/`) calls that script. Neither needs to change per problem — leave them alone.

## Step 1 — Find the target solution file

Use `$ARGUMENTS` as the path if given (resolve relative to the `Leetcode/` repo root). Otherwise,
infer it: prefer a file mentioned as just-opened/just-edited in this conversation, or find the
most recently modified `*.cpp` under `Leetcode/solutions/**`. If more than one plausible candidate
exists, ask the user which file rather than guessing.

## Step 2 — Read and understand the problem

Read the full solution file. From its leading comment block, extract:
- Problem title/number if present (also check the filename — this repo names files like
  `RangeSumQueryImmutable303.cpp`, i.e. `{TitleWords}{LeetCodeNumber}.cpp`).
- The **example(s)**: exact input(s) and expected output(s) as given.
- The **constraints**: size bounds, value bounds, call-count limits, special rules (e.g.
  "at most 1e4 calls", "no two nodes have the same value", sorted input, etc.).
- The class/function signature(s): method names, parameter types, return type(s).

From the code itself, note every non-`vector<int>` / non-primitive type the public interface
uses (e.g. `string`, `vector<string>`, `vector<vector<int>>`, `bool`, `double`, a custom
`ListNode`/`TreeNode`), and what standard headers the class body needs (`<unordered_map>`,
`<string>`, `<algorithm>`, etc.) — you'll need both in Step 4 and Step 5.

## Step 3 — Determine paths and naming

- `pattern` = the parent directory name under `solutions/` (e.g. `prefixsum`).
- `base` = the solution filename without extension (e.g. `RangeSumQueryImmutable303`).
- Look at existing files in `basecode/{pattern}/` (if the folder exists) to see what suffix
  convention is already in use for sibling problems in that pattern (this repo currently uses
  `...Runner.cpp`). Match it. If the `basecode/{pattern}/` folder doesn't exist yet or has no
  sibling files to infer from, default to `{base}Runner.cpp`.
- `mkdir -p basecode/{pattern}` if needed.

## Step 4 — Make the solution file self-sufficient (minimal)

The solution file must compile as a standalone snippet on its own (this repo's established
convention — see the reference file). It should contain **only**:
1. The original problem comment, unchanged.
2. Whatever `#include`s the class body actually needs (nothing extra) + `using namespace std;`
   if the code uses unqualified `std` names.
3. The user's class/function, verbatim — **never rewrite, "fix", or reformat their logic**. If
   something looks like a bug, say so in your final summary; don't silently correct it.
4. The trailing "Your X object will be instantiated..." comment, if LeetCode-style.

No test code, no `main()`, nothing else goes in this file.

## Step 5 — Extend the shared TestUtils if needed

Read `basecode/common/TestUtils.h`. It currently provides `TestUtils::expectEqual` for
`vector<int>`. If this problem's method(s) return a different comparable type (`string`, `bool`,
`vector<string>`, `vector<vector<int>>`, `double`, etc.), add a new overload of `expectEqual` for
that type to this same shared file (mirroring the existing style: compare, print PASSED/FAILED,
print expected/actual) rather than writing bespoke comparison code in the driver. Keep it a
shared, reusable helper — that's the whole point of the black-box split. Don't duplicate an
overload that already covers the needed type.

## Step 6 — Write the driver file

Create `basecode/{pattern}/{base}{Suffix}.cpp` following the exact shape of the reference driver:
- A header comment identifying it as the black-box driver for this problem.
- `#include`s for whatever the test code itself needs (`<vector>`, `<iostream>`, `<string>`,
  etc.) + `using namespace std;`.
- `#include "../../solutions/{pattern}/{base}.cpp"` (relative path — pulls in the real solution).
- `#include "../common/TestUtils.h"`.
- A `{base}Tests` class with `static void run()` calling each test method, private static test
  methods, and a final `int main()` calling `{base}Tests::run(); return 0;`.

### Test methods to include

1. **Always**: one method reproducing the problem's own example(s) exactly as given.
2. **Corner cases derived from the constraints** — include whichever of these genuinely apply to
   this problem (skip categories that don't make sense for it; don't force all of them):
   - Minimum-size input (e.g. a single-element array, an empty collection if the constraints
     allow it, a list with one node).
   - Boundary/extreme values at the edges of the stated numeric range.
   - The "trivial" case analogous to `left == right` for this problem (a query/operation that
     degenerates to the smallest possible unit of work).
   - The "everything" case analogous to the full array/whole structure in one call.
   - Duplicate or repeated values, if the problem allows them and they're a plausible edge.
   - Negative numbers, if the domain allows them.
   - A case exercising the core mechanic more than once / with overlapping or sequential calls,
     if the interface supports multiple calls (matches the "Overlapping adjacent-pair ranges"
     style test in the reference file).
   - Any structural corner case specific to this problem's own description (a "no valid answer"
     case, single occurrence vs. many, sorted vs. unsorted assumption, etc.).

   For every expected value you write, work it out yourself from the problem definition — do
   not assume the user's code is correct and back-fill the expected value from its output. The
   whole point of these tests is to catch a real bug if one exists.

## Step 7 — Build, run, and iterate

Run it with `Leetcode/scripts/run.sh Leetcode/solutions/{pattern}/{base}.cpp` (or `clang++
-std=c++17 -Wall -o /tmp/x <driver path> && /tmp/x` as a fallback). If it fails to compile,
fix missing includes/overloads and retry. If a test fails at runtime:
- First re-derive the expected value by hand to rule out a mistake in the test itself.
- If the test was wrong, fix it and rerun.
- If the solution genuinely looks wrong, do **not** edit `solutions/{pattern}/{base}.cpp` to fix
  it — report the failing case and your suspicion to the user and let them decide.

Iterate until every test the driver defines passes (or until the only failures are genuine bugs
you've flagged to the user).

## Step 8 — Summarize

Tell the user, concisely:
- Which files were created/changed (solution file's includes if you added any, the new driver
  path, whether `TestUtils.h` gained a new overload).
- What corner cases you covered and why (one line each, tied to the constraints).
- The final build/run result.
- The run command for next time (`Tasks: Run Task` → "Run LeetCode Solution", or
  `Leetcode/scripts/run.sh <path>`).
