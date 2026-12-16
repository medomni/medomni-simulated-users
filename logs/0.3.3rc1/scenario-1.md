# Friction log: scenario 1, MedOmni 0.3.3rc1

- **Date:** 2026-12-15
- **Simulated user:** Claude Fable 5.2 (claude-fable-5-2)
- **Container:** python:3.11-slim, non-root user
- **Docs read:** index.md, get-started.md, guides/test-your-agent.md, guides/connect-your-data.md, guides/rebuild-a-task-set.md, learn/concepts.md (first half); searched only: cli/index.md, learn/bench/scoring.md, learn/bench/runs.md, reference/datasets.md

## Steps

| # | What I tried | What happened | Mark | Note |
|---|---|---|---|---|
| 1 | Find where to start from index.md | "New to MedOmni? Get started" link is there | Smooth | The "Who it is for" table comes first and points to Add a task / Rebuild a task set; the Get started line is below it. |
| 2 | `pip install medomni` | Installed in 23 s; pip warned `~/.local/bin` is not on PATH | Smooth | get-started.md gives no time for the install. |
| 3 | `medomni --version` | Same shell: `medomni: not found`. New login shell: `medomni 0.3.3rc1` | Smooth | The doc sentence "If the shell says `medomni: not found` ... open a new shell" was exactly right. |
| 4 | `medomni bench run --agent stand-in --set medomni-bench/first-run` | Wrote workspace, dummy data for aireadi and bdsp, built 3 x 20, ran 60, `done`. 19 s | Smooth | Doc says "about 20 seconds". Output says "built 20 atoms"; get-started.md never uses the word "atom" before step 4 ("every atom task"), and says "patients". |
| 5 | `medomni bench score --set medomni-bench/first-run` | 3 rows, AUC 0.500, 20 patients, 0/20 failed; under 1 s | Smooth | Matches "one row per task, target, agent and arm". Closing line "These scores are on generated data ..." is clear. |
| 6 | Open one `instruction.md` under `~/.medomni/tasks/atomtasks/no-perception/` | Path as the doc says; 60 folders, one per patient | Slow | The instruction lists 15 families with files "under `refs/...`", but the task folder has no `refs/` folder (only `data/tables`, `references.jsonl`). get-started.md does not say where those files are or that they are mounted at run time. I could not tell what evidence the task really holds. |
| 7 | Look at the rest of `~/.medomni` | `workspace.yaml`, `dummy/` (130 MB), `cache/`, `tasks/`, `runs/`, `results.jsonl`; 184 MB in all | Docs gap | get-started.md names only `tasks/...` and `runs/`. It does not mention `results.jsonl`, `cache/`, `dummy/`, `tasks/atomtasks/_content`, or that the first run takes about 180 MB. Each run folder holds `runs.jsonl`, `predictions.jsonl` and `<atom>/verifier/submission.csv`; only `runs.jsonl` is described (in test-your-agent.md). |
| 8 | Run the first run a second time, score again | 6 s; new run folder; score table has 6 rows, one block per run | Smooth | As the doc says: "Running the set again makes a new run, with its own rows in the score table." |
| 9 | Check `results.jsonl` after scoring three times | 3, then 9, then 15 lines: every score call appends all rows again | Slow | The output says "6 score rows written to results.jsonl", which reads as if the file holds 6. The rule "for a repeated `run_id`, the latest line wins" is only in learn/bench/scoring.md, not where a new user looks. |
| 10 | `medomni bench score --set ... --agent stand-in` (form in test-your-agent.md) | Same table | Smooth | |
| 11 | Compare score table with test-your-agent.md "Check" | Table columns: task, target, agent, arm, run, metric, score, patients, failed | Wrong | test-your-agent.md: "Each row has the score, patient count, failure rate, cost and encoder use." The printed table has no cost and no encoder-use column. |
| 12 | `medomni --help`, `bench --help`, `bench run --help`, `bench score --help` | Short and clear | Slow | `bench run --help` shows `[--arm <arm>]` once; test-your-agent.md and cli/index.md say it is repeatable (`--arm encoders --arm no-perception`). Repeating works. Repeating the same arm twice silently makes two runs. |
| 13 | Misspelled set: `--set medomni-bench/first-runn`; `--set first-run` | "no task set ... (in medomni-bench: first-run, modality-ladder, smoke-dummy, v1, vitaldb-v2)"; "no benchmark for 'first-run' (write <benchmark>/<set>; found: medomni-bench)" | Smooth | Both tell me what to type. |
| 14 | Misspelled agent: `--agent standin` | "no agent config standin (installed: stand-in, terminus-2, terminus-2-astra, ... ; or name a file, such as my-agent.yaml)" | Slow | The message is helpful, but it lists nine `terminus-2*` installed agents that no doc page I read mentions. I do not know what they are or whether I may use them. |
| 15 | Wrong arm: `--arm encoders` on first-run | "medomni-bench/first-run does not list arm ['encoders']" | Slow | Does not say which arms the set does list. Prints a Python list. |
| 16 | `bench score --agent nobody` | "no runs of medomni-bench/first-run by nobody under /home/user/.medomni/runs" | Smooth | |
| 17 | `medomni studio progress <run>` on my finished run | Every atom shows `0/1`; last line `TOTAL 0/60 atoms · $0.00` | Wrong | The run finished 60/60 and was scored. For a stand-in run the progress view reports nothing finished. Docs (test-your-agent.md, cli/index.md) only describe it as a live view; they do not say it does not work on stand-in or finished runs. I had to find the run name with `ls ~/.medomni/runs`; the score table shows only the time stamp part. |
| 18 | `medomni bench agent new my-agent` | "wrote /home/user/my-agent.yaml / fill it in, then: medomni bench run --agent my-agent.yaml --set <benchmark>/<set>" | Smooth | The file has placeholders (`<provider>/<model>`) and no `max_turns`, unlike the filled example in test-your-agent.md; the field table covers them. |
| 19 | `medomni bench run --agent my-agent.yaml --set medomni-bench/first-run` (no Harbor, no Docker, no key) | Exit 1: "this agent runs in Harbor, and the `harbor` command isn't installed here. Install it (`pip install harbor`) and make sure Docker is running; see the Test your agent guide" | Smooth | Refusal is clear and matches get-started.md step 4. It did not complain about the unfilled placeholders, so I do not know what it checks first. |
| 20 | Read the lines printed after that refusal | "condition: aireadi, cloud route: a HIPAA business associate agreement between the vendor and your institution; never for model training" and "condition: bdsp, cloud route: BDSP's written approval for cloud models" | Docs gap | get-started.md step 4 tells me to run my cloud agent on `first-run`, which is generated data with "no patient values". Neither get-started.md nor the output says whether these conditions apply to dummy data. A new user cannot tell if step 4 is allowed with a cloud key. |
| 21 | Judge whether step 4 (own agent) is clear from the docs | Needs: model, Docker, Harbor (`pip install harbor`), config, exported key | Slow | get-started.md says to run my agent on `first-run`; test-your-agent.md "Before you start" asks for "the task set built from your data" and its example runs on `medomni-bench/v1`. Unclear whether first-run is enough for a first own-agent try. `scaffold: terminus-2` is "the Harbor agent that drives the model" with no list of other values. No time or cost estimate for 60 atom tasks with "20 minutes of agent time" each. |
| 22 | `medomni bench data connect vitaldb --path /home/user/data/vitaldb` (folder not made yet) | "/home/user/data/vitaldb is not an absolute path to a folder" | Slow | The path is absolute; it just does not exist. The doc does say "an existing folder". After `mkdir` it worked: "vitaldb: /home/user/data/vitaldb". The dataset id `vitaldb` is not written anywhere in connect-your-data.md (examples use `mimic-iv` only); I guessed it. |
| 23 | `medomni studio download-list vitaldb` | "index table clinical_info.csv is not on disk ...; download the index first" then 3 lines: `https://api.vitaldb.net/cases  clinical_info.csv  gunzip` ... | Docs gap | Behaves as the doc says. But no page gives a command to do the download: the user must write their own fetch and gunzip loop from a tab-separated list. For the one open dataset, a copy-paste download command is missing. No size or time for VitalDB is given. |
| 24 | `medomni studio data check vitaldb` with no data | "package: ok / dummy data: ok / your copy: 1 problem(s) / verify: missing 3 listed file(s): clinical_info.csv, labs.csv, track_list.csv"; exit 1 | Smooth | As connect-your-data.md "Check" says. |
| 25 | `medomni cache build vitaldb` with no data | "medomni cache build: verify: missing 3 listed file(s): ..."; exit 2 | Smooth | |
| 26 | `medomni studio task build --set medomni-bench/vitaldb-v2` with no data | Python traceback ending `medomni.core.loading.readers.LoadError: verify: missing 3 listed file(s): ...` | Wrong | Same cause as step 25, but shown as a raw traceback instead of a one-line message. |
| 27 | `medomni bench run --agent stand-in --set medomni-bench/vitaldb-v2` with nothing built | "15 problem(s) in the built tasks; nothing ran: contract files: vitaldb_icu-stay@n20: no content.json ..." | Slow | It refuses correctly but does not say "build the set first with `medomni studio task build --set ...`". For first-run, `bench run` built the tasks itself; get-started.md does not say that this only happens for first-run. |
| 28 | Judge the real-data path from the docs | get-started.md step 5 -> connect-your-data.md -> rebuild-a-task-set.md; order worked | Slow | `cache build` is step 4 of connect-your-data.md and again step 1 of rebuild-a-task-set.md. rebuild-a-task-set.md uses only `mimic-iv` / `v1` in examples. Running VitalDB with encoders needs a further page I did not need to open. After connecting vitaldb, first-run still worked. |
| 29 | Understand the terms in the output (arm, atom, target, `@n20`, `r1`) | Found in learn/concepts.md and test-your-agent.md | Slow | get-started.md uses "arm", "target" and "atom task" without a line of explanation; the run name `...--r1--...` and `@n20` are not explained there. concepts.md opens with Projects / Core / Bench before the terms a first-run user meets. |

