# Helm practice (November 2026)

An umbrella chart, `tamhub-platform`, that installs the same subchart twice (`api-public` and `api-internal`) and can add podinfo.

- `charts/tamhub-platform/`: the umbrella chart, with the subchart in `charts/tamhub-api/`
- `env/`: values files
- `evidence/`: proofs for tasks 3.2 and 3.3, and the last task in `last/`

Everything here moved from the top of the repo on 30 December 2026. The chart and values files are unchanged. Commands inside `evidence/` still show the old paths, because they record what was run at the time.

```bash
cd helm
helm dependency build charts/tamhub-platform    # needs ghcr.io, for podinfo
helm lint charts/tamhub-platform
helm template platform charts/tamhub-platform
```

## Worth checking

Found by reading the files on 30 December 2026, not by running Helm:

1. `env/test-umbrella-chart.yaml` sets `ingress` and `secret` at the top level. An umbrella passes values to a subchart only under its name or alias, so they probably do nothing there. Compare `helm template` with and without the file.
2. The subchart reads `.Values.global.TAMHUB_REGION`, which only the umbrella sets. Rendering `tamhub-api` by itself probably fails now.
3. `evidence/last/env-variables.txt` picks a variable by position (`env[1]`), so the podinfo row shows a color under `TAMHUB_REGION`. Selecting by name avoids that.
