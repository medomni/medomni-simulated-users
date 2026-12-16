# Friction log: scenario 1, MedOmni 0.3.3rc1

- **Date:** 2026-12-15
- **Simulated user:** Claude Fable 5.2 (claude-fable-5-2)
- **Container:** python:3.11-slim, non-root user
- **Docs read:** index.md, get-started.md, guides/test-your-agent.md, guides/connect-your-data.md, guides/rebuild-a-task-set.md, learn/concepts.md, learn/bench/scoring.md, learn/bench/runs.md; searched (not read in full) cli/index.md, learn/architecture.md, learn/core/plugins.md for "Harbor", "PATH", "medomni plugins"

## Steps

| # | What I tried | What happened | Mark | Note |
|---|---|---|---|---|
| 1 | Home page: find where a new user starts | "New to MedOmni? Get started" is there; followed it | Smooth | index.md. |
| 2 | `pip install medomni` | Installed 0.3.3rc1 in 27 s | Smooth | get-started.md gives no time; pip printed "The script medomni is installed in '/home/user/.local/bin' which is not on PATH". |
| 3 | `medomni --version` | In a shell that does not re-read the profile: `sh: 1: medomni: not found`. In a new login shell: `medomni 0.3.3rc1` | Docs gap | get-started.md step 1 goes straight from `pip install medomni` to `medomni --version`. Nothing about a user install putting the command outside PATH, or about opening a new shell. Only pip's warning tells you. |
| 4 | `medomni bench run --agent stand-in --set medomni-bench/first-run` | Wrote workspace, dummy data for aireadi and bdsp, built 3 tasks x 20, ran 60/60, 0 failed, "done". 20.6 s | Smooth | Matches "It takes about 20 seconds" and the four bullets in get-started.md step 2. |
| 5 | `medomni bench score --set medomni-bench/first-run` | 3 rows, metric auc, score 0.500, patients 20, failed 0/20; 0.4 s | Smooth | Matches get-started.md step 3. The closing line "These scores are on generated data: they show that the set runs and scores, nothing more" is clear. |
| 6 | Understand what the score means | Table says `auc` 0.500; get-started.md says "Every score here is 0.5, because the stand-in agent gives the same answer for every patient" | Slow | get-started.md never names the metric or says 0.5 is chance; I had to open learn/bench/scoring.md ("must score at chance: AUC 0.5"). `results.jsonl` holds a flag "constant predictions" that the table does not show. |
| 7 | Look at the workspace `~/.medomni` | `workspace.yaml` (commented, readable), `dummy/` 130 MB, `cache/`, `tasks/` 35 MB, `runs/`, `results.jsonl`; 184 MB in all | Slow | get-started.md names the workspace but not its folders or its size. `workspace.yaml` lists them, so I found my way. `tasks/atomtasks/_content/` vs `tasks/atomtasks/no-perception/` I only understood after reading concepts.md ("a content folder with the answers, and one atom task per patient under each arm"). |
| 8 | Read one built task: `tasks/atomtasks/no-perception/<atom>/instruction.md` | Clear: the question, the data layout, the submission format, the time budget | Smooth | This file explained "what was built" better than any doc page; get-started.md does not point to it. |
| 9 | Read one run: `runs/<run>/runs.jsonl`, `predictions.jsonl`, `<atom>/verifier/submission.csv` | Present; submission is `cesd10_ge_10,0.5` | Smooth | Matches learn/bench/runs.md "Run folders". |
| 10 | Score again (same command) | Same 3 rows; `results.jsonl` grew from 3 to 6 lines | Slow | scoring.md says "Lines are never edited; for a repeated `run_id`, the latest line wins", so it is intended, but get-started.md says nothing and the file grows on every score. |
| 11 | Run the first run again, then score | New run folder, all 60 atoms run again (5.7 s). Score now prints 6 rows: each task twice, identical, with no column that tells the two runs apart | Wrong | runs.md: "Running it again resumes: atom tasks that already have a run are skipped"; cli/index.md: "Resumes where it stopped". It did not resume, it made a second run, also named `r1`. get-started.md: "one row per task, target, agent and arm" is no longer true after a second run. |
| 12 | `medomni --help`, `bench --help`, `bench run --help`, `bench score --help` | Short and readable | Smooth | |
| 13 | `bench run --help` says agents are listed by "`medomni plugins`"; ran `medomni plugins` | Lists commands, checks, tools, runners, metrics, arms, builders. No agents | Wrong | Help text: "an installed agent's name (`medomni plugins` lists them)". The only place I saw the agent names was the error in step 15. |
| 14 | Mistake: `--set medomni-bench/first-runn` | `no task set medomni-bench/first-runn at /home/user/.local/lib/python3.11/site-packages/medomni/_content/bench/benchmarks/medomni-bench/sets/first-runn.yaml` | Slow | Names an internal file path, does not list the sets that exist. No command I found lists task sets; the list is only in guides/test-your-agent.md. |
| 15 | Mistake: `--agent standin` | `no agent config standin (installed: stand-in, terminus-2, ...; or name a file, such as my-agent.yaml)` | Smooth | Tells you what to type. |
| 16 | Mistake: `--set first-run` and `--arm perception` | `no benchmark for 'first-run' (write <benchmark>/<set>; found: medomni-bench)`; `medomni-bench/first-run does not list arm ['perception']` | Smooth | The arm error does not say which arms the set does list. |
| 17 | `medomni bench agent new my-agent` | `wrote /home/user/my-agent.yaml` plus the next command; 0.2 s | Smooth | The file's comment says "(Run your agent guide)"; the page is called "Test your agent". The template has no `max_turns`, which the guide's example has. |
| 18 | `medomni bench run --agent my-agent.yaml --set medomni-bench/first-run`, config not filled in, no Docker | `Harbor isn't installed here (see Run your agent)`, then two "condition:" lines for aireadi and bdsp cloud routes; exit 1; an empty run folder is left in `runs/` each time | Docs gap | No page says how to install Harbor. get-started.md step 4 lists only "a model ... and Docker". Searching all docs for Harbor with install/pip/extra finds nothing. "see Run your agent" names a page that does not exist. The placeholder `model: <provider>/<model>` was not rejected. One "condition" line reads "BDSP's written approval for cloud models (Bosong, 2026-11-10)", which looks like an internal note. |
| 19 | `medomni bench score --set medomni-bench/first-run --agent stand-in` (form given in test-your-agent.md step 3) | `medomni bench: error: unrecognized arguments: --agent stand-in` | Wrong | guides/test-your-agent.md: "`medomni bench score --set medomni-bench/v1 --agent my-agent`". `bench score --help` has only `--set`. |
| 20 | `medomni bench score --set medomni-bench/first-run --force` | `error: unrecognized arguments: --force` | Wrong | learn/bench/scoring.md: "`medomni bench score --force` rescores under the current version". |
| 21 | `medomni studio progress <finished stand-in run>` | Every atom `0/1`, `TOTAL 0/60 atoms` for a run that finished 60/60 | Wrong | test-your-agent.md: "for a detailed live view, run `medomni studio progress <run>`". It reports nothing finished for the stand-in run. |
| 22 | Next step for real data, open dataset: `medomni studio download-list vitaldb` (connect-your-data.md step 1) | `dataset 'vitaldb' has no path in the workspace config (datasets.vitaldb.path)` | Wrong | connect-your-data.md puts `download-list` (step 1) before `bench data connect --path` (step 2), but step 1 fails until step 2 is done. The error does not name the command that fixes it. |
| 23 | `medomni studio task build --set medomni-bench/vitaldb-v2` with no data connected | Python traceback ending `medomni.core.workspace.WorkspaceError: dataset 'vitaldb' has no path in the workspace config` | Slow | I skipped the steps on purpose, so the failure is expected, but it is a raw traceback and does not say "run `medomni bench data connect vitaldb --path ...`". |
| 24 | Read the path to my own agent (get-started.md step 4, test-your-agent.md) | Config fields are well explained; route conditions are explained | Docs gap | Missing: how to install Harbor (step 18); what `scaffold` values exist besides `terminus-2`; a worked local-model example (`route: local` with `api_base`) although get-started.md offers "a local model server"; what a run on first-run costs or how long it takes. |
| 25 | Read the path to real data (get-started.md step 5, connect-your-data.md, rebuild-a-task-set.md) | Order is clear: get access, download, connect, check, cache build, task build, task check, run | Smooth | Apart from step 22. No disk size or build time is given for VitalDB, the one dataset a user without credentials can try. |

