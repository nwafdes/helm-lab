# Lab 04 result

- **Date:** 30 December 2026
- **Result:** solved with help, right flag
- **Hints:** 3. Two on why `/cart` matched too much, one on which group the rewrite uses
- **Time:** not said

**In the learner's words:** the main difficulty was "how to know what the application is listening for". Didn't know that `rewrite-target` changes the path: "Until now, I don't understand the concept of it." Asked what the parentheses, `$2` and `$3` mean, and whether `use-regex` is the normal regex.

**What it shows**

- Three new concepts at once: finding an app's paths, capture groups with rewrite, and regex reaching the whole hostname. All were explained on 30 December, and none has been checked since.
- Tested the pod with the outside path, got a 404, and took it to mean the Ingress wasn't at fault. The Ingress changes the path, so that test can't show it *(inferred)*.
