---
name: contribute
description: The user's rules for contributing to a code repo - branch names, commit messages, sign-off and signing, and when to commit, push or open a pull request. Use before creating a branch, committing, pushing or opening a pull request in any repo except cradle (the chezmoi repo has its own flow), including when the user asks for "a PR" or "a branch with the change".
---

# Contributing to a repo

The user's rules (set 2026-12-03, simplified 2026-12-04). Code agents don't
commit, push or change branches; the main session does, with these rules.
Not for the cradle repo (its CLAUDE.md's "Making a change") or scheduled
backup commits such as `vault-sync`'s.

## Names and messages

Follow the repo's contributing guide when it has one (`CONTRIBUTING.md` at
its root, under `.github/` or `docs/`, or one its README or CLAUDE.md points
to). Without one, use [Conventional Commits](https://www.conventionalcommits.org):
branch `<type>/<short-kebab-description>`, message `<type>(<scope>): <subject>`.
Check the repo's history for its scopes and for which type a kind of change
gets (a repo's CLAUDE.md or its agent may say, e.g. membership changes are
`chore`).

## Sign-off and signing

- Write the `Signed-off-by: <name> <email>` line (`git config user.name`
  and `user.email` in that repo) into the message yourself, before any
  other trailer such as `Co-Authored-By`; `git commit -s` would put it after
  them.
- git signs every commit already (`commit.gpgsign`, an SSH key per
  identity). After committing, check `git log -1 --format='%G? %(trailers)'`:
  `G` and the sign-off line. If it isn't `G`, stop and report it.

## One preview, one answer

Make the change, then show everything in one message and wait:

1. the branch name;
2. the diff (`git diff`, or a summary with the key hunks for a long one);
3. the full commit message, which is also the pull request's title (the
   subject) and body (the rest, nothing added).

Leave out what the user gave exactly. Ask how far to go: commit; commit and
push; or commit, push and open the pull request. Do exactly that much.
Never open a pull request unless the user asks for one. If they change
anything, show only what changed and ask again.

After pushing or opening the pull request, give its link and the commit's
short hash.
