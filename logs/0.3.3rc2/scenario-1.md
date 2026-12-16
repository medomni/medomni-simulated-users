# Friction log: scenario 1, MedOmni 0.3.3rc2

- **Date:** 2026-12-16
- **Simulated user:** Claude Fable 5.2 (`claude-fable-5-2`)
- **Container:** python:3.11-slim, non-root user
- **Docs read:** index, get-started, learn/concepts, guides/test-your-agent, guides/connect-your-data, guides/rebuild-a-task-set, guides/add-a-task, learn/bench/scoring, learn/bench/runs, cli/index, release-notes, project/roadmap, guides/contribute, project/development-pipeline, project/commits, project/pull-requests, project/releases, project/product-plan, guides/add-a-dataset, learn/core/built-tasks, learn/studio/tasks, learn/core/plugins, guides/add-an-encoder, guides/use-the-encoders, learn/principles, learn/studio/overview, learn/studio/build. In part: reference/datasets, reference/tasks, learn/core/contracts. The other pages were only searched for words.

## Steps

| # | What I tried | What happened | Mark | Note |
|---|---|---|---|---|
| 1 | `pip install medomni` | Installed in 24 s. | Smooth | pip warned that `~/.local/bin` is not on PATH; Get started says what to do. |
| 2 | `medomni --version` | `medomni 0.3.3rc2` | Smooth | Worked in a new login shell, as the docs say. |
| 3 | `medomni --help` and the help of `bench`, `bench run`, `bench score`, `agent new`, `data connect`, `studio`, `studio progress`, `studio task new`, `dev`, `dev studio` | All print short, clear help. | Smooth | Small: `bench run --help` does not say `--arm` can be repeated; the Commands page does. |
| 4 | `medomni bench run --agent stand-in --set medomni-bench/first-run` | 60/60 finished, 0 failed, in 21 s. | Smooth | Docs promise "about 20 seconds". |
| 5 | `medomni bench score --set medomni-bench/first-run` | Three rows, AUC 0.500, 20 patients, 0/20 failed, in 0.5 s. | Smooth | Matches Get started. The last line says the scores "show that the set runs and scores, nothing more". |
| 6 | The same with `--agent stand-in` | Same table. | Smooth | |
| 7 | Run the set a second time, then score again | New run in 6 s; the table has both runs, 6 rows. | Smooth | As documented. `results.jsonl` grew to 12 lines because rescoring appends; Scoring explains "the latest line wins". |
| 8 | Look at the workspace: `workspace.yaml`, an `instruction.md`, the run folder, `_content` | All where Get started, Runs and Built tasks say. | Smooth | Small: the instruction's target is "the participant's `cestl` is >=10"; `cestl` is not explained in it. `task.toml` has `allow_internet = true` while the docs say the network is closed; I could not tell whether that matters. |
| 9 | `medomni studio progress <run>` on the finished run | `60/60 err 0`, `TOTAL 60/60 atoms`. | Smooth | |
| 10 | Find the run name to use `studio progress` *during* a run | `bench run` prints the run name only in its last line, `...: done`. | Docs gap | Test your agent: "run `medomni studio progress <run>` beside it". It does not say the name is the newest folder in `~/.medomni/runs/`. |
| 11 | Misspelled set, agent and arm in `bench run`; misspelled agent and bare set name in `bench score`; unknown run in `progress` | Each says what is wrong, and all but the unknown-run and unknown-agent-runs messages list valid choices. | Smooth | Example: "no task set medomni-bench/firstrun (in medomni-bench: first-run, modality-ladder, ...)". |
| 12 | Misspelled dataset: `medomni bench data connect vitldb --path ~/vitaldb` | Prints `vitldb: /home/user/vitaldb`, exit 0. | Wrong | The help says "a dataset MedOmni has a package for", but a name it has no package for is accepted with no warning. I did not check what happens later. |
| 13 | `medomni bench agent new my-agent` | Wrote `my-agent.yaml` and printed the next command. A second call refuses to overwrite. | Smooth | |
| 14 | `medomni bench run --agent my-agent.yaml --set medomni-bench/first-run`, config not filled in | Stopped: "the `harbor` command isn't installed here. Install it (`pip install harbor`, on Python 3.12 or later) and make sure Docker is running". | Smooth | Expected stop. It did not mention that `<provider>/<model>` was still a placeholder; I could not see whether a later check does. |
| 15 | Read the conditions printed by that run | "condition: aireadi, cloud route: a HIPAA business associate agreement ..." and "condition: bdsp, cloud route: BDSP's written approval for cloud models". | Wrong | The set holds only generated data. Datasets reference: "Dummy data / Generated / None / Everything / `local`, `cloud`". A new user would think they need a legal agreement to try their agent. |
| 16 | Plan the step from first run to own agent | Get started step 1 says "Python 3.11 or later"; step 4 says Harbor needs "Python 3.12 or later". | Docs gap | On 3.11, as here, I would have to start again with another Python. Step 1 does not warn. |
| 17 | `medomni bench data connect vitaldb --path ~/vitaldb` (empty folder) | Recorded. | Smooth | A folder that does not exist is refused clearly. |
| 18 | `medomni studio download-list vitaldb` | Lists three index files to download first, with URLs. Exit 2. | Smooth | As Connect your data says. |
| 19 | Work out how to download | No page gives a download command, or the size or time of the VitalDB copy. | Docs gap | Connect your data: "then download it into that folder". I would guess `curl <url> \| gunzip > clinical_info.csv`, then write my own loop over every `.vital` file. Not tried. |
| 20 | `medomni studio data check vitaldb` on the empty folder | "package: ok", "dummy data: ok", "missing 3 listed file(s): clinical_info.csv, labs.csv, track_list.csv". Exit 1. | Smooth | As documented. |
| 21 | `medomni cache build vitaldb` and `medomni studio task build --set medomni-bench/vitaldb-v2` on the empty folder | Both: "verify: missing 3 listed file(s): ...". Exit 2. | Slow | Correct, but names neither the folder nor the next step (`download-list`). Release notes: "Error messages now tell you what to do next." |
| 22 | `medomni studio task check --set medomni-bench/vitaldb-v2`, nothing built | Five lines: "nothing built yet; run `medomni studio task build vitaldb_icu-stay@n20`". | Slow | The Commands page says a pair alone is built under `encoders` only, but this set has two arms. Following the hint should leave the set half built; `task build --set` is the command needed. Not run to the end. |
| 23 | Try VitalDB without downloading: `medomni studio dummy vitaldb --subjects 60`, connect it, build the set | Dummy data written and `data check` passes, then "build refused: vitaldb_icu-stay@n20: no patient passes the cohort (... requirements 0 ...)". | Wrong | Home: "generated records, so every command can be tried without a licence". `preview` gives 0 patients for `vitaldb_postop-anaemia@n20` too. 60 patients was my guess. |
| 24 | `medomni studio download-list vitaldb` on that dummy copy | Python traceback: "ValueError: invalid literal for int() with base 10: 'DUMMY-1'". | Wrong | Only on dummy data, but Home says every command can be tried on it. |
| 25 | `medomni studio task build --set medomni-bench/smoke-dummy` | "build refused: aireadi_cancer-history-metabolic@n20: no patient passes the cohort". | Wrong | Release notes admit it "does not build". Test your agent still offers it: "checks that the pipeline works". Commands: "generated on the fly". |
| 26 | `medomni studio task new vitaldb_my-task --dataset vitaldb`, copied from Add a task | "'vitaldb_my-task' is not a template name (lower case, digits, hyphens)". Exit 1. | Wrong | The command wants `my-task`; its help says "its id is <dataset>_<template>". The wrong form is in Add a task and in the Studio overview. |
| 27 | The same with `my-task`, and `medomni studio data new my-dataset` | Both say a clone of MedOmni is needed; `task new` also offers "your own plug-in package". | Docs gap | Add a task and Add a dataset never mention a clone. Only the release notes do. |
| 28 | `medomni plugins` and `medomni plugins --check` | All ok, exit 0. | Smooth | |
| 29 | Check the release notes: first run in about a minute, workspace warning, new run each time, `medomni dev`, help, progress | All true. Install plus first run took 45 s. With a world-readable `MEDOMNI_HOME` the warning appears with its `chmod` command. The old `medomni contracts` still works and names the new command. | Smooth | Two new VitalDB tasks: 5 templates are there. Not checked: the VitalDB corrections, the example plug-in (on GitHub), plug-in encoders. "Error messages now tell you what to do next" is only mostly true: rows 21, 24. |
| 30 | Check that the docs describe this version | Many headings still say v0.3.0, such as "Datasets in v0.3.0" and "Commands in v0.3.0". | Wrong | Tasks reference, "Tasks in v0.3.0": "3 templates on VitalDB". Further down the same page: "The 5 VitalDB templates". 5 is what is installed. |
| 31 | As a contributor: roadmap, contribute, development pipeline, commits, releases | Short and clear. I know what I can add, where it can live, when to commit and how versions are numbered. | Smooth | All links between pages resolve. |
| 32 | As a contributor: work out how to send a pull request | No page says to fork, or which branch to target. | Docs gap | Pull requests: "Anyone else / Open a pull request". The team uses `dev/vX.Y.Z` and releases merge to `main`, so I would have to guess. The clone and `uv sync` command is only in Get started, and nothing says how to get `uv`. |
| 33 | As a contributor: order of the steps for a task | Add a task puts "Open a pull request" at step 5, before its Check section and before "Have the task reviewed and signed off". | Wrong | Studio overview has the opposite order: signed off by "a named clinician and a MedOmni maintainer", then frozen "and opened as a pull request". Add a task does not say who signs or how to ask. |
| 34 | As a contributor: what happens to my commits | Two pages disagree. | Wrong | Pull requests: "They squash it into one commit and merge it." Design principles: "The history keeps each contributor's commits, with their author and date". |

