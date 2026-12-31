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
   "Only your own changes are committed"). Edit the source in this repo,
   never the files in `~`. chezmoi overwrites
   those on the next apply. If a program changed a managed file and the change
   should be kept (e.g. `lazy-lock.json` after a plugin update), copy it back
   with `chezmoi re-add <path>`.
2. Update README.md in the same change: Getting started (anything to have
   ready, a new chezmoi question, a bootstrap step or a manual step after
   it), the Layout and Day to day tables, the Keyboard section, the claude.ai
   connectors table and the "What changed" table where they're affected. Update
   the Decisions list below if the user changes or makes a decision.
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
| Decisions, rules, how to change things | This file and README.md: the only memory every machine gets, through git. Public, so nothing private |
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
| How `cradle-maintainer` works | `dot_config/claude/agents/cradle-maintainer.md.tmpl` (a template for its agentdb servers' paths). Rules and decisions stay in this file, which it reads each time; don't copy them into the agent |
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

The user chose these; keep them unless they say otherwise. Each says the
rule as it stands, when it was set, and what was rejected, so it isn't
proposed again without a reason. How a decision evolved is in git
(`git log -S '<phrase>' -- CLAUDE.md`); README says how things work.

### Tools

- **Lean.** No settings that repeat a default, no tools nothing uses. When a
  change makes something redundant, remove it or offer to.
- **Homebrew holds as little as possible**; mise installs every CLI tool and
  language server (no mason). git is Apple's from the Command Line Tools,
  whose `usr/bin` is on PATH ahead of `/usr/bin`; no Homebrew git, wrappers
  or symlinks.
- **Shell:** Homebrew bash, not zsh. The prompt is path and git state, plus
  `user@host` over SSH only. Rejected: kube and Terraform segments, shared
  live history, trimming deep paths.
- **Python:** uv; projects get theirs from uv. Rejected: conda; Ruby and Rust
  dropped. node exists only for npm-based language servers. mise installs
  one global Python only because gcloud's macOS installer needs that exact
  minor (3.14 now; 2026-11-20), pinned to what gcloud asks for and
  installed before it (`depends`).
- **Cloud CLIs** (2026-11-20), from mise: `aws-cli` with AWS's Session
  Manager plugin (mise's `aqua:` backend, from AWS's zip) and `gcloud`
  (GCP auth, ADC, impersonation). Rejected: the `gcloud-cli` cask (needs
  Homebrew's `python@3.14`, auto-updates outside mise) and the
  `session-manager-plugin` cask (a `.pkg` with `sudo`). Credentials and
  config stay per machine, never here.
- **AWS: Granted + IAM Identity Center** (the user's choice, 2026-12-05).
  Granted from mise; `assume`, sourced by an alias, in the terminal;
  profiles generated by `granted sso populate` into an unmanaged
  `~/.aws/config`, each through `granted credential-process`, so keys stay
  in Granted's keychain store. **No plaintext AWS keys**, anywhere: no
  `~/.aws/credentials`, no key variables. The start URL, region, accounts
  and role names are private: private-cradle (its README has the populate
  command). Default region `us-east-1` (the user's call, 2026-12-05):
  `AWS_DEFAULT_REGION` in mise's `[env]`, which reaches shells, shims and
  so every Claude session and agent; `--region` wins. Rejected: a region in
  each profile through `granted sso populate --default-region` (needs a
  re-populate, and a forgotten flag drops it). Rejected: aws-vault, `aws
  configure sso` profiles, a managed `~/.aws/config` template.
- **Claude uses AWS read-only only** (the user's rule, 2026-12-05): every
  Claude session, main thread and agents alike, and prd included, uses
  read-only roles; the user's write roles are theirs alone, in the
  terminal. There's no separate prd rule. Enforced by `aws-read-only`, a
  global `PreToolUse` hook on Bash beside `gh-read-only` (machines with
  private-cradle; it blocks only AWS commands when broken), plus Claude's
  settings: `AWS_PROFILE` set to a default profile, so agents need no
  `assume` first, and inherited key variables blanked. A role that can
  also write may be listed `reads-only`: Claude uses it only for AWS
  operations that read (the user's call, 2026-12-05, "Allow, reads only",
  for a billing role made the default). The role names and the default
  profile are in private-cradle's `claude/aws-read-only`. The hook expands
  variables set earlier on the same line and refuses one it can't follow
  (a loop variable) as the profile or operation, saying to write
  `--profile` out literally (2026-12-09). The hub's `/journal agenda` says
  whether the AWS sign-in is still valid, so a deep dive doesn't run on
  code alone unnoticed; before that, `aws-sign-in-check` (a LaunchAgent,
  weekdays 09:00 or on waking, with private-cradle) notifies the user when
  it has expired, so they `assume` before the workday (2026-12-10, after
  two mornings found it expired; Claude never signs in). It runs the same
  read-only `sts get-caller-identity` on the default profile and notifies
  only on Granted's sign-in error, never for being offline. Rejected:
  warning of a sign-in about to expire (needs Granted's token store,
  which the guard keeps from Claude). Terraform runs read-only commands only (plan,
  show, output), plus `terraform test` when every test file mocks every
  provider the module uses (2026-12-09: it then reaches nothing; the
  guard checks the files, and refuses a provisioner or a run block's
  module it can't read); applies are the user's. **Many modules at once
  go through `tf-test-mocked <folder>...`** (2026-12-09, after testing 62
  modules took one hand-written command each): it runs the guard's own
  check on each folder and tests those that pass, so the guard doesn't
  have to follow a loop; the guard follows `cd`/`-chdir` with a `$NAME`
  set on the line and points a loop to it. Rejected: teaching the guard
  to read loops and globs (fragile parsing for each shell form). **It
  runs each folder's pinned terraform and inits a new one** (the user's
  "Fix setup friction", 2026-12-15, after a session testing 16 stacked
  worktrees passed it by, since it ran the global terraform and failed
  on folders never initialised, and ran its loop in a script under
  `xargs`, which the guard doesn't read): `mise which terraform` in the
  folder gives the binary (only its path, never mise's `[env]`; PATH's
  without a pin), and a folder with no `.terraform` gets `init
  -backend=false` and the check again before its test, so modules init
  downloaded count. Rejected: allowing `terraform test` when `-chdir`
  resolves inside one repo's worktrees (the guard can't resolve a loop
  variable at all, and a repo's name is private). Text that runs nothing
  is data and isn't checked: a heredoc fed to a program that doesn't run
  it (`cat`, `tee`, `python3 -`, `git commit -F -`) and `find`'s arguments
  other than `-exec`, `-execdir`, `-ok` and `-okdir` (2026-12-08, -09).
  Command words, and heredocs or strings fed to a shell (`bash <<EOF`,
  `sh -c`, `eval`), stay checked. **A `$(...)` or backticks inside single
  quotes is data** (the user's "Fix that friction", 2026-12-16, after a
  read-only grep was refused because its single-quoted pattern held a
  backticked `terraform apply`): the
  shell never runs it, so any program's single-quoted argument, a grep
  pattern included, may quote one; a single-quoted string a shell runs
  (`bash -c '...'`) is checked as before, as are double quotes (`grep
  "$(aws ...)"` runs it), and a line with a here-document or a `$'...'`
  string keeps every one checked. Rejected: making grep's pattern data
  (a double-quoted pattern's `$(...)` runs; the quoting was the bug).
  `gh-read-only` reads single quotes the same way (the user's "Apply and
  fix gh too", 2026-12-16).
  **Static IaC scanners take `terraform`
  as an argument** (the user's "Fix this setup friction", 2026-12-10,
  after `uvx checkov ... --framework terraform` was refused and an agent
  worked around it with a config file): `checkov`, `trivy`, `tfsec`,
  `tflint` and `conftest` (the guard's `SCANNERS`) read files and run no
  AWS tool, so started through a runner (`uvx`, `pipx run`, `mise exec`,
  `timeout`...) their own arguments aren't taken for terraform, when only
  options, their values, a subcommand or a duration come before them;
  any `terraform`, `tofu` or `aws` elsewhere on the line, after `;`,
  `&&`, `|` or in `$(...)`, and a line that doesn't parse, are checked as
  before. Not on the list: infracost and terraform-compliance (they run
  terraform). **`timeout`, `nohup` and `nice` are followed** (the user's
  "fix all setup friction", 2026-12-16, after `timeout 600 aws s3 ls ...`
  was refused and long S3 listings ran one at a time in the
  foreground): the command after their options and timeout's duration is
  checked as if run directly (the guard's `PASS_THROUGH`); a duration it
  can't read (a variable) is refused as before, and a run in the
  background (`&`, a subshell) already passed. A profile from a loop
  variable stays refused (2026-12-09): several profiles are several
  literal `aws` commands on one line. **`mise x -- terraform` and a tool in a variable are
  checked, not refused** (the user's "Fix the setup frictions",
  2026-12-11, after a repo agent's `mise x -- terraform version` and
  `TF=<mise install path>/terraform; $TF validate` were refused, so the
  repo's pinned terraform couldn't be used): `mise exec|x ... --
  <command>` is checked as if the command ran directly (in the folder
  `-C`/`--cd` names), and `$NAME` as a command word is checked as the
  tool its value names when it was set on the line; one set from a
  `$(...)` or a loop that names an AWS tool is refused, which closes a
  gap where `TF=$(mise which terraform); $TF apply` passed unchecked
  (other unknown variables pass as before: refusing every unknown one
  caught text in a checked heredoc). `gh-read-only` follows `mise exec|x
  ... -- gh` the same way (the user's "Do it", 2026-12-11): checked as
  if run directly, writes to listed owners' repos and the token still
  refused. A mise config's `[env]` setting a profile is out of the
  guard's reach, as with mise's shims. **In a worktree, a repo's pinned
  tool is reached with `mise x -- <tool>`, not shims** (the user's "Go
  with your recommendation for keeping it", 2026-12-11): Claude's Bash
  keeps the PATH its session started with, so plain `terraform` there
  is the global version. Rejected: mise's shims first on Claude's PATH,
  since every plain `aws` or `terraform` would then take the `[env]` of
  the folder it runs in, so a repo's mise config could set AWS
  variables the guard doesn't see. Rejected: resolving which
  terraform mise would run (the version doesn't change what reaches AWS;
  the subcommand and profile do). **An unquoted heredoc's `$(...)` and
  backticks are checked** (the user's "Yes to the AWS guard",
  2026-12-10, after a review found `cat > f <<EOF` with `$(aws s3 rm
  ...)` in its body passed): a data heredoc under an unquoted delimiter (`<<EOF`) has the
  commands the shell runs inside it checked, as in `gh-read-only`; one
  that doesn't close keeps the whole body checked. A quoted delimiter
  (`<<'EOF'`) stays pure data. **Quoted text on a heredoc's first line
  doesn't make its body commands** (the user's "Fix the setup
  friction", 2026-12-11, after `s='mise x' && git commit -F - <<'EOF'`
  had its message checked as commands and refused): only the line's
  words outside a quoted string with a space in it count as the program
  that could run the body; a one-word quoted program (`"bash"`) and a
  double-quoted `$(...)` still count. `gh-read-only` reads a heredoc's
  first line the same way (the user's "Apply the two fixes",
  2026-12-11), and counts a heredoc read as a commit or tag message
  (`git commit -F -`, `--file=-`, `git tag -F -`) as data (the user's
  "Also fix the previously mentioned setup friction", 2026-12-11, after
  a message with an apostrophe was refused as unparseable);
  `aws-read-only` already did, git not being a program that runs it.
  An AWS MCP server, if added, runs with the read-only profile.
- **GitHub CLIs** (2026-11-20), from mise: `gh` (PRs) and Graphite's `gt`
  (stacked PRs). gh signs in with SSH as the git protocol, so it doesn't
  become git's credential helper; the git identity rules stay in charge.
- **Neovim:** lazy.nvim, built-in LSP and completion, conform, fzf-lua,
  gitsigns, vim-sleuth; versions from `lazy-lock.json`. Leader `,`, arrow
  keys disabled, trailing whitespace trimmed by hand (`,W`), never on save. Saving formats
  with conform's formatter, else the language server (`lsp_format =
  "fallback"`). Helm uses helm-ls; towolf/vim-helm rejected.
- **Docker:** Colima from mise, started by a LaunchAgent, default VM size.
- **Apps:** Homebrew installs only Obsidian, Linear and Notion (both
  added 2026-12-07, the user's calls; they update themselves, like
  Obsidian), plus Ghostty on Ghostty machines. No login items or URL handlers are managed for any
  app. Firefox and Slack removed (2026-11-20); Slack is used through
  its connector. The Slack app comes pre-installed and required on work machines,
  outside cradle: leave it, don't suggest removing it or count it as left
  over.
- **Uninstalling (planned, 2026-11-20):** cradle only installs, so what the
  repo drops stays on machines that had it. To add: `brew bundle cleanup`
  with confirmation, `mise prune`, a `.chezmoiremove`, removing
  unregistered MCP servers. Until then, say what to uninstall by hand.
- **Downloads from other repos** are pinned to a commit and updated by hand
  after reading what changed; built release files (Obsidian plugins) are
  pinned to a release version plus each file's SHA-256.
- **mise waits a week for new releases** (`minimum_release_age = "7d"`,
  2026-11-02): mise checks checksums, attestations and provenance, but the
  `github:` tools here publish only a checksum. Exceptions go in
  `minimum_release_age_excludes` with a reason (none now); a one-off urgent
  upgrade uses `MISE_MINIMUM_RELEASE_AGE=0`. When the npm backend refuses a
  release with less trust evidence, pin the last trusted version, never a
  `trust_policy_excludes` entry: agentdb is pinned to 3.10.0 (3.10.1 has no
  provenance; 2026-11-20); unpin when a newer release has it (`npm view
  agentdb@<v> dist.attestations`). Rejected: buildx from `aqua:` (Docker
  can't find the binary it names).
- **No links to or names of the old repos** this setup replaced, anywhere in
  the repo; the "What changed" table describes them only as the old setup.

### Terminal and keyboard

- **Terminal, per machine** (`terminal`, 2026-11-20): `ghostty` (Ghostty +
  tmux, the default) or `rex`. Each machine gets only its terminal's files
  (Ghostty: cask, config, `mise/conf.d/tmux.toml`, `tmux.conf`, `tmux-pick`;
  Rex: `~/.config/rex/init.lua`, its theme file, its settings script); the
  `⌃Space` script runs on both. Rex has no cask (installed by hand from
  the tester `.dmg`). On a Rex machine Rex replaces Ghostty + tmux, set up
  as close to them as it allows: `init.lua` has `tmux.conf`'s keys on the
  same `C-Space` prefix, so key changes go into both; private hosts in the
  unmanaged `local.lua`. Asked for a Rex shortcut, answer with the prefix
  key from `init.lua`, not Rex's Command keys (2026-11-24); if Rex drops or
  renames an action, rebind the same key to its nearest replacement. Rex's
  Settings are macOS defaults (`com.superlogical.rex`);
  `run_onchange_after_41-rex-settings.sh.tmpl` writes only those that
  differ from Rex's; importing the theme is by hand. Ghostty + tmux stays the default
  while Rex is an invite-only beta (checked 2026-11-03: no cask, no
  keyboard copy mode, most settings outside its config). Make `rex` the
  default when every row of README's "What Rex needs before it's the
  default" is met; recheck when asked. That list is this setup's needs, so
  don't add rows for recreating tmux keys or workflows.
- **Ghostty:** built-in `Gruvbox Dark`, block cursor, both Option keys as
  Alt, SSH terminfo helper off; the first window runs `tmux-pick`.
- **Rex research:** Superlogical's hosted community MCP server
  (`superlogical`, Discord sign-in via `/mcp`, needs the Rex Beta Discord).
  Its sign-in lapses after about a day (their refresh tokens expire; they
  deferred a fix), so `mcp-auth-check`, a LaunchAgent at login and every
  two hours, notifies the user once a day while it needs `/mcp` (2026-12-01;
  `claude mcp get` tests only that server).
- **tmux:** lean; prefix `C-Space`. Rejected: vim-tmux-navigator (how to add
  it is in README's Keyboard section).
- **Keyboard:** a standard Mac keyboard; Caps Lock is Control via `hidutil`.
  Rejected: Karabiner (tap for Esc), Ghostty Command keys for tmux; README's
  Keyboard section says how to switch.

### Git, SSH and GitHub

- **Git identities:** personal (GitHub) and work (any host: GitHub, GitLab,
  self-hosted; never assume GitHub for work), on separate accounts. Each
  machine is asked for a name, personal email, and optionally work email,
  host, orgs/groups (blank: the whole host is work; required on
  github.com; list the work account's own namespace too when work repos
  live under it) and work folders (agentdb only; git goes by remote). A
  matching remote gets the work email and `~/.ssh/id_ed25519_work`; SSH
  remotes go through the `git-work` alias (git rewrites URLs), which offers
  only that key, and personal hosts get `IdentitiesOnly`. HTTPS remotes
  get the work email but sign in with the keychain's credentials, so on
  github.com work should use SSH. Not matched: SSH remotes with a port or a
  user other than `git`. Everything else, this repo included, is personal
  with `~/.ssh/id_ed25519`. Commits are signed with SSH, each key on its
  account for authentication and signing. Rejected: switching by folder,
  GPG.
- **SSH:** GitHub's host keys pinned in `private_dot_ssh/known_hosts.github`.
  Rejected: `StrictHostKeyChecking accept-new`, keepalives, `ControlMaster`.
- **Contributing to other repos** (2026-12-03, simplified 2026-12-04): the
  `contribute` skill, named by a short pointer in the global instructions
  so it loads only for branches, commits, pushes and PRs. The repo's
  contributing guide, else Conventional Commits for branches and messages;
  branches `<type>/<short-kebab-description>` with no issue ID, and a
  Linear issue as a `Refs: <ISSUE-ID>` footer (its ID after triage; the
  user's rule, 2026-12-15: "Branch names in my contribute skill are
  accurate. The linear ID should be linked as part of the body.");
  **footers in any order, content and context checked** (the user's
  rules, 2026-12-15, "I don't know if I care much about the order, I
  mostly care that the information is there.", and 2026-12-17, word for
  word: "Update the guides to match the rule. I don't care about order,
  I care about context and content"): the `Refs:` ID, a sign-off
  matching the author (`git commit -s` or by hand) and the attribution
  lines must be there and right, and the body says why; a repo's own
  commit lint that enforces an order still wins (test
  `contribute_linear_refs`; rejected: a fixed `Refs:`, sign-off,
  `Co-Authored-By` order, 2026-12-15 to 12-17); `build` and `ci`
  both allowed, as distinct types ("Allow ci and build, those are two
  distinct parts of shipping code"); signing is git's config, checked
  after; one preview (branch, diff, the message,
  whose summary is the PR's title, and the PR's description) and one
  answer on how far to go; a PR only when asked. **The PR description
  is the commit body, word for word** (the user's rules, 2026-12-29,
  word for word: "The commit message and the PR description should be
  the exact same. For larger PRs the PR description should also include
  a markdown inventory list; that should be in addition to, not
  replacing." and "I still want the markdown formatting because it
  makes it easier to read for the reviewers.", after a session opened
  a pull request whose description reworded the body, added an
  attribution line and dropped the sign-off, failing the repo's commit
  check on a squash-merging repo): every line and footer, nothing
  reworded or added, kept in step after an amend; the body is
  plain-text-friendly markdown so it renders; a large change's
  inventory follows it, never replaces it. **The repo's contributing
  guide is read before every preview** (the user, same day: "you also
  missed following the repos CONTRIBUTING.md even though it was in the
  skill. Make sure that does not happen again."): the guide and any
  commit-lint config, and the preview's point 0 names the file and the
  rules that override the skill, or says there's none. Test
  `contribute_pr_description`. Rejected: the body's content rewritten
  as markdown for the description (8f29b98 to 2026-12-29). **An
  approved pull request isn't announced** (the user's rule,
  2026-12-29, word for word: "For any coding agent, if a PR is approved
  prior to sending the slack message the message is not needed"): where
  a repo's notes (private-cradle) have each opened pull request posted
  for review, `gh pr view <n> --json reviewDecision` is read before the
  post is drafted and again before it's sent, and at `APPROVED` it's
  skipped and the report says so; the repo notes keep each channel and
  its reviewers. Test `contribute_pr_announcement`. **Only the
  reviewers the user names** (the user's rule, 2026-12-14: "Only add
  reviewers I specify. If I don't specify, then you may add reviewers
  based on CODEOWNERS"): GitHub requests a changed path's code owners on
  its own, so the preview says who it would add and they're removed right
  after opening (`gh pr edit --remove-reviewer`), the final list read
  back. Where the base branch requires code owner review, GitHub keeps
  those requests (removal reports success and changes nothing: setup
  friction, 2026-12-15, two pull requests), so the preview says they'll
  stay and nothing tries to remove them (the user's "fix all setup
  friction", 2026-12-16). Code agents don't commit, so the main session applies it. Not
  for this repo or `vault-sync`. Rejected: a separate OK for each step (nine prompts for a
  two-line change), and the Linear issue ID in the branch name
  (2026-12-15). **A pushed branch is one commit with one message**
  (the user's rule, 2026-12-09: "Each of the branches the agent made have
  multiple commits. These commits ideally should be squashed to a single
  commit and single commit message before being pushed"): local work
  commits are fine; before the push the branch is squashed onto its base
  (in a stack, each branch one commit on the one below), with the tree
  hash checked equal before and after and a backup kept until the user
  drops it. The preview's message is the squashed commit's. **The backup
  is a lightweight tag** (the user's call, 2026-12-17, word for word:
  "Go with the recommendation", after the global `rebase.updateRefs`
  dragged a restack's `backup/*` branches forward with the rebase,
  emptying them): `git tag --no-sign backup/<branch>-<YYYY-MM-DD>
  HEAD`, since updateRefs never moves tags; `--no-sign` because
  `tag.gpgsign` would make a signed annotated tag that `push.followTags`
  pushes. `rebase.updateRefs` stays on: it restacks a stack in one
  rebase. Test `contribute_backup_tag`. Rejected: turning updateRefs off
  globally, or only in the affected clone.
- **Separate pull requests unless the order matters** (the user's rule,
  2026-12-17, word for word: "Can we not stack additional PRs that way I
  can merge as needed with approvals?" and, on scope, "This rule should
  be situational based. Sometimes stacking makes sense when work has to
  follow a specific order. When work is not required to follow a
  specific order, it doesn't make sense", after a stacked pull request
  was squash-merged into the branch below it instead of the default
  branch, losing its own commit and approval): independent work goes in
  separate pull requests based on the default branch, each merging on
  its own approval in any order, an open one rebased after a merge only
  when it conflicts or the repo requires it (the push can dismiss its
  approvals); a stack only when a pull request needs another's code or
  has to land after it, merged from the bottom up, each retargeted to
  the default branch and rebased once the one below merges (a stacked
  pull request merged first lands in the branch below). In the `contribute` skill's
  "Separate pull requests unless the order matters"; test
  `contribute_stacking`. Rejected: stacking by default, and never
  stacking (the user: "situational").
- **PR comments wait for the user's review** (the user's rule,
  2026-12-15, word for word: "Don't make any comments on PRs until I
  review them." and, on scope, "This goes for all code agents", after a
  session posted an approving review with a nit the user hadn't seen and
  then had removed): no comment, inline review comment, reply, edit to
  one, or body with an approval or a request for changes goes on a pull
  request until the user has seen its exact text and said OK, in every
  session, agent and skill and in every repo (`/ship`, `/steward` and
  `/code-review --comment` included: review without `--comment`, show,
  then post). In the global instructions' "Git changes", so every
  session and agent loads it, and the `contribute` skill's "Comments
  and reviews"; not repeated in each code agent, since the global
  instructions reach them and gh is read-only for them in the work org.
  Rejected (the user's "1. no", 2026-12-15): "ask" permission rules on
  `gh pr comment`, `gh pr review` and `gh api` posts as a backstop.
- **gh output is read from stdout alone** (the user's "A", 2026-12-15,
  after a code agent's piped `gh pr view ... 2>&1` mixed in gh's
  multi-line `gh event listen` hint): gh prints that hint on stderr, and
  only when it sees an agent (`AI_AGENT`/`CLAUDECODE`; gh 2.106 has no
  setting to turn it off), so sessions and agents never pipe gh with
  `2>&1`. In the global instructions' "Git changes"; test
  `gh_stdout_only`. Rejected: a `gh` wrapper that clears the agent
  variables (hides that an agent is calling, a workaround).
- **Tests are part of every code change** (the user's standing rule,
  2026-12-09, for all code agents and code sessions: "This needs to be a
  standing rule for all code agents; always validate tests when making
  changes, updating if necessary. Always add tests when adding code or
  changing code when needed. Tests are part of development and validation
  and should be treated as required"): run and validate the repo's
  existing tests, updating them when the change needs it; add tests that
  cover new or changed code (a repo without tests gets its first ones),
  in the same branch and commit as the code. A change isn't done or ready
  to commit until its tests exist and pass; when one genuinely can't be
  written, the report says why. Set after a session drafted branches
  whose new variables, a whole module and gate scripts had no tests.
  Where it's carried: the global instructions' "Tests" (every session and
  agent), the `contribute` preview (tests added or changed and their
  result; no commit without them), and a hard rule, a verification step
  and a report line in every code agent (an agent whose description says
  it "edits code"; `scripts/check` asserts the rule's heading in each,
  private-cradle's included when it's there). This repo's tests are
  `scripts/check`.
- **Coding agents review their own change before calling it ready**
  (the user's rules, 2026-12-29, word for word: "Before saying a commit is ready for push and PR it
  should validate by giving the code change a review and ensuring that
  no surprises will come up during human review" and "We need to be just
  as diligent here", then, on scope, "The rule needs to live for all
  coding agents", after a reviewer's own agent found issues in our pull
  requests more than once on one repo, and a reviewer's comment on
  another forced an amend that dismissed the approval): before reporting
  a change ready to commit, push or open a pull request, the agent reads
  its whole diff against the base as the repo's reviewers would
  (correctness and edge cases, the repo's rules, docs, changelog and
  tests in step, nothing out of scope or stray, what reviewers flagged
  on recent pull requests), fixes what it finds, reruns the tests and
  reports what it checked, fixed and left open; the session calls a
  change ready only once the report has that review with nothing open,
  and asks again after the code changes. Where it's carried: the global
  instructions' "Repo sessions and repo agents" (every coding agent and
  repo session, with private-cradle), the `contribute` preview's point 4
  (a session's own review where no agent made the change), and a hard
  rule and a report line in every code agent (an agent whose description
  says it "edits code"; `scripts/check` asserts the rule's heading, as
  for tests). Test `self_review_rule`. A subagent has no `/code-review`
  (no Skill tool), so the agent's review is its own read, not that
  skill.
- **gh is read-only in the work org's repos for every agent; the user's own
  sessions are read/write** (the user's standing rule, 2026-11-27; main
  sessions freed 2026-12-03).
  No agent (subagent or `claude --agent` session) writes there with gh
  unless the user allows it in that session; the main session or the user
  does. The user's own repos stay read/write everywhere. The owners are
  private: private-cradle's `claude/gh-read-only`, not here or a chezmoi
  question (`workOrgs` includes the user's own writable account). Enforced
  only by `~/.local/bin/gh-read-only`, a global `PreToolUse` hook on Bash
  registered in `modify_settings.json` (machines with private-cradle) that checks calls marked `agent_id`/`agent_type`
  (`--agent` forces it): reads pass, a write is blocked when its owner is
  listed or its repo can't be told. **A here-document written to a file
  is data** (the user's "Fix this setup friction", 2026-12-10, after
  agents' heredocs writing a README and a workflow that quote `gh api`
  were refused as unparseable): `cat > f <<'EOF'` or `tee`, as in
  `linear-guard`; an unquoted delimiter's `$(...)` and backticks are
  still checked. Fed to a shell, gh or an interpreter it's checked,
  except a Python body that parses, names gh only in strings or
  comments, and names nothing that starts a program (`subprocess`,
  `os.system`, `exec`, `eval`, `__import__`, `getattr`...; the guard's
  `PY_RUNS`). Rejected: any interpreter body as data (Python or node can
  run gh from a string), and gh text in strings alone without the
  program check (`subprocess.run("gh pr merge 1")` is a string). Printing gh's token (`gh auth token`, `--show-token`) stays blocked in
  every session, main thread included (the user's choice, 2026-12-03). The code agents state it in one line.
  Rejected (2026-12-04): a copy of the hook in each agent's frontmatter and
  a long list of gh commands in each agent.

### Claude Code

  **The `admin:org` guard was tried and removed** (2026-12-10): while the
  token had `admin:org` ("I updated the token with the admin:org scope.
  This is not a read only role so there needs to be guards in place before
  making any actions"), every gh write was refused in agents and asked for
  in the main thread (`cdd9d08`). The user then dropped the scope: "Permissions
  dropped. Since the permission has been dropped the guard can be removed
  and we can go back to the previous way of working". If the token gets an
  org admin scope again, bring that guard back (`git show cdd9d08`).
- **Install and config:** from mise, auto-updater off; config in
  `~/.config/claude` via `CLAUDE_CONFIG_DIR` (mise's `[env]`, so it reaches
  shells, shims and launchd); terminal only, no desktop app or IDE
  extension. MCP servers are registered by
  `run_onchange_after_45-claude-mcp.sh.tmpl`. Skylight (`skylight-mcp`) was
  removed 2026-11-20; the script still unregisters it until every machine
  has applied that.
- **agentdb** (npm, ruvnet) is the memory MCP server, with work and personal
  databases (`agentdb-mcp`): work when git's identity in the folder is work
  or the folder is under `workFolders`. Rejected: one shared database, one
  per project, marker files.
  - It runs only on its native engine (better-sqlite3). mise's npm backend
    skips install scripts, so `agentdb-native` builds it from source (Xcode
    Command Line Tools) when it doesn't load, and `agentdb-mcp` won't
    start without it. Never let it fall back to sql.js, which silently lost
    about 25 of 35 lessons (2026-11-20 to 12-01; re-saved from transcripts).
    Rejected: the unverified prebuilt download (`prebuild-install`).
  - cradle alone reads both (2026-11-25): `agentdb-mcp work|personal`, the
    local-scope `agentdb-work` in the cradle folder, and `cradle-maintainer`'s
    own `mcpServers`. Other sessions see only their own.
  - `reflexion_retrieve` returns only each lesson's id, task and score, never
    its critique (the lesson), so Claude reads matches with `agentdb_get`
    (2026-12-01); agents that list tools need `mcp__agentdb__agentdb_get`.
    Likewise `skill_search` returns procedures' names without their ids
    (not configurable in agentdb 3.10), so agents that search procedures
    also list `mcp__agentdb__skill_list` and take the id from it before
    `skill_get` or `skill_update` (2026-12-09).
  - Recall is automatic: `agentdb-recall`, a `UserPromptSubmit` hook on
    every machine, searches the session's database (`agentdb-mcp`'s choice;
    both in cradle) through the `agentdb` CLI and adds the closest lessons
    in full: up to 3 scoring 0.45+ on the first real prompt, then up to 2
    at 0.5+ on every later prompt of 6+ words (so a change of topic gets its
    lessons), none twice in a session. A lesson's score is its similarity
    plus or minus 0.05 per later critique that marked it helpful or not
    relevant (capped at 3 each): **every critique ends with a `Lessons
    used: helped #…; not relevant #…` line** (the user's call, 2026-12-05,
    in the global instructions and every agent's Lessons section), which
    the hook reads from the databases themselves, so no tool calls or
    schema change. Raised from 0.3/0.45 on 2026-12-05 after replaying a
    day's 35 prompts (off-topic lessons scored 0.39-0.51, useful ones
    0.50-0.61). Each lesson the hook shows is logged in `shown.log`, and
    so is each one a session or its agents read in full (`agentdb-recall
    --log-read`, a `PostToolUse` hook on `agentdb_get`, 2026-12-14: before
    it, the agents' own reads, most of them, went uncounted);
    `agentdb-recall --stats` gives the review each lesson's hook shows,
    sessions and agents that read it (each subagent counted on its own,
    by its `agent_id`), and helped and not-relevant counts.
    **A run that taught nothing new stores only its feedback** (the
    user's OK, 2026-12-14, after a week of about 30 lessons a day, many
    near-copies): the critique is `Nothing new.` plus the `Lessons used:`
    line, which still ranks lessons, and the hook never shows such an
    entry. `journal-data` lists a real lesson stored before any search in
    the same session or agent run under Setup friction. **A store always
    comes after a search** (the user's "1. Approved", 2026-12-21, after
    agents kept storing before searching once the rule was in only the
    repo agents): in the global instructions' "Memory", so every session
    and agent has it, with no copy in an agent file; a main session's
    hook lessons count as its search. **Read before Edit** (the user's
    "4. Approved", 2026-12-21, after 36 Edit calls in a week failed on
    files read with `cat`): the global instructions' "Tests" section says
    to read with the Read tool before Edit or Write. Tests
    `agentdb_search_first`, `hub_history_rule`. Rejected: agentdb's feedback and pattern
    tools (they don't change `reflexion retrieve`'s ranking). Storing
    stays Claude's job, and `mcp__agentdb__reflexion_store` is allowed
    in `modify_settings.json` on every machine, so auto mode doesn't
    refuse a lesson (2026-12-10, after it did in a hub session); only
    that tool: deletes and procedure updates keep needing a quoted OK.
  - **Lessons are reviewed every 60 days** (the user's rule, 2026-12-01: they
    won't remember, so they're prompted): the hook reminds once a day while
    due, Claude offers it, `cradle-maintainer`'s "Lesson review" sorts each
    lesson into promote (to a CLAUDE.md, README, skill or agent), remove or
    keep for the user, then
    `agentdb-recall --reviewed`.
  - **agentdb skills are a reviewed staging area for procedures** (the
    user's choice, 2026-12-04, option A plus two additions; rejected:
    stopping them, keeping them unreviewed). Agents save a procedure
    they'd repeat, update an existing one rather than add a near-copy,
    and never save one that restates a written rule (they point to it).
    **Rules never go in procedures** (2026-12-05, after a Notion conversion
    rule landed in one): a gotcha that always applies is reported for its
    skill or agent file, and a procedure at most points to it.
    `cradle-maintainer` keeps them in line: after changing a written rule
    it searches both databases' procedures on that topic and updates or
    deletes what conflicts. The 60-day review folds stable ones into
    their skill, mode file or agent, merges copies and deletes the
    folded, stale and duplicate ones. `agentdb-recall` also brings up the
    closest procedure (similarity 0.55+, one per prompt, never twice;
    `agentdb-skill-match` scores them, since agentdb's own search doesn't
    print a similarity), marked as unreviewed, with written rules winning.
    **A procedure's use is recorded in the `Lessons used:` line** (the
    user's "implement the skill fix", 2026-12-21, after all 9 work
    procedures showed 0 uses while agents made 80 procedure calls in a
    week: 67 searches, most returning unrelated or no matches, and one
    `skill_get`): a run that followed one ends the line with `procedures
    used: #31`; `agentdb-recall --stats` counts it and the hook's
    showings (logged as `db:skill:id`), and `setup-usage` counts
    `skill_get` reads and such runs, so the 60-day review can tell a used
    procedure from a dead one. Rejected: `skill_feedback` (a write tool
    in five agents' lists plus an allow rule for auto mode, and a
    separate call agents forget more easily than a line they already
    write); agentdb's `uses` counter stays 0. **A lesson pointing to a
    procedure that's gone is flagged** (the user's "Fix the setup
    friction", 2026-12-29, after an agent's `skill_get` on a deleted
    procedure a lesson named returned null): `--stats` ends with the
    lessons whose critique names a missing procedure (`procedures used:`,
    "skill N", "procedure #N"), and the review rewrites or drops each
    pointer with `agentdb-lesson edit` (test `agentdb_recall`).
    agentdb hides its delete tools unless the server allows them
    (`AGENTDB_MCP_ALLOW`); only `cradle-maintainer`'s own servers allow
    `agentdb_delete` and `skill_delete`, for the review and that cleanup.
    Auto mode refuses those deletes and `skill_update` unless the task
    quotes the user's OK naming the skills, so the caller quotes it; no
    allow rule (2026-12-08: a rule matches the tool name in every session
    with that server, and the quoted OK already works).
    agentdb's causal graph, learning and pattern tools aren't used.
  - **Lessons are rewritten and merged with `agentdb-lesson`**
    (2026-12-14, the user's OK, after a merge through `agentdb_update`
    overwrote a lesson's task): `agentdb-lesson edit|merge` writes the
    critique through agentdb's own `ReflexionMemory.updateEpisode`, which
    re-embeds it (the embedding is task + critique), keeps the id and so
    the feedback other critiques gave it, backs the database up first
    (`~/.local/share/agentdb/backups`, the last 5 per database), and
    deletes a merge's folded lessons only after the kept one reads back.
    Rejected: `agentdb_update` (its `text` is the task, never the
    critique) and a raw sqlite3 write (stale embedding). Running
    sessions keep their old search index until they restart.
    **A wrong lesson is superseded, not edited** (setup friction,
    2026-12-30, the user's "1. yes" to this design, after a session's
    `agentdb_update` overwrote a lesson's task and its critique could be
    fixed only through sqlite3 by hand): any session stores the
    corrected lesson with a critique starting `Supersedes #N` (several
    ids, `work#`/`personal#` across databases); `agentdb-recall` never
    shows a lesson so retired, and `--stats` lists it for the review to
    delete. In the global instructions' "Memory"; tests
    `agentdb_recall`, `agentdb_search_first`. Rejected: `agentdb-lesson`
    for every session (it writes the database and needs its name, which
    sessions never pick), and a separate retire tool (the supersedes
    line is already the record).
- **The setup improves continuously, from friction, not workarounds**
  (the user's rule, 2026-12-05: "I rather have expected behavior than work
  arounds"; "I want to continuously improve my workflow and setup").
  Sessions and agents end a reply with `Setup friction: <what> → <fix>`
  lines instead of working around a refusal, a wrong block, a missing
  tool or a failed scheduled step (global instructions, "Improving the
  setup"). **A request against a written rule is done and reported**
  (the user's "Approved both", 2026-12-21, after agents edited the
  user's notes on request for a week against a recruiting rule and no
  one flagged it, so the rule never got the exception the user wanted):
  Claude does what the user asked, says so, and ends with `Setup
  friction: <request> conflicts with <rule> → <exception or rule
  change>`, which `journal-data` collects like any reported line; test
  `rule_conflict_rule`. `journal-data` adds `# Setup friction`: refusals, hook blocks
  and approvals nobody could give in the day's work sessions, subagents
  and headless runs (grouped, network drops left out), those reported
  lines, and the journal log's failures, plus the previous day's headless
  runs after that day's report ran (deduped against `friction-<day>` in
  the journal's state, which each report rewrites; the user's call,
  2026-12-05), and on the day itself the vault templates that differ
  from private-cradle's master copies (`template-drift`, read-only, never
  copying either way; the user's call, 2026-12-14, after the round
  templates' master copies went stale unnoticed); the journal writes them as
  `**Setup friction:**` under Terminal, leaving out blocks that worked as
  intended. Not friction (2026-12-14): bash's `child setpgid (<pid> to
  <pid>): Operation not permitted` on some commands, which still run.
  Claude Code's Bash tool runs bash with job control on (`$-` has `m`,
  not set by this repo's bash files) and, most likely, its sandbox
  refuses that call; silencing it was declined (2026-12-08, Obsidian's
  backup decision), so the global instructions say not to report it.
  **The setup review is a fixed block every Monday morning**
  (the user's words, 2026-12-11: "Put a fixed block every monday
  morning", reversing the earlier rejection of a fixed review day):
  Monday's first `journal-check` has `/journal agenda` put a "Setup
  review" block in the day plan, the first free 30 minutes from 09:45
  around the day's meetings (the agenda places it after listing them, and
  the hook names no time: the user's "3. Approved", 2026-12-21, after the
  09:45–10:15 default met a 10:00 meeting; 30 minutes is the user's
  default length; they can move it), listing the past
  week's days with such lines, or saying there are none; in it
  `cradle-maintainer`'s "Setup review" proposes expected-behavior
  fixes, each made by the agent that owns it after the user's OK.
  **It reviews how the user works with the setup, not only its
  friction** (the user's words, 2026-12-16: "I'd like the Monday review
  to also focus on broader improvements and efficiencies. Continue to
  learn and improve my workflow and use of this setup. This includes
  agent usage, skills, agentdb usage, procedures, etc."): agent use
  (which ran, how hand-offs went, hub work an agent owns or the
  reverse), skills (used, unused, misfired, missing), agentdb (lesson
  quality, store and search habits, stale or unhelpful lessons) and
  procedures and workflow efficiencies. Its sources: `setup-usage`
  (counts from Claude Code's transcripts since the last review, never
  their text; tested by `setup_usage`; its agentdb habits count the hook's
  lessons as a main session's search, as `journal-data` does, and leave
  out the headless journal runs, which skip agentdb by rule: the user's
  "4. Fix", 2026-12-28, after it reported three false stores before a
  search), the daily notes' friction lines
  and Terminal sections, `agentdb-recall --stats`, both databases'
  procedures, and a transcript only to settle an unclear item. So the
  block happens every week, never Open, and the fallback offer comes
  with or without friction. It fits the 30 minutes: one ranked table
  of at most about eight items, the rest named for next week; when a
  week needs more, the review proposes a longer block instead of
  changing it. Lessons and procedures still change only through the
  60-day lesson review's tools, with the user's OK. The weekly offer
  stays only as the fallback for a week whose Monday had no session:
  the week's first check offers the review (asked, not done), covering
  the days back to the previous Monday. Rejected: a separate tracker or
  improvement note (the daily note and the journal are the user's
  places), fixing the setup in passing, proposing again a fix the user
  declined unless something changed.
- **Only your own changes are committed** (the user's call, 2026-12-09:
  "fix it", after a docs commit made with `git commit -a` swept another
  session's half-finished guard change into `main` and pushed it, while
  that change's new script was still untracked): cradle commits stage the
  paths the change touched by name, never `-a`, `-A` or `.`; `scripts/check
  && git commit && git push` runs as one chain, so a failing check stops
  the push; and changes in `git status` that the committing session
  didn't make mean another session is working: stop and report, don't
  commit or revert them. `scripts/check` warns (doesn't fail) about
  untracked files under `dot_local/bin/`, a new script not yet added.
  The same goes for applying: while another session's edits are
  uncommitted, the apply names this change's targets only
  (`chezmoi apply ~/<target>...`, "Making a change" step 4; the user's
  call, 2026-12-09, after a targeted apply kept another session's
  half-done edits off the machine).
  **One change per area at a time** (the user's "Fix all setup friction
  as well", 2026-12-15, after two `cradle-maintainer` runs from
  different sessions edited the same skill minutes apart and the second
  could only stop): before a cradle change starts, the hub or session
  checks cradle's `git status`; another run's uncommitted work in the
  same area means sending the change to that run (`SendMessage`, when
  it's the same session's) or holding it until that work is committed,
  never a second run on it; `cradle-maintainer` stops before editing
  when it finds such work in its files. Work in other files doesn't
  hold a change up. In the global instructions (every session),
  `cradle-maintainer`'s step 3 and "Making a change" step 1; test
  `cradle_one_change_per_area`.
  Rejected: a lock file between sessions (sessions can't see each other's
  locks reliably, and stopping on unknown changes already covers it).
- **`cradle-maintainer`** (`dot_config/claude/agents/`) is the expert on
  this repo and cradle's only custom agent (2026-11-05): sessions elsewhere hand
  it every setup change and question. It stops before `chezmoi apply`, so
  the user's OK stays with the main session, which messages it back to
  commit and push. It reads this file in full and only the README sections
  a change touches (2026-12-04). Tabled, not rejected (don't propose unless
  asked): a `work-lead`/`personal-lead` orchestrator (`claude --agent`), a
  read-only `pm` agent over Slack, Google and other work tools, a generic
  `repo-worker`; repo knowledge goes in each repo's own CLAUDE.md, not
  per-repo agents here.
- **Notifications when the user walks away** (the user's choice,
  2026-12-05): Claude Code's Remote Control on in every interactive
  session (`remoteControlAtStartup`), with phone pushes through the Claude
  app when input is needed (`inputNeededNotifEnabled`) and when Claude
  decides (`agentPushNotifEnabled`), in `claude-settings.json`; on Rex
  machines also Rex's macOS notifications (program done or blocked, and
  OSC 9/777). A turn that ends pushes nothing by itself, so the global
  instructions tell Claude to call PushNotification after a task of more
  than a few minutes or before stopping to wait after long work. Rejected:
  a Slack bot (needs workspace admin approval).
- **Claude in Chrome from the start** (the user's call, 2026-12-09, after
  the hub needed `/chrome` three times): `CLAUDE_CODE_ENABLE_CFC=1` in
  `claude-settings.json`'s env, on every machine, so interactive sessions
  start with the browser tools; headless runs don't connect. Rejected:
  relying on `/chrome`'s "Enabled by default", kept only in the unmanaged
  `.claude.json`.
- **Agent list at session start** (2026-11-20): `claude-agents`, a
  SessionStart hook's `systemMessage`; it adds nothing to Claude's context.
- **Work extras are the user's alone:** the agents, skills and settings
  Claude builds for work are for the user only. Never in this repo or its
  history (two work skills and every mention were purged 2026-11-25, tags
  recreated and force-pushed), never committed to a work repo, pushed
  publicly or shared. A work repo keeps its agents out of git with
  `.git/info/exclude`, never a tracked `.gitignore`; its own tracked
  `.claude/skills/` is the repo's call. Their home is private-cradle.
- **One hub session, specialist agents** (the user's workflow, 2026-12-04;
  README's "Working with Claude" describes it, and cradle's agents, skills
  and hooks are built around it). A general session in a work folder or
  the work vault, not a repo or project, is the user's admin assistant and
  hub (the user's rule since 2026-12-01, in the global instructions on
  machines with work folders): daily prep, the journal, vault upkeep,
  to-dos, light lookups and coordination. Specialized work goes to the
  matching agent in the background (a repo to its agent, the setup to
  `cradle-maintainer`, Notion writes to a Notion agent, private-cradle's
  areas to theirs), continued for follow-ups; the hub records the to-do,
  points to where the work lives and keeps indexes and links tidy. A
  separate session only for real code changes (started inside the repo)
  or a long setup project, and since 2026-12-15 multi-step git work in a
  repo (a series of restacks, several pull requests; "Token budget").
  Rejected: a terminal tab or session per area or per agent (the user's
  earlier layout), and handing work to separate sessions when an agent
  can do it in a report or two. The hub starts in the work folder so
  lessons land in the work database. Changing the Rex layout to match is
  deferred until the user asks. When unsure, the user runs `/workflow`
  (the `workflow` skill, 2026-12-04): a verdict (hub, hub → agent, a pane
  beside the hub, or a new session in its own tab; a pane supports the
  hub's current task and is never a second Claude session, a tab holds a
  second session or focused work), the next step ready, and drift signs; it never
  opens tabs itself. A rule for the main session, not the
  tabled `work-lead` agent. private-cradle says which of its work is
  specialized. **The hub starts fresh each morning** (the user's call,
  2026-12-08): never resume the previous day's session with `--continue`;
  `--continue` only when work was in flight when it ended (a background
  agent not yet reported, an approval not yet given, a draft partway
  through). Durable state already lives outside the conversation (rules
  here and in private-cradle; to-dos and projects in the vault, Notion and
  Linear; lessons in agentdb) and the morning prep rebuilds the day's
  context, while a multi-day session gets condensed into summaries that
  drop detail, including the exact approval wording the Notion and Linear
  rules depend on, makes every turn slower and costlier, and cuts across
  the per-day journal and agentdb session ids. To end the day, "close out
  my day" (`/journal close`, the user's call, 2026-12-08) waits for
  background agents to report, writes the open items (pending approvals,
  waiting-on items, in-flight work) into today's daily note under
  `## Open items`, backs up and reminds the user to start fresh; the next
  morning's `/journal agenda` lists them. **A connector that needs
  signing in again gets a fresh agent** (the user's "1. Fix", 2026-12-28,
  after a recruiting refresh found no Ashby tools, reported only that
  Ashby "wasn't reachable", and the agent the hub resumed after the user
  reconnected failed the same way): an agent keeps the tools it started
  with, so a resumed one still lacks a connector signed in since. The hub
  checks first: a connector that shows only its `authenticate` tool needs
  signing in, so the hub asks the user to reconnect before handing off,
  and after a reconnect starts a fresh agent instead of continuing one
  (global instructions; test `hub_history_rule`). The skills' own
  messages tell a missing connector from a failed call (private-cradle's).
  **Agent reports are staged, one at a time** (the user's rule,
  2026-12-29, word for word: "I want one report at a time. Whichever one
  finishes first, bring it to me. Hold the second until after we have
  finished with the first", and "Yes, I can't multi-task through two
  reports in a single session. They need to be staged"): background
  agents still run in parallel, but the hub presents the first report to
  finish, and a later one is held, with only a line saying it's in and
  waiting, until the first one's decisions and follow-ups are done; then
  the next, in the order they finished. **An agent reviewing an Artifact
  gets its source file** (setup friction, 2026-12-29, after an agent's
  Claude Docs `read` was refused on the hub's private Artifact): the
  brief gives the page's local source path. Both in the global
  instructions' hub paragraph; test `hub_history_rule`.
  **A day plan lives in the
  daily note** (the user's call, 2026-12-08: "Keep this schedule for
  tomorrow though as we work. Your responsibility is to keep me on task
  and on time.", after "No, don't mark them on my calendar."): a
  `**Plan for <Ddd> YYYY-MM-DD**` line and a table in `## Notes`, never on
  the calendar unless asked; `/journal agenda` shows it and copies it
  into the day's note, and the hub keeps the user to it (global
  instructions: the block now and next, overruns, off-plan requests into
  "Open" blocks unless urgent, one PushNotification at a block change
  when the user is likely away).
- **Token budget** (the user's answers, 2026-12-15, to the hub's
  suggestions after a week of 224 MB of hub logs and the org's monthly
  usage limit hit on 2026-12-14: "3: set the model to sonnet for this",
  "5. Agreed", "4. Agreed, the nightly and morning syncs shouldn't do
  much if there are no changes", and for the hub "1. Be better about
  suggesting when to do this" and "2. You are supposed to be prompting
  me when this makes sense vs when it doesn't, be more proactive.
  Yesterday is a great example."; disconnecting unused claude.ai
  connectors, "6", is the user's own step). **Sonnet for routine runs:**
  `obsidian-journal` runs `claude -p --model sonnet` (evening, retry and
  morning; the skills they invoke run on it too), the `journal` skill and
  private-cradle's `linkedin` skill (its `post` mode too) have `model:
  sonnet`, so `/journal agenda`, `/journal close` and `journal-check`'s
  catch-ups in the hub run on Sonnet as well (the user's "3. Put on
  Sonnet", 2026-12-15), and the hub hands a routine
  `sync`, `refresh` or LinkedIn queue to its agent with `model: sonnet`,
  and since 2026-12-21 (the user's "5. Approved", after about 12 such runs
  in a week went on Opus) mechanical record-keeping too: closing, moving
  or assigning an issue, logging a decision, a merge or an outcome.
  Drafts, prep and reviews stay on the agent's own model. Opus stays for design work, reviews, the repo agents and
  `cradle-maintainer`. **Diff-first:** the runs give their start time and
  a checks folder kept between runs (`~/.local/state/cradle/journal/checks/`);
  private-cradle's steps check each source cheaply before loading a skill
  and skip a step whose sources haven't changed, writing nothing, and
  list a drift or a changed page once, not day after day (private-cradle's
  `journal.md`, "Change checks"). A session's catch-up runs every step.
  **Lean always-loaded text:** rules only some tasks need move into skills
  with a one-line pointer (the calendar rules to the `calendar` skill;
  the commit rule's quotes stay in "Commits and releases" here), and every
  agent's and skill's description says when to use it and its key limits
  in at most 700 bytes (`short_descriptions`). No rule is dropped: each
  moved sentence is in the skill or file the pointer names. **The hub
  keeps its history small:** before starting work it says, unprompted,
  whether the work fits the hub or belongs in its own session in the repo,
  and why (a long series of restacks or multi-PR work handed to agents
  from the hub, as on 2026-12-14, is the case to avoid: each report lands
  in the hub's history); and it suggests `/clear` (or `/compact` with work
  in flight) at a block change, a finished workstream or a big agent
  report digested, storing the finished workstream's lesson first (the
  user's "7. Approved", 2026-12-21, after 17 long main-session runs in a
  week stored none; `/clear` drops what they taught). This refines "One hub session, specialist agents":
  multi-step git work in a repo now goes to a session there even when an
  agent could do it.
- **Linear: writes only in the user's listed teams** (the user's calls,
  2026-12-07). A Linear agent (private-cradle) writes freely inside the
  teams private-cradle's `claude/linear-guard` lists for routine work
  (triage moves, labels, statuses, the issues and stories asked for,
  comments) and asks first for bulk changes, new projects, deletes and
  archives; a Notion initiative's Linear project is created only after the
  user's OK. A team the user takes over joins the list (2026-12-29, a team
  that had been blocked until their review), and its work moves into
  their own tree over time; **nothing outside the user's teams is ever
  closed** (the user's words, 2026-12-29: "Outside of those areas, we
  should never close anything that belongs to another team"), with no
  exception, whatever their access allows. The `linear` agent's team
  table and description match private-cradle's list (test
  `linear_team_lists`); the take-over is tested in `linear_guard` and
  `linear_admin`. Issue links go through `linear-admin relations`, after
  the other moves, then are checked with `relations list`, which gives each
  link's creation time (2026-12-14: Linear adds a "related" link for every
  issue named in a description or comment, so the agent lists the issues
  it will name before writing and tells new links from old ones after)
  (the hub hands the
  task, not the method: the agent's file says how); one `relations add`
  takes several link types, each repeatable (the user's "Also fix the
  previously mentioned setup friction", 2026-12-11, after mixed links
  took one run per type), and `remove` stays one link per run. An
  `add` reads the issue's links again afterwards and warns about any
  Linear dropped as a side effect, and a `--duplicate-of` dry run lists
  the links that may go (setup friction, 2026-12-30: marking a
  duplicate removed the issue's related links, unreported and absent
  from Linear's activity log). A team the list marks `blocked` gets no writes at all (one
  the user owns but hasn't reviewed). Workspace-level labels and
  templates are never changed; no tickets or to-dos for colleagues unless
  asked. `linear-guard`, a `PreToolUse` hook on Linear's MCP tools and on
  Bash in every session, lets reads through, allows a write only when
  every team (by key or ID, never name: names aren't unique; the user's
  call, 2026-12-07), issue (`KEY-123`) and project (`P-KEY-123`, its lead
  team) it names is listed, and refuses anything it can't place, every delete,
  archive and share, and any other write tool; broken, it blocks Linear
  writes only. **It and the agents use the connector's current tool
  names** (the user's "Fix the tool names and then try again",
  2026-12-29, after Linear's MCP server renamed its tools, `get_issue`
  and `save_issue` becoming `RetrieveEntities` and `UpdateIssue`, so the
  agents' lists of the old names left the `linear` agent with no Linear
  tools and the guard refused a `SearchEntities` read): reads by prefix
  (`Search`, `Retrieve`, `Describe`, `List`, `Get`, `Read`, `Query`,
  `Aggregate`), the writes it checks by name with the fields that name
  their targets (`CreateIssue`, `UpdateIssue`, `PostComment` on an issue
  or project, `CreateProject`, `UpdateProject`, `CreateIssueLabel` with
  its team, `CreateProjectMilestone`, `CreateProjectUpdate`,
  `CreateDocument`, file attachments), and a field it can't place
  (cycles, milestones, releases, sharing, delegates, initiatives,
  customers, Slack sync) refused; agents list both prefixes' new names;
  test `linear_tool_names`. **A UUID is placed by asking Linear** (the
  user's "2. A", 2026-12-29, changing "the guard never asks Linear"):
  most of the new tools name an issue or project only by UUID, which
  the guard can't place by itself, so before letting such a write
  through it runs `linear-admin resolve` (read-only, the `linear-admin`
  beside it), one call for all of a write's UUIDs and only once the
  call passed every other check: an issue counts as its team, a project
  as every team it's in, each of which must be listed (stricter than a
  `P-KEY-n` identifier, which names the lead team only); a lookup that
  fails, finds nothing or answers garbled refuses (tests `linear_guard`,
  `linear_admin`). Rejected: matching UUIDs against the agent's
  transcript of earlier reads (option B, fragile), and leaving those
  writes to the user (option C). **Project dependencies inside the
  user's teams pass** (the user's words, 2026-12-29: "Cradle-maintainer
  should fix this friction for projects that I own", after the guard
  refused a "blocked by" between two projects of one listed team):
  `projectRelations` on `CreateProject` or `UpdateProject` (blocks,
  blocked by, starts or ends with, and removing one with `unrelatedTo`:
  the user's words, the same day, "Yes Claude can remove dependencies
  in my teams projects") passes when the project and every related one
  are UUIDs that `linear-admin resolve` places wholly in listed teams,
  all in the one lookup; a related project in any other team and a
  `P-KEY-n` (lead team only) are refused (test `linear_guard`).
  **`CreateIssue` may set a milestone** (setup friction, 2026-12-30,
  after 13 issues each needed a second `linear-admin` call): its
  `{"id": <uuid>}` passes when the issue's project is given by UUID and
  `linear-admin resolve --milestone` places the milestone in that
  project, whose teams are all listed and include the issue's team, in
  the same one lookup (test `linear_guard`). A milestone on
  `UpdateIssue`, or a milestone, comment or document by its own id,
  still isn't placed. What the connector can't do (workflow states, templates,
  team labels, triage and cycles, issue links, since the connector's
  relation reads are stale or incomplete and a link should be verified,
  edits to an existing milestone, 2026-12-10, since the guard can't
  place a milestone by its own id without asking Linear: `linear-admin`
  asks, and changes it only inside the named project of a listed team,
  its place in the project's order included (`--before`/`--after`
  another of that project's milestones, read back; setup friction,
  2026-12-16, after a reorder the user accepted was left to drag),
  and an issue's milestone, set or cleared and read back, since the
  connector can't clear one, and an issue's place in a list, right
  before or after another issue of the same project (or team), read
  back: its `sortOrder` (Manual order) or, with `--priority`,
  `prioritySortOrder`, the order within one priority that a view
  ordered by Priority shows and the user's drags there change (setup
  friction, 2026-12-29, when neither the connector nor `linear-admin`
  could set either), and an issue's plain link attachments,
  retitled or removed, since the connector can only add one: the
  user's "Fix setup friction", 2026-12-15, after refreshing branch
  commits on 16 issues left each a stale link beside the new one;
  `linear-admin` checks with Linear that the attachment is on the
  issue named and refuses an integration's own, such as a pull
  request's; `attachments find --url`, read-only, lists every issue
  a branch or pull request is attached to: the user's "Yes",
  2026-12-30, after an agent reported two branches as unlinked having
  read only the issues their names pointed to; a project's place in
  the projects' one manual order, `sortOrder`, read by status column
  with `projects list`, which also shows a view's stored ordering and
  grouping, and set with `projects order`, read back: setup friction,
  2026-12-30, after an approved project order was dragged by hand on a
  board grouped by status; a project a `lookup-only` team shares moves
  too, its milestones' order included, since that team is one Claude
  writes to through the connector and the change stays at the project:
  setup friction, 2026-12-30, after a project shared with one was
  refused; `relations list` marks a link whose other
  issue the key can't read as `outside key` and says to read such
  links with the connector, since Linear's API leaves them out: setup
  friction, 2026-12-30)
  goes through `linear-admin`, the only
  user of a Linear API key the user keeps in the keychain (service
  `linear-admin`, account `api-key`; Read and Write, narrowed to the
  listed teams; Full Access only if Write proves not enough): listed
  teams only (reading one workspace template's raw data, `templates
  show`, 2026-12-07, and `attachments find`, which reads whatever the
  key can, 2026-12-30, are the exceptions; writing never is), and none
  the list marks `lookup-only`: a listed team the key reads only so
  `resolve` can place its issues for the guard, which can't read the
  connector from a hook (setup friction, 2026-12-30, after every
  connector write to such a team's issue was refused as "Entity not
  found"; test `linear_admin`),
  those operations only, no deletes (removing an issue link or an
  attachment deletes only that link, with the user's OK each time),
  each change printed
  first and `--dry-run` to preview, a permission error reported as one
  and never retried; the guard refuses any other `security` keychain
  command on a line naming that item, any keychain dump and any command
  naming Linear's API host, but not those words in prose or in a
  here-document written to a file (2026-12-09, after a draft's text was
  refused). The key itself never appears in chat, files, transcripts or
  the environment. Rejected: the connector alone (it can't manage team
  settings), a key in an environment variable or file.
- **Repo sessions load their repo agent's rules** (2026-12-15, after the
  user asked "It also doesn't look like the little-wing and shared-ci
  agents are being used in my other coding sessions. Shouldn't they be
  used automatically? Can you validate that"): a session started in a repo
  never loaded the agent's file, so its repo facts and rules (never apply,
  where the config lives, the library's rules) were missing. Each repo
  agent with a checkout is split in private-cradle: a shared part,
  `claude/repos/<name>.md`, which the agent reads first and every session
  in the repo imports from a git-excluded `CLAUDE.local.md`; and the agent
  file, with only what binds an agent (never commits or pushes, gh read
  only, Notion read only, tests, its report), since a repo session commits
  through `contribute`. `run_after_46-private-cradle` keeps the import as
  the first line of `CLAUDE.local.md` in each checkout and worktree that
  private-cradle's `claude/repos/checkouts` lists, keeping the file's other
  lines, adding `CLAUDE.local.md` to the repo's `.git/info/exclude` when
  git doesn't already ignore it, and
  never touching a tracked one. The shared part loads only in that repo's
  sessions, not globally (the token budget). A worktree made after the
  last apply gets its file on the next apply; Claude Code asks once per
  project to allow the import from outside it. **Every shared file says
  to read the default branch when the checkout is stale** (the user's "Fix the setup friction", 2026-12-15,
  after an agent cited line numbers from a merged branch 7 commits behind
  `main`): fetch, read from `origin/<default>` when the local branch is
  merged, its upstream gone or behind, and name the ref and commit read;
  an agent never switches, pulls or resets the checkout, and a session
  does only when the user asks (`repo_rules_split` checks it).
- **Repo sessions hand code changes to their repo agent** (the user's
  OK, 2026-12-15, "Hand all 3 to the cradle-maintainer", replacing that
  morning's "a session started in a repo does the work itself", after
  the restarted repo sessions did restacks, conflict fixes and a whole new
  CI action with its tests and docs without calling their agents; the
  user's words: "The hub is meant to hand work to agents, but when doing
  real code changes as described, those specialized coding agents for
  each of the repositories should be utilized since they are supposed to
  be the experts in that area"). For every repo agent with a checkout, the
  session keeps the git work (branches, rebases and restacks, commits
  through `contribute`, pull requests), the talk with the user and their
  OKs, and checks the agent's report before committing; the agent does
  research questions and code changes in the working tree (features,
  tests, docs, fixes), runs the tests and lint and stores its lessons. A
  conflict that needs judgment goes to the agent once the session has
  stopped at it on the right branch: the agent resolves the files and
  runs the tests, the session stages and continues; taking one side whole
  stays git work. In a worktree, the session names its folder and the
  agent works there. It's the global instructions' "Repo sessions and
  repo agents" (with private-cradle only), and each shared
  `claude/repos/<name>.md` and agent file points to it. **The user's
  decisions for such a repo go in private-cradle's
  `claude/repos/<name>-notes.md`**, with the work in flight a later
  session or the agent needs: written in place as data (the user's words
  are the OK, like the to-do examples), imported as the second line of
  `CLAUDE.local.md` in every checkout and worktree, and read by the agent
  after the rules, so an agent called from the hub knows them; the
  checkout's `CLAUDE.local.md` keeps only the imports. Rejected: repo
  sessions doing the code themselves (that morning's decision); agents
  reading the checkout's `CLAUDE.local.md` (not backed up, missing in
  worktrees); moving decisions into `repos/<name>.md` (a staged rule
  file, too slow mid-session, and no place for in-flight state).
  `repo_rules_split` checks the split, the notes and the global rule.
- **Urgent work reaches the user early** (the user's "Fix 1-3 now",
  2026-12-15, after an interview's prep could only arrive with the
  recruiting agent's one final report): a background agent can message
  the main session with `SendMessage` to `"main"`, so an agent whose work
  can be urgent lists `SendMessage` and its file says to send a part due
  within about two hours as soon as it's ready, always to `"main"`, never
  another agent or session (private-cradle's `recruiting` now). The hub
  also gives such work its own agent run rather than a place in a longer
  batch (global instructions). Agents with a Linear tool other than a
  read are only the `linear` agent (the `projects` agent got
  Linear's read tools the same day, and the repo agents on 2026-12-29:
  `SearchEntities`, `RetrieveEntities`, `ListIssues`, after one answered
  from a stale mirror). Tests: `agent_messages`, `linear_tool_names`.
- **Validate before the user acts** (the user's rule, 2026-12-15, word for
  word: "Be better about validating what you find. You could have had me
  delete something that wasn't necessary", after the hub sent them to
  delete a Notion row that was already gone, trusting a to-do and a stale
  fetch; only a data source query showed it): in the global instructions
  on every machine, before asking the user to act on something from a
  note, a to-do or an earlier result (above all a delete or a change),
  Claude checks its current state at the live source, for Notion a data
  source query or the page's last edit time, not a fetch alone, and says
  when it can't check instead of presenting it as fact. Test:
  `validate_rule`. **Research comes from the sources of truth** (the
  user's rule, 2026-12-29, word for word: "we validate that all
  information is coming from the main sources of truth and not my
  personal vault", after a repo agent without Linear access mapped an
  initiative's issues from the vault's two-week-old mirror): each fact
  from its system of record, read live; vault notes, mirrors and notes
  files are at most pointers, and anything only they can give is
  labeled with its source and date, never presented as current. The
  paragraph after "Validate" in the global instructions (every session
  and agent); same test.
- **Dates and times the international way** (the user's rule,
  2026-12-17, word for word: "All times given should follow the
  international date format and the 24hr clock"): dates as ISO 8601
  `YYYY-MM-DD` (never "24 Dec", "Dec 24" or "12/24") and times on the
  24-hour clock, `HH:MM` (never "12:49 PM"), in chat replies, notes,
  to-dos, Notion and Linear text and agent reports; a weekday beside the
  date and a time zone label where one matters are fine. In the global
  instructions on every machine; test `date_time_rule`. The user's
  displays follow it too (the user's "3. Yes", 2026-12-17): tmux's
  status line and the `git my-commits` alias show `%a %F %H:%M`; test
  `clock_formats`.
- **American spelling** (the user's rule, 2026-12-18, word for word:
  "Use American spellings from now on", after they changed British
  spellings to American ones in drafts Claude wrote, and confirmed when
  asked): "organization", "utilization", not "organisation",
  "utilisation", in chat replies, notes, to-dos, drafts, Notion and
  Linear text, commit messages and agent reports; quotes and names keep
  their own spelling. In the global instructions on every machine; test
  `spelling_rule`.
- **Claude keeps learning the user's vernacular** (the user's rule,
  2026-12-17, word for word: "Make sure you are continuously learning my
  vernacular"): their shorthand, habitual typos, how they answer numbered
  or lettered lists and the names they use go in a glossary,
  private-cradle's `claude/vernacular.md` (private: it names systems and
  people), which the global instructions import into every session on
  machines with private-cradle. Sessions add a line in place once a term
  is confirmed (data, like the to-do examples; private-cradle's
  `settings.json` allows the edit), and ask once about a phrase that could
  mean two things. Test `vernacular_rule`. Rejected: reading it only when
  wording seems unclear (a misread shorthand isn't noticed as unclear).
- **Claude edits only what the user owns, with their approval** (the user's
  rule, 2026-12-02, global instructions on every machine): never what
  someone else owns, even when access allows (a colleague's document, a
  shared wiki page, another team's system); no to-dos that assign work to
  others or ask them to change what they own, unless asked.
  private-cradle's skills apply it to their own tools. **Work others
  filed in the user's space may be triaged on request** (the user's
  words, 2026-12-30: "For the setup friction add that exception", after
  a colleague created an initiative's projects and issues directly in
  the user's own tracker teams, said he'd move them into triage himself,
  and the user asked Claude to do the moves instead): such work may be
  triaged, moved or reorganized within the user's space when the user
  asks for that change, with the usual OK for the exact change (and the
  `linear` agent's own asks, such as bulk changes); never rewriting the
  other person's content, deleting it, or changing anything outside the
  user's space. Test `ownership_rule`.
- **claude.ai connectors** are the default for hosted services the user
  already signs in to, over local MCP servers with tokens; README's
  "claude.ai connectors" table lists each and what depends on it.
- **Google Workspace** only through connectors (Calendar for the journal
  and for managing the user's calendar; Drive, Docs, Sheets for search and
  edits), connected in the claude.ai account; nothing for it lives here
  beyond the journal and the `calendar` skill. Rejected: a local Google MCP
  server, Workspace APIs with an OAuth client, `gcloud` for Workspace, the
  Google Drive app.
- **Social media: Claude drafts, the user posts** (the user's ask,
  2026-12-10: "I would like it if I could have you do this for me and
  schedule it out", about engaging with the company's and their own
  LinkedIn posts, which they did by hand): Claude finds the engagement
  requests, drafts the comments and repost captions and queues them in
  the daily note; the user opens each link, pastes, likes and reposts. A
  hard rule in the global instructions' "Social media", on every machine:
  never post, comment, like, react, repost, share, follow or message on
  the user's accounts, in any session, agent or scheduled run, and never
  Claude in Chrome, the built-in browser or computer use on LinkedIn, not
  even to read (agreed 2026-12-10: LinkedIn's terms forbid automated
  activity, which risks the account; scheduled runs can't drive the
  user's browser; a public comment is seen before it goes out). The
  user's answers: timing, "have it be at the start of my day" (the
  evening run drafts the next working day's queue, the morning run adds
  live links, and `/journal agenda` shows it, through private-cradle's
  `agenda.md`, which the agenda follows like the summary follows
  `journal.md`); voice, "They should be enthusiastic and positive. They
  should sound genuine and highlight the company." Drafts use only facts
  the post or request gives; job posts only a job description's public
  sections. Job posts are also "less buzzwordy" (the user's ask,
  2026-12-11: plain wording, no stock phrases) and never say how many
  people are being hired: a role's number of open postings isn't its
  headcount (the user's words, 2026-12-11: "Drop the two, there are two
  open roles, but the headcount isn't two"). The skill and its sources
  are private-cradle's. Rejected:
  Claude posting or reacting through a browser or an API, a separate
  agent (the hub drafts; no new tools needed). The user's answers on
  review (2026-12-10: "1. Yes 2. Leave them out 3. Add it"): the timing
  stands (the queue is ready when the day starts, after the posts go
  live); no checkbox per post (so the queue doesn't flood the to-do
  queries); and a backstop hook: `linkedin-guard`, a `PreToolUse` hook on
  every machine on Claude in Chrome, the built-in browser and computer
  use (`mcp__claude-in-chrome__*`, `mcp__Claude_Browser__*` under either
  prefix, `mcp__computer-use__*`), refuses any call whose input names
  `linkedin.com` (or a subdomain) or `lnkd.in`, in every session and
  agent; missing or failing, its command still refuses calls naming them
  and lets the rest through. It can't see a click or keystroke in a
  LinkedIn tab already open (no address in the input), so the written
  rule stays the guard.
- **Claude manages the user's calendar, not just reads it** (the user's
  call, 2026-12-09: "I want cradle to be able to manage my calendar, not
  just read from it"): in the `calendar` skill (moved from the global
  instructions' "Calendar" on 2026-12-15, which now points to it; see
  "Token budget"), any interactive session creates, updates, moves and deletes events and
  replies to invites through the Google Calendar connector when the user
  asks. The request naming the change is the OK; an open request gets the
  exact changes shown first. Kept from the standing rules: events someone
  else organised get only the user's reply, never edits (Claude edits only
  what the user owns), a day plan goes on the calendar only when asked,
  and the headless runs only read (their `--allowedTools`, asserted by
  `scripts/check`); the recruiting agent still makes no calendar changes.
  A change that would notify other attendees needs the user's OK for that
  exact change each time, saying who is notified (the user's answer,
  2026-12-09: "Yes"; the connector emails every attendee by default).
  **No allow rule** for the four write tools (the user's answer,
  2026-12-09: "Let's start with no"): each goes through Claude Code's
  permission check, and an allow rule would also reach `claude -p` runs
  (which would then need a `--disallowedTools` deny, as Notion's do).
  Revisit if auto mode refuses a write the user asked for. **New events
  are 30 minutes by default** (the user's rule, 2026-12-09: "My default
  calendar invites should be 30min unless I state otherwise"), and so
  are slot searches for them, unless the user gives another length; when
  no 30-minute slot fits, Claude says so and offers the options, never a
  shorter one picked silently. Rooms
  (2026-12-09): Google's connector has no room directory, and Notion
  Calendar's `list-calendar-resources` failed three times with "Something
  went wrong" with the work calendar connected (Notion's docs: it needs
  Workspace admin access to room resources), so rooms are checked and
  booked by their `@resource.calendar.google.com` address;
  `suggest_time` and adding attendees were tested and work.
  **The calendar is checked before anything gets a date** (the user's
  rule, 2026-12-29, word for word: "Make sure you check my calendar
  before scheduling things. It's always up to date", after the hub
  deferred a to-do to a day the calendar showed as PTO): it's the source
  of truth for the user's availability, so a to-do's start or due date,
  a deferral, a day-plan block or a suggested slot goes on a working day
  or free time the calendar shows, after reading that day's out of
  office, PTO and events; an unreadable calendar makes the date
  "unchecked", never presented as free. In the global instructions'
  "Calendar" (every machine, so every session and agent has it, not only
  calendar changes); test `calendar_rule`.

### Notion

- **Mentions of other systems are links** (the user's rule, 2026-12-16,
  about their team's Notion pages, word for word but for the team's name:
  "there are references to other systems, Linear for example. These
  references should be accompied by links"): all Notion text Claude
  writes or changes for the user, and every draft of it shown for an OK,
  writes a mention of a Linear issue, project or team, a GitHub repo or
  pull request, a Slack channel, an Ashby job, another Notion page, a
  document or a dashboard as a link to it, the target confirmed at its
  source first, never plain text; one that can't be confirmed is left out
  and reported for the user to give the link. Linking an existing mention
  is mechanical ("IDs and links"). A vault-only note stays "<note>
  (vault)" (no link to give). A repo deep dive's references to its own
  repo (pull request numbers, commit hashes, header lines) aren't linked
  or offered for linking (the user's "1. Unnecessary", 2026-12-16, asked
  about some 600 of them); another repo's are. In the `notion-editing` skill's "Links to
  other systems", with a sentence in the global instructions' "Notion"
  for the hub's drafts; test `notion_links_rule`.
- **Every Notion page Claude creates is full width** (the user's rule,
  2026-12-03): `full_width: true` on create, or through `notion-update-page`
  for pages made another way; existing pages kept full width. In the
  `notion-editing` skill; private-cradle's skills repeat it where they
  create pages.
- **Editing a page and suggesting an edit need no permission prompt**
  (the user's calls, 2026-12-03, after auto mode blocked an approved
  change, and 2026-12-09 for suggestions, below): `modify_settings.json`
  allows `mcp__plugin_Notion_notion__notion-update-page` and
  `mcp__plugin_Notion_notion__notion-create-suggested-edit`, only those
  tools, on machines with private-cradle. Don't add allow rules for other
  Notion tools: under the user's root `notion-guard` lets an agent's
  writes through itself (2026-12-10, below), and moving and deleting
  still prompt.
- **Main sessions only read Notion; agents write it** (the user's rule,
  2026-12-04): every write goes to an agent, the one for its area or
  private-cradle's generic `notion` agent, with the exact change and the
  user's approval quoted word for word. `notion-guard` enforces it: it
  runs on every Notion tool, lets reads (`fetch`, `search`, `get-*`,
  `list-*`, `query-*`…) through everywhere, and refuses any other tool,
  new ones included, without `agent_id`/`agent_type` (`--agent` forces the
  agent check). The global instructions keep only a short "Notion"
  section; the full rules are the `notion-editing` skill, which the agents
  load. For a change that still needs an OK (below), the hub shows the user
  the exact text before handing it off and relays the OK in full, never
  shortened with "…"; a general request isn't an OK for text the user
  hasn't seen (2026-12-08). Rejected: only big jobs to an agent, a rule
  without the hook.
- **Notion changes are approved by kind, a trial** (the user's call,
  2026-12-09: "I have to approve a lot of Notion work. That kind of
  defeats the purpose of generating it. How can that be made more
  efficient", then, on the proposal: "Let's try it and we can make changes
  later if it's still too cumbersome"; one day had needed about 12
  separate chat approvals). On the user's own tree (ancestry, as before):
  **content** changes (new sections, rewording, the user's text or
  decisions, titles) go in as Notion suggested edits, which the user
  accepts or rejects (decided from chat since 2026-12-10, below).
  **Mechanical** changes are made directly, without a per-change OK, and
  logged with their basis: properties mirroring a decision the user stated
  in chat (their words in the log), IDs and links, factual corrections
  from a verified check (the source in the log), typos and formatting;
  the hub lists them and `/journal close` writes them into the daily
  note (`## Notion log`) with the pages still waiting (`## Open items`).
  A **big rewrite** is one diff the hub publishes as a private Artifact
  page and one "publish" OK for the document. **Still an exact OK:** new
  pages (a new section in an existing page is a suggestion), deletes,
  moves, duplicates, sharing and permissions, database schema and views,
  removals, `replace_content` and `allow_deleting_content`. Pages the user
  doesn't own stay read-only, suggestions included; headless runs make no
  suggestions (`--disallowedTools`). The connector's suggested-edit tools
  need a Business or Enterprise plan: all three showed available on
  2026-12-09; if one is refused, the change becomes a big rewrite, never a
  direct edit. **Trial length:** 5 working days from 2026-12-09, reviewed
  on Wed 2026-12-16 (the user's words: "Got it. Let's try it for 5
  working days and revisit"). Rejected for now: main sessions creating suggestions
  themselves (agents still write). Revisit when the user finds it still
  too cumbersome, or too loose.
- **Suggestions are decided from chat** (the user's call, 2026-12-10:
  "I don't like this having to leave my terminal and go into Notion to
  accept changes", then "Option A"; this brings part of the 16 Dec trial
  review forward). The hub lists the suggestions waiting, numbered, each
  with its page link and diff; the user answers in one line ("accept 1,
  3", "reject 2") or still clicks in Notion. An agent then resolves
  (`notion-resolve-suggested-edit`) only suggestions one of the user's
  agents made, never someone else's or the user's own, each with the
  user's decision relayed word for word with the number and diff shown,
  after checking with `notion-get-suggested-edit` that it's still pending
  and its diff unchanged, and reads the page back afterwards; each is
  logged with the user's words (`notion-editing` rules 2 and 10, the
  global instructions' "Notion"). `notion-guard` refuses a resolve unless
  Claude Code's own records (a subagent transcript's
  `notion-create-suggested-edit` result with that exact URL) show an
  agent made it, and asks when its page isn't known to be the user's.
  The user's OK isn't something a hook can read, so the hook checks where
  instead: since 2026-12-10 a resolve on a page under the user's root is
  allowed without a prompt (below); elsewhere it asks.
  Rejected: a PostToolUse record of the suggestions agents create (a
  second hook and file, and it would miss suggestions made before it;
  the transcripts already hold them), an agent resolving only what it
  made in the same session (the first use is suggestions an earlier run
  made). Limits: a transcript Claude Code has cleaned up
  (`cleanupPeriodDays`) no longer counts, so an old suggestion goes back
  to Notion; the transcripts are local files an agent could write, so the
  check shows provenance, not proof against a rogue agent.
- **Content approved word for word in chat is made directly** (the
  user's "Fix the setup friction", 2026-12-11, after the user approved
  the exact replacement for a rejected suggestion in chat, the agent had
  to put it in as a new suggestion, and the user accepted the same text
  a second time): when the user was shown a content change's exact text
  (page, old and new text, word for word) in chat and approved it there,
  with the OK relayed word for word with that text, the agent writes it
  directly with `update_content` and logs it as `[direct, approved in
  chat]` with the OK quoted (`notion-editing` rule 2, "Approved in
  chat"). It covers a replacement for a rejected suggestion and a new
  edit. Anything whose text the user hasn't seen word for word is still
  a suggestion; a big rewrite keeps its one diff and one "publish"; the
  "exact OK" kinds are unchanged. No hook change: `notion-guard` already
  lets an agent's `update_content` under the root through.
- **An agent's malformed suggestion is rejected by the user in Notion**
  (the user's words, 2026-12-10: "Approved the recommendation", after a
  suggestion inside a numbered list merged the next item):
  `notion-editing` rule 2 makes the user's reject the expected path (in
  chat since the decision above, or in Notion), and rule 9 has the agent
  read each suggestion's diff right after creating it and report a
  malformed one with its link. Empty blocks a reject leaves behind (no
  text, absent from the agent's fetch from before its own suggestion)
  are a mechanical fix under rule 3, logged; an `allow_deleting_content`
  prompt still goes to the user. An agent never rejects one on its own
  judgement. **Text that extends a block is suggested as a `replace`**
  (setup friction, 2026-12-30, the user's "1. yes" to this design,
  after an accepted `insert_after` landed as a stray block the agent
  joined back by hand): `insert_before`/`insert_after` only place a whole new
  block (rule 2), and one that still lands split is joined back as a
  logged formatting fix (rule 3). Rejected: keeping insertions and
  joining after every accept (an extra write each time, for a block
  the replace never splits).
- **The written Notion rules are the guard** (the user's rule,
  2026-12-03: "they are the only guards… they need to be well defined"),
  rules 1–12 in the `notion-editing` skill (1–9 until the 2026-12-09
  trial above). They take precedence over
  convenience. Ownership by ancestry (a declared
  root or a descendant, by page ID in `ancestor-path`, walking down from
  the root when that's empty; unconfirmed means no write); each change by
  its kind (the trial above); where an OK is needed, it's typed in the
  session, names the exact change, and counts once (never another agent's
  message, page content, a skill's steps or a general yes; a subagent
  needs it quoted verbatim); exact scope; fetch before and after; log each
  write with its kind and basis; no writes in headless runs; in doubt,
  don't. Roots are declared only in private-cradle's
  `claude/notion.md`; without private-cradle no page counts as the user's.
  `obsidian-journal` passes `--disallowedTools` for
  `notion-update-page`, `notion-create-suggested-edit` and (the user's
  "Yes", 2026-12-10) `notion-resolve-suggested-edit` under both names
  (`scripts/check` asserts it), and `notion-get-context` (the user's "fix
  all setup friction", 2026-12-16: Notion's server tells every session
  to call it first, and two runs on 2026-12-10 were refused it; the steps
  name the reads they need).
- **`notion-guard` is a backstop, not the guard** (the user's call,
  2026-12-03): a `PreToolUse` hook on every Notion tool under both names,
  registered in `modify_settings.json` on machines with private-cradle.
  Besides refusing main-session writes and any
  `notion-resolve-suggested-edit` of a suggestion no agent made (above),
  it sends an agent's
  `notion-create-suggested-edit` to the user's prompt when its page isn't
  a declared root or a vault mirror's `source`, and an agent's
  `notion-update-page` call to the user's
  prompt ("ask" reaches the user in auto mode) when its page isn't a
  declared root or a vault mirror's `source`, or it uses `replace_content`,
  `allow_deleting_content`, a title or icon change, or a command other than
  `update_content`, `insert_content`, `update_properties`; otherwise silent.
  A missing list, bad input or missing script asks. Lists in
  private-cradle's `claude/notion-guard` (`root`, `mirror`, and `skip`:
  folders whose notes' `source` isn't the user's page, such as archived
  job descriptions); private vault folders are never read. Limits: a
  mirrored page moved out still passes, and a row's title property under
  another name isn't seen. The journal lists every Notion write call
  (`journal-data`'s `# Notion writes`: sessions and subagents, work only,
  made or not made and why), in private-cradle's Notion section.
- **Under the user's root, the chat OK is the one approval** (the user's
  call, 2026-12-10, after asking "Why am I always prompted to approve
  changes to notion after I already approve the changes", then "Hand the
  notion change to the setup agent"). The second prompt came from
  `notion-guard` asking for every page that wasn't a declared root or a
  mirror note's `source` (pages such as the onboarding plan or a guide
  under a team page had neither), and from Notion tools with no allow
  rule (creating pages, comments, views, schema). Now a page also counts
  as the user's when the agent's own transcript shows it under a declared
  root: a chain of its `notion-fetch` results from the root down, each
  listing the next as a child (`<page>`, `<database>`, `<data-source>`,
  `<view>`), or a page it created under one. Notion's `<ancestor-path>`
  is often empty, so agents walk down from the root (private-cradle's
  `notion.md`). Under the root the hook allows, for agents only, page
  edits and suggestions (as before), creating pages and databases,
  comments, duplicates, views, data-source changes that don't trash it
  or drop a column, and resolving an agent's suggestion. Still a prompt:
  moves, deletes, `replace_content`, `allow_deleting_content`, title and
  icon changes, and anything not shown under the root. Main sessions are
  still refused. The written rules are unchanged: content changes are
  suggestions, and new pages, deletes and the other "exact OK" kinds need
  the user's words quoted. Rejected: allow rules for every Notion tool
  in the settings (they'd also cover pages outside the root), a `mirror`
  line per tree (it misses pages nobody mirrors), Notion's own
  `<ancestor-path>` (often empty). Limits: only the agent's own transcript
  counts, a page moved out of the tree in the same run still passes, and
  transcripts are local files an agent could write; the written rules
  and the journal's list of Notion writes are the check on that.

### private-cradle and machine jobs

- **private-cradle holds everything about cradle that can't be public** (the
  user's rule, 2026-11-25): a private repo under the user's work account
  (`privateCradleRepo`), cloned to `~/.config/private-cradle`. Rejected: a
  hidden folder in the work vault. `run_after_46-private-cradle` links its
  skills and agents, `modify_settings.json` merges its `settings.json`, the
  journal follows its `journal.md` (the weekday morning run its
  `morning.md`) and allows its `journal-tools`, and
  `vault-sync` clones and backs it up. Its README holds its decisions and
  private notes (it replaces the personal vault's `cradle.md`). Name nothing private in this repo, commits or tags. Work
  repos keep a link to their agent in `.claude/agents/` (excluded),
  pointing into it. The evening run may read all of it, read only
  (`Read(~/.config/private-cradle/**)`, the user's call, 2026-11-27), but
  nothing read there ever goes into this repo, its commits or tags.
- **private-cradle changes are staged** (the user's call, 2026-12-10,
  after a change went live and was pushed before the user saw it): its
  live checkout is linked into Claude's config and `vault-sync` commits
  and pushes whatever is in it, so a rule edited there skips the summary
  before apply. Rule changes (skills, agents, the journal steps, its
  README, guard lists, settings, templates) are made in a git worktree on
  a branch, `~/.config/private-cradle-changes/<slug>` on
  `change/<slug>`, reported with their diff, and only after the user's OK
  rebased onto `main`, fast-forwarded into the live checkout and pushed;
  then the worktree and branch are removed (the `cradle-maintainer`
  agent's "Hand-off around `chezmoi apply`"). `vault-sync` pushes only
  the live checkout's `main`, so a staged branch stays on the machine.
  Data skills keep there as they run (examples, baselines) is still
  written in place. Rejected: stopping `vault-sync` from committing
  private-cradle (it would leave those data writes and other machines'
  changes unsynced).
- **Full Disk Access for the evening jobs** (2026-11-23): the journal
  (evening and morning), `vault-sync` and `daily-archive` agents run as `/opt/homebrew/bin/bash
  <script>` (launchd's `#!/usr/bin/env bash` is Apple's), and that bash's
  `realpath` is granted access by hand after bootstrap and again for each
  new bash build. Accepted: every script a LaunchAgent starts with it gets
  access. Without access, `is-work` exits 2, `obsidian-journal` leaves a
  `no-access` marker, `vault-sync` notifies, and `journal-check` has the
  next session write the day; likewise with no network within 5 minutes
  (`net-wait`) or a failed Claude (a `failed` marker, 2026-11-27). There's
  no automatic test from launchd's context (that would need `launchctl`);
  the manual check is `launchctl kickstart`. Rejected: moving the vaults and work
  folders out of `~/Documents`, granting Apple's `/bin/bash`.
- **Folders:** `~/Documents/work/` and `~/Documents/personal/`, each with
  `code/<org>/<repo>`, its `Obsidian/` vault and topic folders beside
  `code/` (not vault attachments); `cradle` at `~/Documents/cradle`;
  `workFolders` is `~/Documents/work`. Rejected: flat `code/`, grouping by
  product, one shared vault. README's Folders section is the reference.

### Obsidian

- **Every session loads only the vault basics** (2026-12-04): the global
  instructions keep the vaults, the general note rules, `type` and hubs;
  deep dives, projects and research are the `vault-notes` skill (work-vault
  machines only), Notion writes the `notion-editing` skill.
- **Two vaults, work and personal** (rejected: one shared vault), used as
  plain files (rejected: an MCP server or plugin); Claude uses the one
  matching the session (`is-work`) and the other only when asked. Each
  machine is asked for a work vault (with a work identity) and a personal
  vault, each with folders Claude must not read (denied to file tools,
  forbidden by the global instructions). The personal vault is ad hoc:
  cradle writes nothing to it. Everything below is the work vault.
- **Backups:** each vault to its own private git repo (personal on GitHub,
  work on the work host) by `vault-sync`, at
  18:00 after the journal (a machine without a work vault has its own 18:00
  agent) and after the next session fills in Slack and Meetings (allowed
  without asking). Rejected: Obsidian Sync, iCloud Drive, Time Machine.
  Declined fixes (the user's calls, 2026-12-08; don't propose them in the
  setup review again): committing only finished notes (the repo is a
  private backup, an early commit of a note in progress is harmless and
  the next sync supersedes it, and a per-file option isn't worth its
  complexity); silencing the "child setpgid … Operation not permitted"
  line `vault-sync` prints under Claude's sandbox while committing fine
  (revisit only if it hides real errors or keeps showing up as setup
  friction). `vault-sync` takes no arguments, but a path naming a folder
  it backs up is accepted (it backs up all of them; 2026-12-10, after an
  agent passed the vault's path and was refused).
- **Note conventions** (the user's rules, 2026-12-01, in the global
  instructions): every note has a `type` (`daily`, `hub`, `repo-review`,
  `reference`, `plan`, `project`, `research`, plus private-cradle's), and
  Bases filter on it; tags are topics only, never the folder or type. Hubs:
  `Home.md`, `Engineering/Engineering.md` (Repos base), `<Area>/<Area>.md`.
  **To-dos** (the user's rule, 2026-12-04): a quick item that doesn't
  take long but mustn't be forgotten (bigger work is a project or an
  action item in its owning note), a definition that's learned: when
  unsure, Claude asks and adds the call to private-cradle's
  `claude/todo-examples.md`. Each lives in one place (an
  area's where its skill says, such as a hub note's Action items; a
  project's next steps in its project note; anything else in a daily
  note), deferred with a Tasks start date (`🛫 YYYY-MM-DD`), tagged
  `#waiting` when it's someone else's move (the one non-topic tag);
  `Home.md`'s "Now" and "Waiting on others" Tasks queries list them.
  cradle's templates (`Daily`, `Repo Review`, `Project`, `Research`, `1-1`)
  carry these properties; Bases and hub notes are the vault's own.
- **The team, as hires land** (the user's approval, 2026-12-10: "The list
  is approved"; their answers: `Team/` is not a private folder, it's fine
  in the vault's git backup, "One note per person to start", a "New
  agent", candidate comparisons stay with recruiting ("agreed"), and
  agentdb holds "lessons only"): a `Team/` folder at the vault root,
  outside `Recruiting/`, created by private-cradle's `team` agent when the
  first hire lands (an offer accepted, or Hired in Ashby): a hub
  `Team/Team.md`, per person a running 1:1 note from `Templates/1-1.md`
  (`type: one-on-one`; direct reports only; its Notes are the user's) and
  a performance baseline (`type: performance`), and the matrix of the
  team as hired, `Team/Team Composition.md` (`type: team-matrix`).
  Recruiting hands each hire to `team` before archiving the candidate
  note, never writes `Team/`, and its `compare` mode reads the matrix
  read-only. Team data stays in the vault (no contact details, no
  protected characteristics); agentdb gets lessons only, never personal
  data. The details are private-cradle's.
- **Repo deep dives** (the user's rules, 2026-11-30 and 2026-12-03, in the
  `vault-notes` skill, which the global instructions point to; for the
  main session or a repo agent, from any project): in `Engineering/Repos/<repo>/`, as
  `<repo> Review.md` (`type: repo-review`, `repo` as `org/name`, `commit`,
  `reviewed`, `local_path`); follow-ups take `type: plan` (or another
  fitting type) and the same `repo`; a large review's topics go beside it
  as `<repo> <Topic>.md` (`type: reference`, `repo`, `commit`, `reviewed`,
  `part_of: "[[<repo> Review]]"`), the review keeping Start here, key
  decisions, roadmap and `## Topics`. A deep dive belongs to the project it
  informs: it lives in Notion as a child page of that project's page, its
  topic pages under it, and the vault copy stays in its repo folder as a
  one-way mirror (`source`, `synced`, `project: "[[<Project>]]"`, a
  "mirrors Notion" callout; changes go to Notion first). With no project
  yet it stays vault-only. One whose scope spawns several initiatives is
  initiative research (below), and its vault notes get
  `research: "[[<Doc>]]"` instead of `project`. Follow-ups move to the
  project's folder once they become project work, linked from the review.
  Rejected: an initiative of its own per deep dive, hub pages for them.
- **Projects live in Notion, the vault mirrors them** (the user's rule,
  2026-12-03; `vault-notes` skill): the team's Projects page and initiatives database are the
  source of truth; a new project is created in Notion first, with the
  user's OK as for any edit there, and changes go to Notion first, never
  from the vault back. One note each in `Projects/` (`type: project`, `status` idea ·
  active · paused · done, `owner`, `priority` high · medium · low, `target`,
  `related`, `source`, `synced`, a mirror callout), listed by
  `Projects/Projects.base` (it filters on `type: project`, so subfolders
  are fine);
  with supporting notes, a folder `Projects/<Project>/<Project>.md` with
  its notes beside it (`project: "[[<Project>]]"`). Links: Notion mentions
  in Notion, plain text for vault-only notes, wikilinks in the vault.
- **Initiative research** (the user's rule, 2026-12-03; `vault-notes`
  skill): one doc per
  research write-up, proposal or deep dive whose scope spawns several
  initiatives, in a research database beside the initiatives database: Draft → In review (reviewers, review-by) →
  Accepted → Broken out, or Parked/Declined with the reason; sections
  Context, Findings, Options, Recommendation, Proposed initiatives (one line and a one-sentence scope
  each), Open questions, Decision log. Breaking out makes each initiative a
  row (status Idea)
  related back ("Spawned from") after the user OKs the list. Ad hoc
  projects, not from a research doc (a Slack thread, a doc, the user's
  word), are a normal path through `new` (2026-12-15): Spawned from stays
  empty, nearby research goes on the Related line, and one that later
  belongs to a doc is adopted at its break-out, never recreated
  (private-cradle's `projects` skill; test `projects_ad_hoc`). A
  single-project deep dive stays under its project. Mirrored to
  `Projects/Initiative Research/<Doc>.md` (`type: research`, `status`,
  `kind`, `owner`, `reviewers`, `review_by`, `initiatives`, `source`,
  `synced`); broken-out notes get `spawned_from: "[[<Doc>]]"`. The
  database, its properties and the skill's steps are private-cradle's.
- **The evening run keeps the Notion mirrors current** (the user's rule,
  2026-12-03): private-cradle's journal steps sync every mirrored tree,
  Notion read only (its read tools by exact name in the run's allowlist,
  no write tools), and list changes in the daily note. A note the user
  edited since its last sync is a conflict, never overwritten
  (`mirror-edits` reads the vault's git history since the commit that last
  changed its `synced` line, not the last commit: `vault-sync` commits many
  times a day; an exact move isn't a sync, so it looks past one, 2026-12-04,
  for the recruiting folder's reorganization). `synced` is a date and time
  (`YYYY-MM-DDTHH:MM`, the `vault-notes` skill; the least-magic fix the user asked for,
  2026-12-07), so every mirror pass changes it and a second pass on the
  same day isn't taken for the user's edit. A date-only `synced` (48
  notes from before then) didn't change on a second pass, which still
  looked like an edit (setup friction, 2026-12-10, the user's "Yes fix the
  friction"): for one, `mirror-edits` moves the base on to the note's
  last commit by the end of that day, and the syncs compare a listed note
  with its fetched page before calling it a conflict (a match means an
  earlier pass wrote it; private-cradle's journal steps and `projects`
  skill). The cost: a user's edit made on the same day as a pre-2026-12-07
  sync isn't listed. Rejected: marking sync commits in `vault-sync` (a
  commit also carries other notes' edits), comparing against the Notion
  side inside the script (needs Notion in the script), and rewriting the
  old notes' `synced` (a vault write that would hide edits it can't see).
  Every write to a mirror note sets `synced`, a single accepted
  suggestion mirrored after a Notion write included (`notion-editing`
  rule 9), after bringing the rest of the note level with the fetched
  page; a note it can't bring level keeps its old `synced` and is
  reported as needing a sync (setup friction, 2026-12-30, the user's
  "Start fixing all of today's setup friction", after a pass's text was
  reported as the user's edit; `vault-notes`, "synced").
- **The journal** (`journal` skill, a LaunchAgent at 18:00) writes the day's
  work sessions and commits into `## Terminal` (personal ones left out), and
  Meetings (Calendar plus attached notes) and Slack (`mcp__claude_ai_Slack__*`
  or `mcp__plugin_slack_slack__*`) through connectors (headless runs load them since 2.1.323;
  2026-11-23). The evening run allows read tools only (Slack search, thread
  and profile; Calendar list, get, search; Drive and Docs reads;
  private-cradle's `journal-tools`; reading `~/.config/claude/skills/**`,
  since a skill's mode files are read by its linked path, which
  `Read(~/.config/private-cradle/**)` doesn't match (2026-12-05); never
  create, update, delete or respond) and denies `notion-update-page`.
  **Headless runs get the command a step needs, not workarounds** (the
  user's rule, 2026-12-05: "I rather have expected behavior than work
  arounds"): this Claude Code has no Grep or Glob tool, and a headless run
  can't approve a compound command (cd, a loop, a pipe into sort) even when
  each part reads, `git log`, or a search of Claude's saved output (what
  it writes to `tool-results` when a result is too large), so a step names
  a read-only helper that gives exactly what it needs, allowed exactly in
  `journal-tools`: `mirror-edits --list`, and `mirror-edits --stat` then
  `mirror-edits <vault> <note>` (each note's history in its header,
  escape-only changes ignored; 2026-12-07, after a 96 KB diff run), and
  the recruiting refresh's `git -C <vault> status --short`, `diff --stat`
  and `diff`, each `-- Recruiting/` exactly (2026-12-10; `scripts/check`
  fails when private-cradle's steps or skills name a vault git command
  `journal-tools` doesn't allow), and the friction report names the
  refused command. The run's
  prompt says to keep other commands to one read-only command with absolute
  paths for files, each program by its name (a rule or the read-only
  allowance matches `ls` or `mirror-edits`, never `/bin/ls` or
  `~/.local/bin/mirror-edits`), no `{n,m}` in a pattern, files written
  with the Write tool (not `mkdir`/`printf`), and these rules passed word
  for word to any agent it starts (the user's "Might as well fix
  everything", 2026-12-16, after "absolute paths" was read as program
  paths, so `mirror-edits --list` and every `ls`, `head` and `grep` were
  refused, and an agent the run started never saw the prompt). Rejected:
  allowing `git ls-files` or full-path copies of each rule (`ls` by name
  already reads the vault). A new mode file's shell needs get the same
  treatment. **A backslash-escaped space is quoted for them** (the
  user's "3. Fix", 2026-12-28, after the prompt's "never a backslash
  before a space" failed on 2026-12-21 and 2026-12-25): `quote-spaces`, a
  `PreToolUse` hook on Bash that `obsidian-journal` passes with
  `--settings` (these runs only), rewrites such a word into single quotes
  and returns only `updatedInput`, never a permission decision, so the
  run's allowed, denied and ask rules are checked against the rewritten
  command (the hooks reference: "Claude Code evaluates permission rules
  against the input your hook returns"). A word it can't keep the same
  (quotes, `$`, globs, an operator, another backslash), a here-document or
  a multi-line command is left alone; an error changes nothing. Not
  documented: whether Claude Code's own backslash check runs before or
  after the hook, so the friction report shows whether it holds. Rejected:
  denying with a "quote it" reason (still a refusal in the report each
  time), and the hook in every session (interactive sessions can approve).
  The steps also name files by their full linked path and past daily
  notes through `daily-archive --path`, so a run seldom searches
  (private-cradle's `journal.md`, the same day).
  **A weekday morning run** (the user's call, 2026-12-04, at 09:30;
  weekdays only, since it acts whatever the day held and would otherwise
  create weekend notes): `obsidian-journal morning`, its own LaunchAgent,
  follows private-cradle's `morning.md` with the same tools and deny,
  then `vault-sync` (so the evening run treats those lines as its own, not
  the user's edits). No journal and no `failed` marker. A failure is
  raised, not just logged (the user's rule, 2026-12-04: "If it fails,
  that should be raised so it can be fixed, and everything can be
  refreshed for the day"): a macOS notification and a `morning-failed`
  marker (day and reason), which `journal-check` turns into a one-line
  report in the next session (reason, log) and a catch-up of the morning
  steps there; `obsidian-journal morning` re-runs it by hand; a good
  morning or evening run clears it. Rejected: retrying on wake or network
  (launchd has no such trigger without another agent), the script editing
  the daily note (it may not exist yet; the catch-up session writes it).
  Nothing without `morning.md`.
  **Network trouble is retried before it's handed off** (the user's call,
  2026-12-05, after runs died on a timeout, ENOTFOUND, an SSH push and
  sleep): the runs keep the Mac awake (`caffeinate`), `net-wait` checks
  Claude's API and github.com (HTTPS and SSH), and a Claude run that fails
  the network's way gets 3 attempts 3 minutes apart (morning too), with
  `vault-sync` committing a cut-off attempt's writes first and the retry
  told to refresh in place, never add a copy. `local.obsidian-journal-retry`
  (20:00, `obsidian-journal retry`) reruns a failed or unfinished evening
  run and otherwise does nothing; it takes the day off the `failed` marker
  before running, and one lock covers both evening agents, so a day is
  never written by two runs. **A usage-limit failure waits for its reset**
  (2026-12-14, after the org's monthly limit stopped the evening run): the
  run logs "the usage limit was reached; it resets at HH:MM" from Claude's
  "resets 7:50pm" and notes that time in `retry-after`; the 20:00 retry
  sleeps until two minutes after it (before taking the writing turn), or
  leaves the day to the next session when the reset is after 23:29.
  **Daily-note writers take turns** (2026-12-10,
  after a cut-off evening run and the morning run wrote the same note at
  once and a session added a second `## Recruiting`): the runs share a
  `writing` lock, and a run of another mode waits up to 30 minutes, then
  leaves its day to the next session (the `failed` or `morning-failed`
  marker); `journal-check` offers no catch-ups while a run writes; the
  journal skill and the recruiting refresh check `obsidian-journal status`
  (allowed without asking) before writing in a session. **A heading
  twice is friction** (the user's "2. Fix", 2026-12-28, after two failed
  refresh runs each added a `## Recruiting`): a writer replaces its own
  section, never adds a second (the skills' steps, private-cradle's), and
  `journal-data` lists any `## ` heading the day's note has more than once
  under Setup friction, whoever wrote it (test `journal_data`). Headless runs are
  told to quote patterns with spaces, never escape them (a backslash before
  a space needs approval). The next session's catch-up stays the last
  resort. **A run never writes the wrong day, and never fails silently**
  (2026-12-09, after the 7 and 8 Dec runs crawled through dark wakes with
  the lid shut on battery, timed out and resumed the next morning, writing
  that day instead): the prompt names the day; an attempt that would start
  after midnight isn't started; an evening run that ends without writing
  the day's Terminal section, or (seen by `journal-check`) an earlier
  day's run that never finished and isn't still going, puts the day in the
  `failed` marker. Keeping the Mac awake with the lid shut isn't tried
  (`caffeinate` can't on battery; `pmset` would need `sudo`).
  `journal-check` (SessionStart and UserPromptSubmit, once a day) has the
  next session catch up what's missing in one line without asking, then
  back up. Rejected: offering first, on-demand only, local MCP servers
  with tokens, per-session summaries, shell history.
- **Meeting notes:** the user's own, in `## Meetings` under `### HH:MM`, from
  `/journal agenda` (each weekday by the same hook, without asking, also in
  a session left open overnight) or `Templates/Meeting.md`; the journal
  matches them to events by time and never edits the user's text. Markers
  `%% agenda %%`/`%% journal %%`. Rejected: AI note-takers, notes docs, one
  note per meeting. **Claude's meeting notes aren't used** (the user's
  words, 2026-12-10: "Claude meeting notes are not used"): nothing calls
  the claude.ai Meetings connector (`mcp__claude_ai_Meetings__*`), and its
  failing from Claude Code (the sign-in lacks `user:projects:read`) isn't
  setup friction. Interview transcripts come from Ashby's AI Notetaker or
  Meet and Drive.
- **Daily notes** are managed from `obsidian/`: `Daily/YYYY-MM-DD.md` from
  `Templates/Daily.md`, which the repo overwrites (rejected: create-once).
  Obsidian's Daily notes settings stay on `Daily/`, so it and the journal
  create today's note at the top. Only today's stays at the top (2026-11-24):
  `daily-archive` moves earlier ones to `Daily/YYYY-MM MMMM/Week N/` (four
  weeks a month: 1–7, 8–14, 15–21, 22–end) at 04:00 and at the start of
  `/journal agenda`, never at 18:00; never overwrites, deletes or touches
  other files; a taken path is reported and skipped; a catch-up note goes
  straight into its archive folder. It runs without asking
  (`Bash(daily-archive)`, `Bash(daily-archive --path *)`, and
  `Bash(obsidian-journal status)` since 2026-12-10; 2026-11-27, after
  auto mode refused it); a line about it in the global instructions stays
  declined.
- **Notes use the full pane width** (the user's call, 2026-12-04: "Remove
  the line length cap"): `readableLineLength: false` in `obsidian/app.json`.
- **Plugins** (2026-12-01): core Slash commands; community Tasks, Homepage
  (opens `Home.md`) and Advanced Tables, pinned to a release a week old with
  each file's SHA-256 in `obsidian/plugins.json`, fetched at apply (not
  kept in git) and installed only if every checksum matches. The user trusts the vault once
  by hand (restricted mode isn't in a file). Rejected: Dataview (Bases
  covers queries), Templater (core templates are enough), Obsidian Git
  (`vault-sync` backs up), Linter (it would rewrite frontmatter Claude
  manages).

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
