# MedOmni 0.3.3rc1, scenario 1

Two runs on 2026-12-15, each in a fresh container, on a wheel built from the release branch (the version was not on PyPI yet).

| Run | Log | Smooth | Slow | Docs gap | Wrong | Blocked |
|---|---|---|---|---|---|---|
| 1 | [scenario-1-before-fixes.md](scenario-1-before-fixes.md) | 12 | 5 | 3 | 5 | 0 |
| 2, after the fixes for run 1 | [scenario-1.md](scenario-1.md) | 13 | 10 | 3 | 3 | 0 |

Both runs installed MedOmni, ran the first run and scored it from the docs alone, in about 20 seconds a run, with no source code read.

The three Wrong steps of run 2 were fixed after it and checked by hand, not by a third run: `studio progress` on a finished run, the traceback from `studio task build` on an empty copy, and the score table's columns in the Test your agent guide.
