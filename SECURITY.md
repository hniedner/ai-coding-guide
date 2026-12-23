# Security policy

## Report in private

Open the **Security and quality** tab of this repository and choose **Report a vulnerability**. Only you and the
owner see the report until an advisory is published. Please do not open a public issue for it.

Say what you found, in which file, and how to reproduce it. Do not copy a working secret into the report: say where
it is.

## What counts

This repository is a guide and a starter kit that readers copy. A vulnerability here is anything that would make
their copy less safe than the guide says:

- a workflow of the kit that can publish, release or write without the approval it claims to need
- a way for text from outside (an issue, the title or branch name of a pull request, a web page) to run as a command in
  a workflow or a script. That CI runs the code of a pull request, with read access only, is intended
- a secret, or a way to reach one, in the repository or in what it publishes
- advice in the guide that leads to an unsafe setup when a reader follows it as written

## What does not

- **A way past the agent guard** (`.claude/hooks/guard.sh`). It is a guard against mistakes, not a security
  boundary, and the guide says so. Open a public issue. A way that the guard can reasonably stop becomes a planted
  fault.
- **A check of the gate that a fault gets past** without any of the effects above. Open a public issue: it becomes a
  planted fault once the gate catches it.
- **The sample code** in `src/records`. It stands in for your code and is not meant to be deployed.

If one of these also has an effect listed under "What counts", or lets a secret through the secret scan, or if you are
not sure, report it in private.

## What you can expect

One person maintains this repository, so expect an answer within days, not hours. If the report is confirmed, the work
stays private until it is published together: a fix, a planted fault where a check can catch it, an advisory, a release
whose notes name the fix, and credit to you if you want it. If it is not a vulnerability, an answer that says why, and
with your consent a public issue.

Supported are the current state of `main` and, once there is one, the latest release. Fixes are not carried back to
older versions.
