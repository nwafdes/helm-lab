# Helm and Kubernetes lab

My practice repo: finished Helm work, and Kubernetes labs on the way to expert.

| Where | What |
|---|---|
| [k8s/PROGRESS.md](k8s/PROGRESS.md) | Where I am, every lab so far, and the next one |
| [k8s/SKILLS.md](k8s/SKILLS.md) | What I'm good at, what's improving, what I need to learn |
| [k8s/ROADMAP.md](k8s/ROADMAP.md) | The path from here to expert |
| [k8s/labs/](k8s/labs) | One folder per lab |
| [k8s/questions/](k8s/questions) | Questions to test myself with |
| [k8s/STANDARD.md](k8s/STANDARD.md) | How any agent coaches me |
| [helm/](helm) | The Helm charts, values and proofs from November 2026 |

## Doing a lab at home

On the control plane:

```bash
git pull
bash k8s/labs/lab-NN-name/setup.sh            # start it, or reset it
bash k8s/labs/lab-NN-name/setup.sh cleanup    # remove it
```

Read `brief.md` in the lab's folder first. The script shows the current cluster and goes on only after I type `lab`.

Then I open my agent in this repo and say one of these:

- **"next lab"**: it reads the record and gives me the open lab, or builds the next one.
- **"hint"**: one hint, not the answer.
- **the flag, or what stopped me**: it checks it, explains, and updates this repo.

## Spoilers

Every `.b64` file holds answers or plans for a lab, encoded so I don't read one by accident. To read one on purpose: `base64 -d FILE`. A lab's `result.md` and `setup.sh` give the cause away too, so I leave them closed until it's solved.
