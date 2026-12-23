---
name: git-push-access-and-credentials
description: Use when a run must push to or read from GitHub repositories (intake, release, delivery), when a push, fetch or clone is refused or fails with a credential or proxy error, when a token or PAT appears in chat, or when a command line would contain a credential.
---

# Git push access and credentials

Recurred 5+3+3+2 times; High severity because credentials leak and runs stall at the last step.

## Rules
1. Build every repository URL from the user-supplied owner/repo pair; compare it character for character (`git ls-remote <url>` exits 0 before cloning).
2. At intake, for every repository the run writes: call `add_repo` with access `push` if the tool exists, then run `git push --dry-run origin HEAD:refs/heads/probe`. Report each result in the first message and ask the owner for every missing grant at once.
3. Never put a credential in a URL, argument, header, repository file or user-facing output. Use the credential client over standard input.
4. On a push failure read the error text. If it names the proxy or the authorized repository set, do not request or retry with tokens: say the repository must be attached to the session, or switch to the manual-upload path.
5. If a PAT is unavoidable, say up front it will be needed again, plan pushes for one use, and ask for revocation at the end. Do not purge it before the last push.
6. Before concluding a token is bad, list names (never values) of `GIT_*`, `GH_*`, `GITHUB_*` variables and retry with them unset.
7. If `github.com` transport is blocked, probe `api.github.com` and `codeload.github.com` separately before declaring the rollout impossible.
8. If a knowledge or lessons store returns 404 on a guessed name, search the owner's repositories (including private) and ask the human; do not proceed with an empty store.
9. Re-read `default_branch` from the API after the first push and again immediately before any step that depends on it; never infer it from a probe made while the repository was empty.
10. Probe every kind of ref operation the plan relies on at the start, one per kind: a branch push, its deletion, a tag push and a pull request through the REST route. Record each refusal in DEVIATIONS.md before the plan needs it. If deletion is refused, push probe content to the generation branch as a commit that a later commit reverts, and list every probe ref left behind.
11. After fetching an upstream commit into a shallow clone, deepen it (`git fetch --depth=<n> <remote> <sha>`) until `git rev-list --count <sha>` equals the upstream history length, before any push that contains a merge of it; `git push --dry-run` does not catch the rejection.
12. Before planning a local spike that builds or runs a cloned third-party project, record in the round log that it may be refused and give the spike a CI route from the start.

## Detection
- `git grep -nE 'github_pat_[A-Za-z0-9_]{20,}|ghp_[A-Za-z0-9]{20,}'` and `grep -r github_pat_ .git/config` are empty.
- `git ls-remote origin` succeeds before the final step.
- Count of token requests to the human after the first proxy error is 0.

Sources: L-20261103T231200Z-credentials-in-command-lines, L-20261009T193602Z-proxy-repo-authorization-blocks-push, L-20261102T232340Z-push-refused-after-add-repo-app-not-installed-on-repo, L-20261009T191700Z-pasted-tokens-failed-three-ways-and-add-repo-gave-read-only-on-the-target, L-20261009T123014Z-pat-purged-before-push-needed-again, L-20261009T193603Z-ambient-git-config-breaks-fetch, L-20261022T120000Z-store-not-found-ask-human, L-20261102T085622Z-git-transport-blocked-use-git-database-api, L-20261130T165500Z-default-branch-assumed-from-empty-repo, L-20261104T014500Z-credentials-in-command-lines, L-20261210T182100Z-probe-branch-cannot-be-deleted, L-20261217T160100Z-session-cannot-push-tags-or-use-graphql, L-20261211T154500Z-shallow-import-push-rejected, L-20261210T182000Z-third-party-build-refused.
