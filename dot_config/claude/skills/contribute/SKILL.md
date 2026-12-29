---
name: contribute
description: The user's rules for contributing to a code repo - branch names, commit messages, sign-off and signing, when to commit, push or open a pull request, when to stack pull requests, which reviewers to request, and showing PR comments before posting. Use before creating a branch, committing, pushing, opening a pull request or posting a comment or review on one in any repo except cradle (the chezmoi repo has its own flow), including when the user asks for "a PR" or "a branch with the change".
---

# Contributing to a repo

The user's rules (set 2026-12-03, simplified 2026-12-04; one commit per
pushed branch and tests in every preview 2026-12-09; separate pull
requests unless the order matters 2026-12-17). Code agents don't
commit, push or change branches; the main session does, with these rules.
Not for the cradle repo (its CLAUDE.md's "Making a change") or scheduled
backup commits such as `vault-sync`'s.

## Names and messages

Every commit follows **Conventional Commits, with a 50-character summary
line in the imperative and the body wrapped at 72** (the user's rules,
2026-12-10, word for word: "Always follow proper commit standards.",
"Conventional commit standards should cover everything, including the
subject line length", "Subject lines capped at 50 characters, Body lines
wrapped at 72 characters. That's from conventional commit" and "Include
the imperative mood as well"; cradle's CLAUDE.md, "Commits and releases", has the
details).
[Conventional Commits](https://www.conventionalcommits.org) sets the
format: `<type>(<scope>): <summary>`, a blank line, the body, then
footers (the sign-off and attribution lines below are footers). The
limits are the usual Git convention, not part of that spec: the summary
line, `<type>(<scope>): ` included, is at most 50 characters, and every
body and footer line at most 72 (a line with no spaces, such as a long
URL, may run over). The summary's description is in the imperative mood
("add", "fix", "remove", not "added" or "adds"). Where the repo's
contributing guide (`CONTRIBUTING.md` at its root, under `.github/` or `docs/`, or one its README or CLAUDE.md
points to) or its own commit lint is stricter, follow that; the preview's
point 0 ("One preview, one answer") reads them first and names each rule
that wins. Branches are
`<type>/<short-kebab-description>`, with no issue ID in them.

`build` (the build system, packaging, dependencies) and `ci` (pipelines
and their config) are both types, each for its own part ("Allow ci and
build, those are two distinct parts of shipping code", the user's rule,
2026-12-15).

When the work has a Linear issue, the message carries it as a
`Refs: <ISSUE-ID>` footer, never in the branch name ("Branch names in my
contribute skill are accurate. The linear ID should be linked as part of
the body.", the user's rule, 2026-12-15). Use the issue's ID as it is
now: after triage moves an issue to another team, its new one (e.g.
`INFRA-3`, not the original `ISE-` one).

**Footer order doesn't matter; content and context do** ("I don't know
if I care much about the order, I mostly care that the information is
there.", 2026-12-15, and "Update the guides to match the rule. I don't
care about order, I care about context and content", 2026-12-17, the
user's rules). Footers may come in any order. What counts is that each
one is there and right: the `Refs:` line with the issue's current ID, a
sign-off matching the commit's author, and the attribution lines the
session gives. The body gives the context: why the change is made, not
only what it does. Only a repo whose own commit lint enforces an order
gets that order.

Check the repo's history for its scopes and for which type a kind of change
gets (a repo's CLAUDE.md or its agent may say, e.g. membership changes are
`chore`).

## Commit body

The body is structured, not paragraphs of prose ("the commit messages
are good in terms on information and content, but the format is
unappealing", then, on the format below, "Hand it off and make it
stick.", the user's rule, 2026-12-17). The same text is the pull
request's description (preview point 6), so it's plain-text-friendly
markdown: `- ` bullets, backticks for code, paths and check names,
labelled lines, and a blank line between labelled one-line facts so
GitHub doesn't run them together; no headings or bold, which `git log`
shows as clutter ("I still want the markdown formatting because it
makes it easier to read for the reviewers.", the user's rule,
2026-12-29).

1. **The first paragraph says why,** in 2–3 lines.
2. **Labelled sections follow, as needed:** `Removed:`, `Changed:`,
   `Kept:` and `Not changed:`, each alone on its line, holding `- `
   bullets. A bullet's wrapped lines are indented two spaces.
3. **One-line facts go on their own labelled line,** such as
   `Plan: no changes (...)` or `Recovery: ...`, not in the middle of a
   paragraph.
4. **`Tests:` is always a bulleted list,** one bullet per suite or check
   with its result.
5. **Footers come last** (`Refs:`, `Signed-off-by:`, `Co-Authored-By:`).
6. **Aim for about 25 lines of body.** The commit says what changed and
   why, and doesn't repeat what the diff shows. The exhaustive inventory
   (every file touched, every reworded comment, edge cases) never goes
   in the commit. For a large change it follows the body in the pull
   request's description, where markdown renders, in addition to the
   body, never in place of it, as a reference for reviewers' due
   diligence; an everyday change has none ("For large scale changes
   like PR #62 the full inventory is useful in the description, but
   should still be kept out of the commit. It is more of a reference
   point for reviewers to do their due dilligence. It is overkill for
   your every day changes.", the user's rule, 2026-12-17; "For larger
   PRs the PR description should also include a markdown inventory
   list; that should be in addition to, not replacing.", 2026-12-29).

```
chore: remove undeployed cloud and cluster code

Only the AWS dev environment is deployed. The second cloud's tree,
the token service and the cluster-era modules deploy nothing but cost
every PR 6 of 17 test jobs and a lint baseline.

Removed:
- the second cloud's tree, the token service and its module
- cluster-era modules: the cluster, its load balancer controller
  and the apps that ran on it

Kept:
- `modules/dev-box`: its security group is live

Plan: no changes (the `.tf` edits are comments and descriptions only).

Tests:
- `tests/docs` (new): links resolve, removed code stays gone
- the test runner 7/7, `tflint` and `actionlint` pass

Refs: ABC-5
Signed-off-by: A Person <person@example.com>
```

## Sign-off and signing

- Every commit carries a `Signed-off-by: <name> <email>` line matching
  its author (`git config user.name` and `user.email` in that repo).
  `git commit -s` or a line written into the message by hand are both
  fine, wherever it lands among the footers.
- git signs every commit already (`commit.gpgsign`, an SSH key per
  identity). After committing, check `git log -1 --format='%G? %(trailers)'`:
  `G`, the sign-off with the author's name and email, and the `Refs:`
  line when there's an issue. If it isn't `G`, stop and report it.

## Separate pull requests unless the order matters

"Can we not stack additional PRs that way I can merge as needed with
approvals?" and "This rule should be situational based. Sometimes
stacking makes sense when work has to follow a specific order. When work
is not required to follow a specific order, it doesn't make sense" (the
user's rule, 2026-12-17, after a stacked pull request was squash-merged
into the branch below it instead of the default branch, so its own
commit and its own approval were lost).

- **Independent work: separate pull requests on the default branch.**
  Each branch starts from the default branch and its pull request
  targets it, so each merges on its own approval, in any order. After
  one merges, rebase an open one onto the updated default branch
  (`git fetch`, then `git rebase origin/<default>`) only when it
  conflicts or the repo requires branches to be up to date, and push it
  with `--force-with-lease` when the user's answer covers it: the push
  can dismiss approvals it already has, so the preview says so.
- **Stack only when the order is required:** a pull request needs
  another's code (to build, run or pass its tests), or has to land after
  it. The preview says what it's stacked on and why; when it's unclear
  whether the order matters, it asks.
- **A stacked pull request targets the branch below it,** so merging it
  before the one below merges it into that branch, not the default
  branch, folding its commit and approval into the pull request below.
  Merge a stack from the bottom up: once the one below merges, the next
  must target the default branch (GitHub retargets it when the merged
  branch is deleted; check `gh pr view <n> --json baseRefName`, and
  `gh pr edit <n> --base <default>` if not) and be rebased onto it
  (`git rebase --onto origin/<default> <old below> <branch>`) before it
  merges. The preview and the report give the merge order.

## One commit per branch when it's pushed

Work commits on a local branch are fine, but a branch is pushed as a single
commit with a single message. In a stack, each branch is one commit on top
of the branch below it.

Before pushing a branch with more than one commit of its own:

1. Note its tree and keep a backup ref, a lightweight tag:
   `git rev-parse HEAD^{tree}` and
   `git tag --no-sign backup/<branch>-<YYYY-MM-DD> HEAD`. A tag, not a
   branch: the global `rebase.updateRefs` moves every branch that points
   at a commit being rebased, which emptied backup branches in a restack
   (2026-12-17), and it never moves tags. Lightweight (`--no-sign`, never
   `-a`, `-s` or `-m`): the global `tag.gpgsign` would otherwise make it
   a signed annotated tag, which `push.followTags` pushes with the
   branch; never push it (`git push --tags`). The backup stays until the
   user says to drop it (`git tag -d <tag>`); mention it when reporting
   the push.
2. Squash onto its base (the default branch, or the branch below it in a
   stack): `git reset --soft <base>`, then one commit with the previewed
   message (below). With Graphite-tracked branches, `gt squash` does the
   same and restacks the branches above.
3. Prove nothing changed: `git rev-parse HEAD^{tree}` must equal the tree
   from step 1, and the commit must be signed and signed off (above). If
   the tree differs, stop, restore from the backup tag (`git reset
   --hard <tag>`) and report it.
4. In a stack, squash from the bottom up, rebasing each branch onto the
   squashed one below it (`git rebase --onto <new below> <old below>
   <branch>`) before squashing it, each with its own tree check.

A branch already on the remote changes history when squashed, so pushing
it needs `--force-with-lease`; say so in the preview, and push that way
only when the user's answer covers it.

## One preview, one answer

Make the change and its tests (the global instructions' "Tests": the
repo's tests run and pass, new or changed code covered, in the same
commit), then show everything in one message and wait.

**Read the repo's contributing guide first, every time,** before writing
the commit message or the pull request description: `CONTRIBUTING.md`
at the root, under `.github/` or `docs/`, or one the README or CLAUDE.md
points to, and its commit-lint config if it has one (a commitlint file,
a commit or PR-title check under `.github/workflows/`, a commit-msg
hook). Its rules win where they're stricter than this skill's ("Make
sure that does not happen again.", the user's rule, 2026-12-29, after a
session never read a repo's guide, which says the squash-merged pull
request description is the commit body, and opened one whose reworded
description dropped the sign-off and failed the repo's commit check).

0. the contributing guide: the file read, by path (and the lint config,
   if any), and each of its rules that overrides this skill's defaults,
   for example "PR description = commit body", trailers required in the
   description, "title = subject"; or that the repo has none. A preview
   without this point isn't ready;
1. the branch name;
2. the diff (`git diff`, or a summary with the key hunks for a long one;
   for a branch with work commits, its whole diff against the base), led
   by every file it adds, by path (`git status --short --untracked-files=all`
   before committing, `git diff --name-status --diff-filter=A <base>...`
   for work commits), with any outside the folders the change is meant to
   touch flagged, a new file at the repo root above all; a stray file
   isn't committed (setup friction, 2026-12-14: a `cp --parents`, which
   macOS's `cp` doesn't have, left stray files at a repo root that were
   committed);
3. the tests: each test file added or changed, the commands run and their
   result; for changed code with no new test, why one can't be written.
   Changed code without tests, or a failing run, means no commit: fix it
   first;
4. the review: what a review of the whole diff, read as the repo's
   reviewers would, checked, found and fixed, so no surprise comes up in
   human review (the user's rule, 2026-12-29, for every coding agent and
   the sessions that commit their work). When a
   repo agent made the change, it's from the agent's report; otherwise
   it's yours, done the same way. A finding still open means no commit
   until it's fixed or the user decides it;
5. the full commit message, its body structured as "Commit body" says.
   Its subject is also the pull request's title. On a branch with work
   commits it's the message of the single squashed commit, and the
   squash happens after the answer, just before the push;
6. when a pull request may be opened, its description: the commit body
   exactly as committed, every line and footer, nothing reworded and
   nothing added, so a squash merge puts the approved message on the
   default branch. The body is written to read well both ways:
   plain-text-friendly markdown (`- ` bullets, backticks for code,
   labelled lines; no headings or bold), so GitHub renders it for
   reviewers. For a large change only, a markdown inventory for
   reviewers follows the body (point 6 of "Commit body"), in addition
   to it, never in place of it. After amending a branch's commit,
   update its pull request's description to match. The session's pull
   request attribution line counts as added, so it stays out; the
   commit's own footers carry any attribution ("The commit message and
   the PR description should be the exact same.", the user's rule,
   2026-12-29).

Leave out what the user gave exactly. Ask how far to go: commit; commit and
push; or commit, push and open the pull request. Do exactly that much.
Never open a pull request unless the user asks for one. If they change
anything, show only what changed and ask again.

After pushing or opening the pull request, give its link and the commit's
short hash.

**An approved pull request isn't announced** ("For any coding agent, if
a PR is approved prior to sending the slack message the message is not
needed", the user's rule, 2026-12-29). Where a repo has each opened pull
request announced for review (a Slack post its repo notes describe,
shown word for word for the user's OK), read `gh pr view <n> --json
reviewDecision` before drafting the post and again before sending it;
at `APPROVED`, don't post, and say it was skipped and why.

## Reviewers

"Only add reviewers I specify. If I don't specify, then you may add
reviewers based on CODEOWNERS" (the user's rule, 2026-12-14, after a pull
request opened with one named reviewer showed five: GitHub requested
every code owner of the changed paths on its own).

1. **Request exactly the reviewers the user names** (`gh pr create
   --reviewer <a>,<b>`, a team as `<org>/<team>`), no one else.
2. **Before opening,** check whether GitHub will add more: a
   `CODEOWNERS` file (`.github/`, the root or `docs/`, on the base
   branch) with rules matching the changed paths. GitHub requests those
   code owners on every pull request that isn't a draft (a draft, when
   it's marked ready for review), whatever the branch settings say; a
   ruleset or branch protection that requires code owner review only
   makes their approval required too. Check that as well (`gh api
   repos/<owner>/<repo>/rules/branches/<base> --jq '.[] |
   select(.type == "pull_request") |
   .parameters.require_code_owner_review'`, and the branch protection's
   `required_pull_request_reviews.require_code_owner_reviews`).
   - **Required:** GitHub keeps those code owners' requests. Removing
     them (`gh pr edit --remove-reviewer`, or the REST `DELETE` on
     `requested_reviewers`) reports success and changes nothing (setup
     friction, 2026-12-15: two pull requests kept all four). So the
     preview says who GitHub will request and that they'll stay, and
     nothing tries to remove them; the user's named reviewers are
     requested as well.
   - **Not required:** say in the preview who would be added and that
     you'll remove them, which can't take back the notification GitHub
     already sent.
3. **Right after opening,** read the requests (`gh pr view <n> --json
   reviewRequests`). Where code owner review isn't required, remove
   everyone the user didn't name (`gh pr edit <n> --remove-reviewer
   <login>,<org>/<team>`) and read them again; anyone still there stays
   (don't retry). Report the final list.
4. **No reviewers named:** requesting the code owners from `CODEOWNERS`
   is fine; GitHub does it anyway, so just report who was requested.

## Comments and reviews

"Don't make any comments on PRs until I review them." and "This goes for
all code agents" (the user's rule, 2026-12-15, after an approving review
went out with a nit the user hadn't seen and then had removed). It's in
the global instructions' "Git changes" too, so it binds every session,
agent and skill, whatever their own steps say.

1. **Draft, don't post.** Every comment on a pull request (in any repo,
   the user's own included), every inline review comment, every reply,
   every edit to one, and the body that goes with an approval or a
   request for changes, is shown to the user word for word first, with
   where it goes (the PR, and the file and line for an inline one).
2. **Post only after their OK, exactly as shown.** A change they ask for
   is shown again before posting. An OK for one comment covers only
   that comment.
3. **Skills that post by themselves:** run `/code-review` without
   `--comment`, show the findings, and post only those the user keeps.
   Under `/ship` or `/steward`, a reply to a review comment is drafted
   and shown, and waits for the OK like any other.
4. After posting, give the link and read the review or comment back.
