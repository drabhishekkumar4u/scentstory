# Required session log availability

The Masai handoff requests Claude Code session transcripts saved with `/export` under `logs/`. This is what exists, by stage of the work:

| Work | Tool | Claude Code `/export` |
|---|---|---|
| Original build of the store | Codex | None. This work was not done in Claude Code, so no export exists. No Codex transcript is presented as a Claude Code export. |
| Repair step 1: sign-in gate, order privacy, discovery-set sample stock (PR #1) | Claude Code, separate session | **Missing.** The session is not on this laptop. If it can be exported from where it ran, add it here as a genuine file. |
| Repair step 2: a separate photo for each perfume (PR #2) | Claude Code | **Available:** [`02-photos-transcript.md`](02-photos-transcript.md). Made with `/export` after `claude --resume`. One expired GitHub sign-in code was redacted, as noted at the top of the file. [`02-photos.md`](02-photos.md) is a written summary of the same session, labelled as such. |

`TEST_RESULTS.md` and `SECURITY_REVIEW.md` record QA and security checks. They are not session exports.

Do not fabricate or relabel transcripts. Add only genuine `/export` files to this folder.
