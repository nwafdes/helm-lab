# Lab 05 result

- **Date:** 30 December 2026
- **Result:** solved with help, right flag
- **Hints:** none from the agent. Took the regex from Google's AI, after describing what it had to do
- **Ran on a cluster:** yes, by the learner on the home lab, behind ingress-nginx
- **Time:** not said

**In the learner's words:** "tricky, to be honest". "I understood from the config map that this deployment is listening on this path, and I need to replace this with that." On the rewrite: you put the right path and annotation, "so the backend sees something else". Knew that `site` and `map` could share one Ingress, and chose to keep them apart.

**What it shows**

- Found the paths the apps serve by reading the nginx routes in their ConfigMaps, with no hint. In lab 04 this was the main difficulty.
- Explained in their own words what `rewrite-target` does. Put each rewrite in its own Ingress, so it touched nothing else.
- Didn't write the regex alone. The missing step is reading and writing the groups, not the idea of a rewrite *(inferred)*.
- `/map` was given an end, so it didn't catch `/mapmakers`. The regex came from AI, so this doesn't show that they know why it was needed *(inferred)*.
- Didn't answer the brief's question about asking the `tickets` Service directly. It is under Waiting for the learner.