## Source code read

None.

## Verdict

| Goal | Reached | Comment |
|---|---|---|
| 1. Install MedOmni | yes | One command, 23 s. The PATH hint in the docs was needed and correct. |
| 2. Run a benchmark once and get a score | yes | Two commands, 19 s and under 1 s, as promised. |
| 3. Understand what happened | partly (yes for run and score, no for the built task) | The score and its meaning are clear. What a built task holds is not: `instruction.md` points to `refs/` files that are not in the folder, half the workspace folders are unexplained, and `studio progress` shows 0/60 on a finished run. |
| 4. Know the next step for own agent and real data | yes | The pages and their order are clear and the commands fail with useful messages. Gaps: whether a cloud agent may run on first-run given the printed dataset conditions, no download command for VitalDB, and no cost or time estimate. |

## Suggestions

1. In get-started.md step 3, add a short "what is in `~/.medomni`" list (dummy, cache, tasks, runs, results.jsonl, sizes) and say where the `refs/` files named in `instruction.md` are.
2. Say in get-started.md step 4, and in the run output, whether the dataset route conditions apply to dummy data.
3. Give a copy-paste way to fetch what `download-list` prints, at least for VitalDB, with its size.
4. Make `medomni studio progress` show finished counts for a finished or stand-in run, or say in the docs and output that it does not.
5. Fix test-your-agent.md "Each row has ... cost and encoder use", or add the columns.
6. Turn the `studio task build` traceback into the one-line message `cache build` gives; make `bench run` on an unbuilt set name the build command.
7. List the arms in the "does not list arm" error; say "folder does not exist" in `data connect`; show `--arm` as repeatable in `--help`.
8. Write the dataset ids (`vitaldb`, `mimic-iv`, `aireadi`, `bdsp`) in connect-your-data.md.
9. Explain "arm", "target", "atom" in one line each in get-started.md; document or hide the installed `terminus-2*` agents.
