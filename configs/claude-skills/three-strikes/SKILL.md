---
name: three-strikes
description: Stop retrying a fix that keeps failing and change the approach. Use when the same fix has failed three times, when a loop repeats the same step, or when attempts grow instead of converging.
---

# Three Strikes

Looping on a bad approach wastes more time than any other habit. Three failures
of the same fix mean the approach is wrong, not the attempt.

## Count attempts

1. Count attempts per problem, not per session. A new session, a re-read of the
   plan or a reworded prompt does not reset the count.
2. The same error after a change means the change did not touch the cause — it
   is not progress.

## On the third failure

3. Stop. Restore the last good state (`git-checkpoint`) and put no fourth patch
   on top of it.

## Diagnose before retrying

4. Re-read the exact error. Quote it; do not summarize it.
5. Reproduce with the smallest input that triggers it.
6. Find the assumption every attempt shared — that is the one to test.
7. Write the failing test first. `investigate-first` has the method for
   finding the cause.

## Change the approach

8. Simplify the problem, split it, isolate it in a scratch script, or write that
   part by hand.

## If still stuck

9. Hand back a report:
   - each attempt, with its exact error
   - steps to reproduce
   - expected vs actual
   - what you suspect, and why
   - the options, with their trade-offs
