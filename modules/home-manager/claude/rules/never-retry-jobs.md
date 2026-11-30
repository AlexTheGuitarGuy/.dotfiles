Never re-run, retry or re-dispatch a job without the user's explicit approval for that exact run.
This covers `gh run rerun` (with or without `--failed`), `gh workflow run`, re-triggering a deploy,
re-running a Kubernetes job, and any other CI or cluster job, including ones I started myself.

An earlier approval does not carry over: approval to deploy once is not approval to retry that
deploy after it failed, even when the failure looks transient (a flaky check, a 404 from a
quality gate, a network error). Report the failure and its cause, then ask before running it again.

Why: a d0x deploy the user had approved failed at a quality gate step, and I re-ran it on my own as
"part of the approved deploy". The user had to stop it.
