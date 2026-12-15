# MedOmni user test

Scenarios that test [MedOmni](https://github.com/medomni/MedOmni) as a new user would meet it. A dummy user, an AI agent, works through one scenario with only the public docs and writes down where it gets stuck.

## Rules

1. **Clean environment.** A fresh container, with no memory of earlier runs.
2. **Public docs only.** The dummy user reads [medomni.ai](https://medomni.ai) and nothing else. Each time it has to read MedOmni's source code, that is a finding.
3. **Dummy data only.** No licensed record is ever given to a dummy user.
4. **Pinned version.** Each log names the MedOmni version it tested.

## Run a scenario

```bash
sh run.sh 0.3.3
```

It starts a clean container and prints the brief to give the agent: the scenario, the rules and the log to fill in. The agent runs every command inside the container. Docker is needed on the host.

To test a version before it is on PyPI, pass a folder holding its wheel:

```bash
sh run.sh 0.3.3rc1 /path/to/wheels
```

## Scenarios

| # | Holds | Wants | File |
|---|---|---|---|
| 1 | No data | To try MedOmni once, in one sitting | [scenarios/1-try-once.md](scenarios/1-try-once.md) |

Scenarios 2 to 6 of MedOmni's [product plan](https://medomni.ai/project/product-plan/) are not written yet.

## The friction log

One row per step, with one mark. The template is [friction-log.md](friction-log.md); finished logs are in `logs/<version>/`.

| Mark | Meaning |
|---|---|
| Smooth | Worked as the docs said |
| Slow | Worked, but needed guessing or several tries |
| Blocked | Could not continue without help |
| Docs gap | The docs did not say what was needed |
| Wrong | The docs or the command output were incorrect |

A scenario passes when its log has no Blocked and no Wrong step.

## Licence

Apache-2.0, as MedOmni.
