# MedOmni Simulated Users

Can a new user get started with [MedOmni](https://github.com/medomni/MedOmni) from the docs alone? An AI agent plays the new user, and we publish every place it gets stuck.

This tests MedOmni and its docs. It doesn't test agents, models or medical skill.

## Results

| Version | Goals reached | Blocked | Wrong | Log |
|---|---|---|---|---|
| 0.3.3rc2 | 4 of 4 | 0 | 9 | [Read](logs/0.3.3rc2/scenario-1.md) |
| 0.3.3rc1, after fixes | 3 of 4, 1 partly | 0 | 3 | [Read](logs/0.3.3rc1/scenario-1.md) |
| 0.3.3rc1 | 3 of 4 | 0 | 5 | [Read](logs/0.3.3rc1/scenario-1-before-fixes.md) |

"Wrong" means the docs or the output were incorrect. The fixes are noted with the logs. The final 0.3.3 has not been tested yet.

## How it works

1. The simulated user starts in a clean container, with no memory of earlier tests.
2. It gets a [scenario](scenarios/): who it is and what it wants.
3. It reads [medomni.ai](https://medomni.ai) and tries to reach its goals.
4. It writes a [friction log](friction-log.md), with one mark for each step.

| Mark | Meaning |
|---|---|
| Smooth | Worked as the docs said |
| Slow | Worked, but needed guessing or several tries |
| Blocked | Could not continue without help |
| Docs gap | The docs did not say what was needed |
| Wrong | The docs or the output were incorrect |

A scenario passes when nothing is Blocked or Wrong.

## Rules

- **Read only the docs.** Needing the source code counts as a problem.
- **Use no patient data.** Only generated data.
- **Hide nothing.** Every problem goes in the log.

## Scenarios

| # | The user has | The user wants |
|---|---|---|
| [1](scenarios/1-try-once.md) | No data | To try MedOmni once, in one sitting |

Five more are planned in the [product plan](https://medomni.ai/project/product-plan/).

## Run it yourself

You need Docker and an AI agent that can run commands.

```bash
sh run.sh 0.3.3
```

It starts the container and prints what to give your agent. To test a version that isn't on PyPI yet, add the folder that holds its wheel:

```bash
sh run.sh 0.3.4rc1 /path/to/wheels
```

## What it can't tell you

A simulated user is more patient than most people. If you got stuck somewhere it didn't, please [open an issue](https://github.com/medomni/MedOmni/issues).

## Licence

Apache-2.0, the same as MedOmni.