## Source code read

None.

## Verdict

| Goal | Reached | Comment |
|---|---|---|
| 1. Install MedOmni | yes | 27 s. One trap: the command is not on PATH in the shell you installed from, and the docs do not say so. |
| 2. Run a benchmark once and get a score | yes | Two commands, 21 s and under 1 s, exactly as get-started.md says. |
| 3. Understand what was built, what was run, what the score means, where the files are | yes | Mostly from the command's own output, `workspace.yaml` and a built `instruction.md`, not from get-started.md. The meaning of 0.5 (AUC at chance) needs scoring.md. |
| 4. Know the next step for my own agent and for real data | no | Real data: yes, the path is clear. Own agent: no. The run needs Harbor and no page says how to get it; the scoring command the guide gives (`--agent`) does not exist. |

## Suggestions

1. Say how to install Harbor, in get-started.md step 4 and test-your-agent.md "Before you start", and make the error name the install command and the real page title.
2. Fix the commands the docs give that the CLI refuses: `bench score --agent` (test-your-agent.md) and `bench score --force` (scoring.md).
3. Make "run again" match the docs: either resume, or say that each call is a new run; and give the score table a column (run or repetition) so repeated runs are not identical rows.
4. In connect-your-data.md, put `bench data connect` before `download-list`, or let `download-list` take `--path`.
5. After `pip install medomni`, add one line: if `medomni` is not found, add `~/.local/bin` to PATH or open a new shell.
6. In get-started.md step 3, say the metric is AUC and 0.5 is chance; add a short "what is in the workspace" list and point to one atom task's `instruction.md`.
7. Add a command that lists task sets and agents, and fix the help text that says `medomni plugins` lists agents. On a misspelled set, list the sets.
8. Make `studio progress` report a finished stand-in run correctly, or say it does not apply to it.
9. Replace tracebacks for "dataset not connected" with one line that names `medomni bench data connect`.
10. Do not leave an empty run folder when a run is refused before it starts.