## Source code read

None. The traceback in row 24 showed a few source lines; I opened no source file.

## Verdict

| Goal | Reached | Comment |
|---|---|---|
| 1. Install MedOmni | yes | One command, 24 s. |
| 2. Run a benchmark once and get a score | yes | Two commands, under 25 s, exactly as Get started says. |
| 3. Understand what happened | yes | Get started explains the run, the 0.5 and the folders; Built tasks and Scoring fill in the rest. |
| 4. Know the next step for my own agent and real data | yes | The path is clear: agent config, Harbor and Docker; then Connect your data and Rebuild a task set. Friction: the Python 3.12 need comes late, legal conditions appear on generated data, and downloading is left to the user. Not tested past the Harbor message or with real data. |

## Suggestions

Most useful first.

1. Fix `medomni studio task new vitaldb_my-task` in Add a task and the Studio overview, and say there that a clone or a plug-in package is needed.
2. Do not print data agreement conditions when the set is on generated data.
3. Say in Get started step 1 that running your own agent needs Python 3.12.
4. Give a working download command for VitalDB, with the total size.
5. Make VitalDB's dummy data build, or narrow "every command can be tried without a licence" on Home. Fix the `download-list` traceback.
6. Remove `smoke-dummy` from Test your agent, or mark it as not building.
7. Say how to fork and which branch a pull request targets. Settle the two contradictions: squash or keep commits; sign-off before or after the pull request.
8. Refuse an unknown dataset name in `bench data connect`.
9. Point "missing 3 listed file(s)" to `download-list`, and the `task check --set` hint to `task build --set`.
10. Print the run name when a run starts.
11. Replace "v0.3.0" where the page describes the current version, and correct the VitalDB template count.

## What was done about it

Added by the MedOmni team after the test, checked by hand and by the test suite, without another simulated user.

- **Fixed in 0.3.3:** rows 10, 12, 16, 21, 22, 26, 27, 30, 33, 34. Row 15: the conditions still print, now with a line saying generated data needs none. Row 25: removed from Test your agent; the set still does not build. Row 23: Home no longer promises every command.
- **Open:** rows 19 (VitalDB download command), 23 and 24 (VitalDB dummy data), 25 (`smoke-dummy`), 32 (fork and target branch).
