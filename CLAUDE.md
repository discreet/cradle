# cradle

chezmoi source for the user's Apple Silicon MacBook: every CLI tool, app,
dotfile, macOS setting and Claude Code's own settings. The user doesn't edit
this repo by hand. Claude makes every change, update and addition here, so
keep it lean and make each change complete: config, README and this file.
README.md says what is set up and why; this file says how to change it.

Repo: `~/Documents/cradle` (`chezmoi source-path`),
`git@github.com:discreet/cradle.git`, branch `main`.

## Making a change

1. Check `git status` first: another session's uncommitted work in the
   files this change needs means waiting until it's committed (Decisions,
   "Only your own changes are committed"). Check again before each batch
   of edits, before `scripts/check` and before committing: another
   session can start after this one (Decisions, "One change per area at
   a time"). Edit the source in this repo,
   never the files in `~`. chezmoi overwrites
   those on the next apply. If a program changed a managed file and the change
   should be kept (e.g. `lazy-lock.json` after a plugin update), copy it back
   with `chezmoi re-add <path>`.
2. Update README.md in the same change: Getting started (anything to have
   ready, a new chezmoi question, a bootstrap step or a manual step after
   it), the Layout and Day to day tables, the Keyboard section, the claude.ai
   connectors table and the "What changed" table where they're affected. Update
   DECISIONS.md if the user changes or makes a decision.
3. Run `scripts/check` and fix anything it reports. It renders every file into
   a throwaway home folder and checks it with the program that reads it.
   It is also this repo's test suite: a new or changed script, hook or
   guard gets its test there in the same change (Decisions: "Tests are
   part of every code change").
4. Summarise `chezmoi diff` in plain words, then run `chezmoi apply`. Claude
   Code asks the user before every apply; that prompt is their OK. If they
   decline, stop and leave the change uncommitted. Always type it exactly as
   `chezmoi apply` (options after `apply`): the ask rule doesn't match
   `chezmoi --verbose apply` or a full path to chezmoi. If the apply needs a
   password (`sudo` for a cask, `chsh`), ask the user to run
   `! chezmoi apply` themselves. A file changed outside the repo makes a
   plain apply stop at a prompt Claude can't answer ("could not open a new
   TTY"), so the summary lists each one from `chezmoi status` and says
   whether overwriting it is safe; if all are, the apply is
   `chezmoi apply --force`; if one isn't, `chezmoi re-add` it or resolve it
   first (2026-12-08). While `git status` shows changes this change didn't
   make (another session's unfinished work), a plain apply would install
   them half-done: apply only this change's targets, `chezmoi apply
   ~/<target>...` (what `chezmoi diff` lists for its files, `--force` as
   above when needed), and the summary gives that exact command. A change
   that needs a `run_` script waits for a full apply until the other work
   is committed (Decisions, "Only your own changes are committed").
5. Confirm it works on the machine: run the tool, open the config, `mise ls`,
   `launchctl print gui/$(id -u)/<label>`, whatever fits.
6. Commit and push; no asking needed, never force-push. Stage only the
   paths this change touched, by name (never `git commit -a` or
   `git add -A`/`.`), and run `scripts/check && git commit && git push`
   as one chain that stops on failure. If `git status` shows changes you
   didn't make, another session may be working here: stop and report them
   (Decisions, "Only your own changes are committed"). Then tag a release
   if one is due (below) and push it with `git push --follow-tags`.

The repo is public on GitHub. Nothing private goes in it: no names, emails,
tokens, keys, work org or host names, employer details or machine-specific
paths. Those are answers to `.chezmoi.toml.tmpl`'s questions (saved per
machine in `~/.config/chezmoi/chezmoi.toml`) and reach files only through
templates; private hosts go in `~/.ssh/config.local` or `~/.bashrc.local`.
Commits here use the personal identity, which the check verifies.

Something in `~` that differs from the repo (`chezmoi status`) was changed
outside it. Ask before overwriting it, and offer to bring it into the repo.

## Memory

What Claude learns while working here goes where it can reach the machines
that need it. After each change, put anything worth keeping in one place:

| What | Where |
|---|---|
| Decisions, rules, how to change things | This file, DECISIONS.md and README.md: the only memory every machine gets, through git. Public, so nothing private |
| Private values that differ per machine (hosts, orgs, paths) | A chezmoi question (`.chezmoi.toml.tmpl`), used through templates |
| Anything about cradle that can't be public: private notes every machine needs (which hosts or orgs are in use, quirks of the user's accounts), work skills, agents and settings | private-cradle (`~/.config/private-cradle`, the `privateCradleRepo` repo), cloned and backed up by `vault-sync`; notes in its README. Rule changes are staged in a worktree until the user's OK (Decisions, "private-cradle changes are staged") |
| Lessons: what worked or failed and what to do next time | agentdb. Work here learns from both databases: before real work, `reflexion_retrieve` then `agentdb_get` (for the lesson's text) on `agentdb` (personal, this folder's) and `agentdb-work` (work sessions' lessons, connected here on machines with a work identity); `cradle-maintainer` has them as `agentdb-personal` and `agentdb-work`. Store in the personal one, and bring nothing private from a work lesson into the repo: restate it in generic words. Rewriting or merging lessons: `agentdb-lesson` (`dot_local/bin/executable_agentdb-lesson`, tested in `scripts/check`) |
| Facts about one machine only, or work in progress on it | Claude Code's own project memory, which stays on that machine |

Don't keep a decision or a rule in Claude Code's memory or agentdb: it would
be missing on the next machine. When one turns up there, move it here.


## Commits and releases

- **Conventional Commits, with a 50-character summary line in the
  imperative and the body wrapped at 72** (the user's rules, 2026-12-10,
  word for word: "Always follow proper commit standards.",
  "Conventional commit standards should cover everything, including the
  subject line length", "Subject lines capped at 50 characters, Body
  lines wrapped at 72 characters. That's from conventional commit" and
  "Include the imperative mood as well"), in this repo, private-cradle
  and every other repo.
  [Conventional Commits](https://www.conventionalcommits.org) sets the
  format: `type(scope): summary`, a blank line, the body, then footers
  (the attribution line the session gives is a footer). The two limits
  are the usual Git convention, not part of that spec: the summary line,
  `type(scope): ` included, is at most 50 characters, and every body and
  footer line is at most 72 (a line with no spaces, such as a long URL,
  may run over). The summary's description is in the imperative mood
  ("add", "fix", "remove", not "added" or "adds"). Count the summary
  line before committing (`printf %s '<summary>' | wc -c`). Types:
  `feat` (adds or changes what the setup does), `fix`, `perf`,
  `refactor`, `docs`, `style`, `test`, `build`, `ci`, `chore`, `revert`.
  The scope is the area: `tmux`, `nvim`, `git`, `ssh`, `bash`, `mise`,
  `brew`, `claude`, `macos`, `bootstrap`, `check`... A breaking change
  gets `!` after the type and a `BREAKING CHANGE:` footer saying what to
  do. `.githooks/commit-msg` enforces the format, both limits, and the
  imperative for a list of common verbs (their -s, -ed and -ing forms;
  other verbs are kept by hand). `scripts/check` tests the hook and runs
  it over every commit after `738e570`, the last one made under the old
  72-character summary limit (signed history isn't rewritten). Never
  bypass it with `--no-verify`. private-cradle has no hook: the same rule
  by hand, except `vault-sync`'s own "Vault backup" commits.
- **The body is structured, not paragraphs of prose** (the user's rule,
  2026-12-17, word for word: "the commit messages are good in terms on
  information and content, but the format is unappealing", then, on the
  format below, "Hand it off and make it stick."), in every repo.
  Plain-text-friendly markdown (`- ` bullets, backticks for code, paths
  and check names, labelled lines; no headings or bold), since in other
  repos the same text is the pull request's description, which GitHub
  renders (the user, 2026-12-29, word for word: "I still want the
  markdown formatting because it makes it easier to read for the
  reviewers."): (1) a
  first paragraph of 2–3 lines saying why; (2) labelled sections as
  needed, `Removed:`, `Changed:`, `Kept:`, `Not changed:`, each alone on
  its line and holding `- ` bullets whose wrapped lines are indented two
  spaces; (3) one-line facts on their own labelled line (`Plan: ...`,
  `Recovery: ...`), not inside a paragraph; (4) `Tests:` always a
  bulleted list, one bullet per suite or check with its result (here,
  `scripts/check`); (5) footers last; (6) about 25 lines of body, saying
  what changed and why without repeating the diff. The exhaustive
  inventory (every file, every reworded comment, edge cases) never goes
  in the commit; only a large change's pull request description, where
  markdown renders, carries it after the body, in addition to it, as a
  reference for reviewers' due
  diligence, and an everyday one has none (the user, 2026-12-17, word
  for word: "For large scale changes like PR #62 the full inventory is
  useful in the description, but should still be kept out of the commit.
  It is more of a reference point for reviewers to do their due
  dilligence. It is overkill for your every day changes."). The
  `contribute` skill's "Commit body" has an example.
  `.githooks/commit-msg` checks the mechanical part: a section label
  alone on its line with a bullet under it, and a bullet's wrapped lines
  indented. Rejected: a body of plain paragraphs (the format before
  2026-12-17).
- **Every commit and tag is signed** (SSH, `commit.gpgsign`/`tag.gpgsign`);
  never turn signing off.
- **Releases are annotated, signed SemVer tags only:** `vMAJOR.MINOR.PATCH`,
  made with `git tag -a vX.Y.Z -m "<summary of the changes>"` (signed through
  `tag.gpgsign`). No lightweight tags, no version file, never move or delete a
  pushed tag unless the user explicitly asks for that tag to be moved or
  deleted. After pushing, tag if the commits since the last tag include:
  - a breaking change → **major**: machines already set up need a manual step,
    or a habit changes (a tool or key binding removed or changed, a new or
    renamed chezmoi question);
  - `feat` → **minor**: something added or a setting changed compatibly;
  - `fix` or `perf` → **patch**.
  Commits of other types alone don't make a release.
- **Still 0.x:** the project started at `v0.1.0` because some of it isn't
  confirmed on a real machine yet (Ghostty's startup command, Neovim with its
  plugins, Caps Lock at login, a full first `mise install`). Until `v1.0.0`, a
  breaking change bumps the minor version and `feat`/`fix`/`perf` bump the
  patch. Tag `v1.0.0` only when the user confirms those all work.

`scripts/check` verifies the hook is on, every commit message and signature,
and every tag.

## Where things go

| To add or change | Put it in |
|---|---|
| A command-line tool, language server or formatter | `dot_config/mise/config.toml`. Prefer the registry name (`mise registry <name>`), then `github:`/`npm:`/`go:` backends. Use `latest` unless the user wants a pin. Add its bash completion to `run_onchange_after_25-completions.sh.tmpl` if it has one |
| A tool, or a version, that only one repo needs | Not here: that repo's own `mise.toml` when it keeps one, otherwise a personal `mise.local.toml` at its root, which `dot_config/git/ignore` keeps out of every repo (run `mise trust` there once). Note in it which CI or config file each pin matches. Pin a tool CI also runs to the exact version CI gets, never `latest`: mise reads `latest` as the newest version already installed, so it falls behind a CI that installs fresh (where CI is unpinned, pin today's release and bump it as CI moves). A git worktree kept outside the repo (`<code>/<repo>-<topic>/<worktree>`) doesn't see that file, since mise looks only in the folder and its parents: link it into the worktrees' parent folder once (`ln -s ../<repo>/mise.local.toml <code>/<repo>-<topic>/` and `mise trust` that link), which every worktree there then finds |
| A GUI app | a `cask` in `Brewfile.tmpl` (a template: a terminal's app goes under its `.terminal` branch) |
| A Homebrew formula | Nowhere, if mise can install it. Only `bash`, `bash-completion@2` and `mise` are formulae |
| Shell settings, aliases, env | a file in `dot_config/bash/rc.d/` (loaded in name order) |
| A macOS setting | a `run_onchange_` script using `defaults write`, ideally applied without logging out |
| Something that runs at login | a plist in `private_Library/LaunchAgents/` named `<label>.plist`; `run_onchange_after_30-launch-agents.sh.tmpl` finds it and reloads only agents that changed. If it reads `~/Documents`, run its script as `/opt/homebrew/bin/bash <script>` (the program with Full Disk Access) and make it say so when access is denied, not fail quietly. If it needs the network, run `net-wait` first: launchd starts a run the Mac slept through on waking, often before Wi-Fi is back |
| A file that programs also write | a `modify_` template that merges managed keys over the live file, like `dot_config/claude/modify_settings.json` and `private_dot_docker/modify_private_config.json`. The merge can't set `false`, `""` or `0` over a live value; turn such a setting off another way (e.g. a `run_onchange_` script with `jq`) |
| A value that differs per machine | `promptStringOnce` in `.chezmoi.toml.tmpl`, used as `{{ .name }}` in a `.tmpl` file |
| A file from someone else's repo | `.chezmoiexternal.toml`, pinned to a commit, with a link to its history above the entry |
| A Neovim plugin | `dot_config/nvim/lua/plugins/`; then `chezmoi re-add ~/.config/nvim/lazy-lock.json` after it installs. Its language server goes in mise and `vim.lsp.enable` in `plugins/lsp.lua` |
| Claude Code settings, plugins, MCP servers | see the Claude Code section of README.md |
| A Claude Code agent | `dot_config/claude/agents/<name>.md`, only when it needs other tools, model or its own context; know-how alone is a skill. A row in README's Claude Code table. Its `description` says when to use it and its key limits in at most 700 bytes (every session loads every description; the rules go in the body; `scripts/check`'s `short_descriptions`, private-cradle's included). The session-start list (`claude-agents`) finds it by itself. A code agent (its description says it "edits code") carries "Tests are part of every code change" (Decisions) as a `**Tests are part of every change**` hard rule, a test step in its verification and a tests line in its report; `scripts/check` looks for the heading. It also carries "Coding agents review their own change before calling it ready" (Decisions) as a `**Review your change before calling it ready**` hard rule and a review line in its report (test `self_review_rule`). An agent may list `SendMessage` only to send an urgent part of its task to the hub (`to: "main"`), and only the `linear` agent lists Linear tools that write (`agent_messages`, 2026-12-15), each under the connector's current name and one `linear-guard` checks (`linear_tool_names`). Slack tools in any agent are search and read only (2026-12-10); `scripts/check` fails on any other Slack tool in an agent's list, private-cradle's included |
| A Claude Code skill | `dot_config/claude/skills/<name>/SKILL.md`, with longer reference notes in files beside it, and a `description` of at most 700 bytes, as for agents. A rule only some tasks need goes in a skill, with a one-line pointer in the global instructions, rather than in the global instructions themselves. A skill that needs the work vault goes in `.chezmoiignore`'s `workVault` block and `scripts/check`'s `personal_vault_only` list. A row in README's Layout table. Keep employer detail out: the skill finds it at run time and keeps it in the work vault. A work skill or agent goes in private-cradle, never here; see "Work extras" in Decisions. A skill whose typed command is the user's OK to write (send a message, say) sets `disable-model-invocation: true`, so only the user starts it, and lists its write tools in its own `allowed-tools`, never in a settings allow rule, which would reach every session and the headless runs (private-cradle's `meet`, test `meet_skill`) |
| AWS access for Claude | Read-only role names and Claude's default profile: private-cradle's `claude/aws-read-only`. What the guard checks: `dot_local/bin/executable_aws-read-only` and its test in `scripts/check`; `tf-test-mocked` (`dot_local/bin/executable_tf-test-mocked`) imports its mock check, so change the check there only. The weekday-morning sign-in notification: `dot_local/bin/executable_aws-sign-in-check` and its LaunchAgent, tested in `scripts/check`. Accounts, roles and the SSO start URL never go here |
| A Claude Code hook | its script in `dot_local/bin/`, registered in `dot_config/claude/modify_settings.json`'s `$hooks` (appended, so others' hooks stay); `scripts/check` asserts each machine's exact SessionStart list |
| Rules for writing to Notion | the `notion-editing` skill (`dot_config/claude/skills/notion-editing/`), in generic words, with a short pointer in the global instructions' "Notion" (tests `notion_suggestion_rule`, `notion_links_rule`); the user's declared root pages and their tree in private-cradle's `claude/notion.md`, which its skills and agents point to. The `notion-guard` hook's lists (roots, vault mirror folders, skipped folders) in private-cradle's `claude/notion-guard` |
| A repo agent's rules that a session in that repo also needs | private-cradle's `claude/repos/<name>.md` (the repo's facts and rules; the agent file keeps only agent-only limits and reads it first) and a line in its `claude/repos/checkouts`; the user's decisions for that repo and its work in flight in `claude/repos/<name>-notes.md` (written in place by sessions, read by the agent next); `run_after_46-private-cradle.sh.tmpl` puts both imports in each listed checkout's and worktree's git-excluded `CLAUDE.local.md` (tests: `private_cradle_links`, `repo_rules_split`) |
| Keeping two cradle changes apart | the global instructions' first paragraph (every machine), `cradle-maintainer`'s step 3 and "Making a change" step 1; test `cradle_one_change_per_area` |
| The Notion workspace every Notion call passes | the ID in private-cradle's `claude/notion.md` ("Workspace"), pointed to by the global instructions' "Notion" (with private-cradle); test `notion_workspace_id` |
| Rules for posting to a pull request (comments, reviews, replies) | the global instructions' "Git changes" (`dot_config/claude/CLAUDE.md.tmpl`, every machine) and the `contribute` skill's "Comments and reviews"; test `pr_comment_rule` |
| How commit messages are written (summary, structured body) | "Commits and releases" above (this repo and the rule's quotes), the `contribute` skill's "Names and messages" and "Commit body" (every other repo), a one-line pointer in the global instructions' "Git changes", and a line in a repo agent's file that spells out the format for its proposed messages (private-cradle); `.githooks/commit-msg` checks this repo's; tests `commit_msg_hook` and `commit_body_format` |
| A pull request's description (the commit body word for word) and reading a repo's contributing guide before a commit | the `contribute` skill's "One preview, one answer" (the paragraph before the list, points 0 and 6) and "Commit body"; test `contribute_pr_description` |
| Announcing an opened pull request for review (skipped once it's approved) | the generic rule in the `contribute` skill's "One preview, one answer" (after the list), test `contribute_pr_announcement`; each repo's channel, reviewers and Slack IDs in private-cradle's `claude/repos/<name>-notes.md` |
| Who does what between a repo session and its repo agent | the global instructions' "Repo sessions and repo agents" (`dot_config/claude/CLAUDE.md.tmpl`, with private-cradle only), pointed to by each shared `claude/repos/<name>.md` and agent file; test `repo_rules_split` |
| The review a code change gets before it's called ready for a commit, push or pull request | the global instructions' "Repo sessions and repo agents" (its last paragraph), the `contribute` skill's preview point 4, and each code agent's `**Review your change before calling it ready**` hard rule and report line (private-cradle); test `self_review_rule` |
| The weekly setup review (what it reads, what it proposes) | `cradle-maintainer`'s "Setup review"; its usage counts from `dot_local/bin/executable_setup-usage` (test `setup_usage`); the Monday block from `journal-check` (test `journal_check`) and the `journal` skill's agenda step 3 |
| How `cradle-maintainer` works | `dot_config/claude/agents/cradle-maintainer.md.tmpl` (a template for its agentdb servers' paths). Rules and decisions stay in this file and DECISIONS.md, which it reads each time; don't copy them into the agent |
| Rules for changing the user's calendar | the `calendar` skill (`dot_config/claude/skills/calendar/`, every machine), pointed to by the global instructions' "Calendar" (`dot_config/claude/CLAUDE.md.tmpl`); its test `calendar_rule` in `scripts/check`, and the Google Calendar row of README's "claude.ai connectors" table. Checking the calendar before giving anything a date or time: the global instructions' "Calendar" itself (same test) |
| Where research and reports take their facts from (systems of record, not the vault) | the global instructions' paragraph after "Validate" (`dot_config/claude/CLAUDE.md.tmpl`, every machine); test `validate_rule` |
| What Claude may edit (only what the user owns) and its exception for others' work filed in the user's space | the global instructions' paragraph before "Validate" (`dot_config/claude/CLAUDE.md.tmpl`, every machine); test `ownership_rule`. private-cradle's skills and agents apply it to their own tools |
| How Claude writes dates and times for the user | the global instructions' paragraph after the sources-of-truth one (`dot_config/claude/CLAUDE.md.tmpl`, every machine); test `date_time_rule`. A skill or agent that sets an output format uses `YYYY-MM-DD` and `HH:MM` |
| How Claude learns the user's vernacular | the rule in the global instructions after the dates paragraph (`dot_config/claude/CLAUDE.md.tmpl`, with private-cradle only), which imports private-cradle's `claude/vernacular.md`, the glossary sessions add to in place; test `vernacular_rule` |
| How the hub keeps its history small (where work runs, `/clear` at boundaries, Sonnet for routine hand-offs) | the global instructions' hub paragraphs (work folders only) and its test `hub_history_rule`; the `workflow` skill for `/workflow`'s verdicts |
| Which model a scheduled or routine run uses | `obsidian-journal`'s `--model sonnet` (tested in `evening_run` and `morning_run`); a skill's `model:` frontmatter (the `journal` skill, tested by `journal_on_sonnet`; private-cradle's `linkedin`); the hub's hand-offs, in the global instructions |
| How Slack messages are linked (the permalink Slack gives, never one built from a timestamp) | the global instructions' "Slack" (`dot_config/claude/CLAUDE.md.tmpl`, every machine), a line in the `journal` skill's Slack step, and the private-cradle skills and agents that link Slack (`linkedin`, `linear`, `projects`); test `slack_permalink_rule` |
| Rules for social media (drafts only, never post) | the global instructions' "Social media" (`dot_config/claude/CLAUDE.md.tmpl`) and its test `social_media_rule` in `scripts/check`; the backstop hook `dot_local/bin/executable_linkedin-guard`, registered on every machine in `modify_settings.json`, and its test `linkedin_guard`; a work skill that drafts for the user, and the steps the journal's agenda, evening and morning runs take for it (`agenda.md`, `journal.md`, `morning.md`), in private-cradle |
| Anything that only works through a claude.ai connector (Slack, Google...) | the feature where it belongs, plus a row in README's "claude.ai connectors" table: the connector, the access it needs, and what depends on it. Headless `claude -p` runs load connectors (since 2.1.323) but may use only the tools in their `--allowedTools`: allow read tools by exact name, and let the next interactive session catch up what a run couldn't reach. They have no `Artifact` or `ArtifactData` tools (artifacts are off with `-p`; checked 2026-12-21), so updating an artifact stays with an interactive session: a scheduled run can only flag it as due |
| Obsidian settings, vault templates or plugins | `obsidian/`: core plugins in `core-plugins.json`, app settings in `app.json`, community plugins in `plugins.json` (repo, release version, SHA-256 per file; README's Obsidian section says how to update). Templates start with the note's `type` property; see Decisions), applied to the work vault by `run_onchange_after_35-obsidian.sh.tmpl` (JSON settings are merged into the vault's `.obsidian/` files). Where past daily notes are archived: `dot_local/bin/executable_daily-archive.tmpl` alone (`--path` answers for `journal-check`); the journal skill's "Finding or creating the note" describes the same layout |
| Team notes (1:1s, baselines, the team matrix) | The 1:1 template in `obsidian/Templates/1-1.md` (its test in `scripts/check`'s Obsidian settings check); everything else, the `team` agent and skill and the layouts, in private-cradle (Decisions, "The team, as hires land") |
| A hook only the headless journal runs need | `obsidian-journal`'s `--settings` (its `hooks` JSON), the script in `dot_local/bin/` and in `.chezmoiignore`'s `workVault` block and `personal_vault_only`: `quote-spaces` (test `quote_spaces`, asserted in `evening_run`) |
| How the hub handles a connector that needs signing in again | the global instructions' hub paragraph (work folders only); test `hub_history_rule` |
| How the hub presents agent reports (one at a time) and briefs an agent to review an Artifact | the global instructions' hub paragraph on handing work to an agent (work folders only); test `hub_history_rule` |
| A file in the repo that must not land in `~` | `.chezmoiignore` (names starting with `.` are skipped already) |

## Decisions

The user's decisions (the rule as it stands, when it was set, what was
rejected) are in [DECISIONS.md](DECISIONS.md), one section per area:
Tools; Terminal and keyboard; Git, SSH and GitHub; Claude Code; Notion;
private-cradle and machine jobs; Obsidian. "Decisions" anywhere in the
repo means that file. Before changing or proposing anything, read the
section for its area (all of it for a change that crosses areas, a
setup review or a lesson review): a rejected option isn't proposed
again without a reason. A new or changed decision goes there, in the
same change. It's kept out of this file because Claude Code loads this
one into every session here and warns when an instruction file passes
40,000 characters (2026-12-30).

## Testing safely

`scripts/check` covers most changes. For anything it can't (how a script
behaves, a LaunchAgent, a key binding), test in a throwaway home and keep away
from the live machine:

- Use `HOME=$(mktemp -d)` (or `env -i HOME=...`) and `chezmoi --source <repo>
  --config <temp file>`; never `chezmoi apply` to the real home to test.
- Never `launchctl bootstrap` a test agent, `defaults write` to a real domain,
  or `hidutil property --set` while testing. Lint and dry-run instead.
- Claude runs inside the user's tmux, so `$TMUX` is set. Every test tmux
  command needs `env -u TMUX`, its own `-L` name and its own `TMUX_TMPDIR`;
  without them, a test `kill-server` once killed the user's session. Check
  `tmux ls` before and after.

## Updating everything

When the user asks to update, do these in order and report what changed.
Homebrew goes first because it updates mise itself, and an old mise can fail
newer releases' checks (on 2026-12-05 it refused GitHub's release
attestations until it was updated).

1. **Homebrew:** `brew update && brew upgrade` (bash, mise, apps). If bash
   was upgraded, tell the user to grant Full Disk Access to the new
   `realpath /opt/homebrew/bin/bash` and remove the old entry (README,
   After bootstrap); the evening jobs stop until they do.
2. **Tools:** `mise outdated`, then `mise upgrade` (versions under a week old
   are skipped; see Decisions). Check whether a pinned tool can go back to
   `latest` (agentdb: a newer release with provenance), and whether
   gcloud now wants a newer Python (`mise install` warns "Python 3.X was
   not found"; bump `python` to it). Drop any `minimum_release_age_excludes` entry
   whose reason no longer holds. This covers Claude Code and
   the language servers. Then regenerate bash completions for the new
   versions (chezmoi only reruns that script when mise's config changes):
   `chezmoi execute-template <"$(chezmoi source-path)/run_onchange_after_25-completions.sh.tmpl" | bash`.
   Nothing to commit unless a pin changes.
3. **Neovim plugins:** `nvim --headless "+Lazy! update" +qa`, then
   `chezmoi re-add ~/.config/nvim/lazy-lock.json`, `scripts/check`, commit
   and push.
4. **Pinned downloads:** for each entry in `.chezmoiexternal.toml`, look for
   newer commits at its history link. If there are any, show the user what
   changed and bump the commit only if they agree, then apply, commit and push.
   Likewise for `obsidian/plugins.json`: newer releases (a week old) at each
   plugin's releases page, bumped with their checksums only if they agree.
5. **GitHub host keys:** compare `ssh_keys` from https://api.github.com/meta
   with `private_dot_ssh/known_hosts.github`. They rarely change; if they
   differ, tell the user before updating.
