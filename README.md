# cradle

Configuration for an Apple Silicon Mac, built on three tools:

- [chezmoi](https://chezmoi.io) applies dotfiles from this repo, filling in
  per-machine values (name, email, signing key) through templates.
- [mise](https://mise.jdx.dev) installs every command-line tool: languages,
  Neovim, tmux, kubectl, Claude Code and the rest
  ([config](dot_config/mise/config.toml)). New releases wait a week before
  mise installs them, so a bad release is usually pulled first.
- A [Brewfile](Brewfile.tmpl) covers only what mise can't: bash (the login
  shell), bash-completion, mise itself, and GUI apps (Obsidian, and Ghostty
  unless the machine uses Rex). git is Apple's, from the Command Line Tools.

Each machine picks its terminal when it's set up: Ghostty with tmux (the
default), or Rex (see [Terminal](#terminal-ghostty--tmux-or-rex)).

## Getting started

Setting up a new Mac takes three stages: things to have ready, the bootstrap
run, and a few steps only you can do afterwards.

### Before you start

**The Mac**

- An Apple Silicon Mac, signed in to a user account that's an administrator.
  Homebrew, adding bash to `/etc/shells` and changing the login shell all ask
  for its password.
- iCloud's **Desktop & Documents Folders** turned off (System Settings → your
  name → iCloud → iCloud Drive). Everything lives under `~/Documents`, and
  iCloud syncing breaks git repos there.
- An internet connection. Bootstrap downloads Homebrew, the apps and every
  mise tool.

**Accounts**

- **Personal GitHub account.** Note its noreply email (GitHub → Settings →
  Emails, "Keep my email addresses private"): commits use it, and it keeps
  your real address out of public repos.
- **Work identity** (skip on a personal-only Mac): your work email, the work
  git host (`github.com`, `gitlab.com` or a self-hosted name), your account
  there, and the orgs or groups that are work, exactly as they appear in repo
  URLs, plus your work account's own name if any work repos live under it
  rather than in an org. The orgs are required when the work host is `github.com`, since
  personal repos are there too.
- **Two private repos for the Obsidian vault backups**, with their SSH URLs.
  Each should be empty, or already hold that vault's notes. The personal one
  goes on your GitHub account. The work one goes on the work host, in a work
  org or under your work account (then give that account's name as a work
  org too), so it's committed and pushed as work. Skip a repo to leave that
  vault without a backup.
- **A private repo for private-cradle** (optional, with a work identity):
  the private side of this repo, for anything about the setup that can't be
  public, like your work skills, agents and settings. It goes under your
  work account, like the work vault's repo. Give its SSH URL, or leave it
  blank (see Claude Code).
- **claude.ai account** for Claude Code, with its connectors connected at
  claude.ai → Settings → Connectors (see [claude.ai connectors](#claudeai-connectors)):
  Slack and Google Calendar for the journal (Calendar with write access,
  so Claude can manage it when you ask), and Google Drive, Docs and
  Sheets. They belong to the account, so this is done once, not per
  machine.
- **Discord account in the Rex Beta Discord**: needed to download Rex if
  this machine will use it, and optional otherwise, for the `superlogical`
  MCP server.

**Your answers to chezmoi's questions.** Bootstrap asks these once; the
answers stay on the machine in `~/.config/chezmoi/chezmoi.toml`, never in
this repo. The work questions come only when you give a work email; a vault's
other questions only when you give the vault.

| Question | Answer |
|---|---|
| Full name | As on your commits |
| Personal git email | Your GitHub noreply address |
| Work git email | Blank on a personal-only Mac |
| Work git host | e.g. `github.com` |
| Work orgs, groups or accounts | Space-separated, as in repo URLs. Include your work account's own name if work repos live under it (e.g. the work vault's backup repo) |
| Folders for Claude's work memory | `~/Documents/work` |
| Work Obsidian vault folder | `~/Documents/work/Obsidian` |
| Work vault folders Claude must not read | Folder names inside the vault, `;` between them |
| Private git repo for the work vault | Its SSH URL |
| Personal Obsidian vault folder | `~/Documents/personal/Obsidian` |
| Personal vault folders Claude must not read | As above |
| Private git repo for the personal vault | Its SSH URL |
| Terminal | `ghostty` (Ghostty with tmux) or `rex` (Rex, installed by hand) |
| Private git repo for private-cradle | Its SSH URL, or blank (asked with a work identity) |

### Run bootstrap

In Terminal (Ghostty isn't installed yet), as yourself, not with `sudo`:

```sh
git clone https://github.com/discreet/cradle.git ~/Documents/cradle
~/Documents/cradle/bootstrap.sh
```

On a fresh Mac, `git` first offers to install the Command Line Tools; run the
clone again once they finish. The clone uses HTTPS because the Mac has no SSH
key on GitHub yet. chezmoi remembers where the repo is.

While it runs, be ready for:

- **Your Mac password**, for Homebrew, `/etc/shells` and the login shell
  (some apps may ask too).
- **A passphrase for each new SSH key**: the personal key, and with a work
  identity a work key. It's saved in the macOS keychain, so you type it once.
- **chezmoi's questions**, with the answers above.

What it does, in order: installs Homebrew and mise; creates the personal SSH
key if there isn't one; switches the clone's remote to SSH and turns on the
repo's commit message hook; runs `chezmoi init --apply`, which asks the
questions, installs the Brewfile, writes the dotfiles, runs `mise install`,
registers Claude Code's MCP servers and loads the LaunchAgents; creates the
work SSH key, with a work identity; creates the folder layout (see Folders)
except vault folders with a backup repo, which `vault-sync` clones later;
makes Homebrew's bash your login shell; and installs Neovim's plugins at the
versions in `lazy-lock.json`. It ends by listing the steps below.

### After bootstrap

1. **Add the SSH keys to their accounts.** On GitHub (Settings → SSH and GPG
   keys), add `~/.ssh/id_ed25519.pub` twice: once as an Authentication key
   and once as a Signing key. Add `~/.ssh/id_ed25519_work.pub` to your work
   account on the work host the same way (as a Signing key too, if the host
   supports SSH signatures). Commits show as Verified only when each email you
   gave chezmoi is verified (or is the noreply address) on its account.
2. **Open the terminal.** Ghostty: its first window starts tmux
   (`tmux-pick`). Rex: install it from the tester `.dmg` (Rex Beta Discord),
   then import the Gruvbox Dark theme; cradle has already written its keys
   and other Settings (see [Terminal](#terminal-ghostty--tmux-or-rex)).
   New terminals use Homebrew's
   bash; Caps Lock is already Control.
3. **Sign in to Claude Code:** `claude auth login`, with the claude.ai account
   that has the connectors. The first time you start `claude` in a folder,
   trust it when asked; Claude Code runs no hooks (the journal's) until you do.
4. **Fetch the vaults:** `vault-sync`, once the keys are on their accounts. It
   clones each vault from its backup repo, or makes the first backup if the
   repo is empty, and clones private-cradle; then `chezmoi apply` links
   its Claude Code skills and agents.
5. **Open the vaults in Obsidian:** "Open folder as vault" for each vault
   folder. Then quit Obsidian, run `chezmoi apply` once, so the work vault
   gets its settings, templates and community plugins, and reopen it:
   Obsidian asks once whether to trust the vault's author; choose "Trust
   author and enable plugins" (Obsidian keeps that choice in its own app
   storage, not in the vault, so no script can make it). Optionally, give "Templates: Insert
   template" a hotkey (Settings → Hotkeys) to start meeting notes quickly.
6. **Let the evening jobs read `~/Documents`** (with a vault): macOS
   blocks LaunchAgents from `~/Documents` unless the program they run has
   Full Disk Access. The journal, backup and daily notes archive agents run
   Homebrew's bash, so give it that access:
   1. `realpath /opt/homebrew/bin/bash` prints the real program, e.g.
      `/opt/homebrew/Cellar/bash/5.3.20/bin/bash`. Add that path, not the
      `/opt/homebrew/bin/bash` link.
   2. System Settings → Privacy & Security → Full Disk Access → `+`, press
      ⌘⇧G, paste the path, Open, and make sure its switch is on.
   Every bash script a LaunchAgent starts with that bash gets the access.
   Homebrew's bash is signed per build, so after `brew upgrade` updates
   bash, add the new path and remove the old one. Without it the evening run
   writes nothing and backs nothing up; its log says so, and the next
   Claude Code session tells you. The morning archive run only logs it
   (`~/Library/Logs/daily-archive.log`); `/journal agenda` archives instead. To try it now:
   `launchctl kickstart gui/$(id -u)/local.obsidian-journal` (or
   `local.vault-sync` without a work vault) runs the evening job, then read
   its log.
7. **Sign in to the cloud CLIs you use:** `gh auth login` (choose SSH as
   the git protocol and skip uploading a key, so git keeps using cradle's
   keys; `gh auth login` again for a second account, `gh auth switch` to
   change), `gt auth --token <token>` (from Graphite's web app),
   `gcloud auth login` and `gcloud auth application-default login` (for
   Terraform and other tools using Google's libraries). Credentials stay on
   the machine. AWS, with private-cradle: run the `granted sso populate`
   command in private-cradle's README once (it signs you in to IAM Identity
   Center in the browser, answers Granted's first-run questions and writes
   a profile per account and role to `~/.aws/config`; again with `--prune`
   when your access changes). Then `assume <profile>` in a terminal, and
   Claude sessions use the read-only default (see "AWS for Claude").
8. **Linear's API key** (with private-cradle, for `linear-admin`): in
   Linear, Settings → Account → Security & access → API keys, create a
   key with **Read** and **Write** (which includes creating issues and
   comments), team access narrowed to the teams private-cradle's
   `claude/linear-guard` lists. Copy it, then in a terminal run
   `security add-generic-password -U -s linear-admin -a api-key -w` and
   paste it at the prompt, so it never lands in your shell history.
   Nothing else reads it: `linear-admin states list --team <KEY>` checks it.
   If a change says Linear refused it for lack of permission, Write isn't
   enough for that setting; Full Access is the only wider option.
9. **Phone notifications from Claude Code:** install the Claude app on your
   phone, sign in with the same claude.ai account and organization as
   Claude Code, and allow its notifications (on a Team or Enterprise plan
   an Owner must have Remote Control turned on). Every interactive session
   connects to Remote Control on its own (see "Remote Control" under
   Claude Code). On a Rex machine, allow Rex's notifications when macOS
   asks (System Settings → Notifications → Rex).
10. **Optional: Rex's community MCP server.** In Claude Code, `/mcp`, pick
   `superlogical` and sign in with Discord.
11. **Check it all:** `chezmoi status` should print nothing, `mise ls` should
   show every tool installed, and `scripts/check` in `~/Documents/cradle`
   should pass.

From then on, change anything by asking Claude Code in `~/Documents/cradle`
(see Managed with Claude Code).

## Folders

Everything lives under `~/Documents` (not synced to iCloud, which breaks git
repos), split into work and personal:

```
~/Documents/
├── cradle/                 this repo
├── work/                   the work folder for chezmoi's question
│   ├── code/<org>/<repo>   repos, by the org or owner in their remote
│   ├── Obsidian/           work vault
│   └── <topic>/            anything else: exports, prep, files to hand over
└── personal/
    ├── code/<owner>/<repo>
    ├── Obsidian/           personal vault
    └── <topic>/
```

Bootstrap creates `personal/code`, `work/code` (with a work identity) and the
vault folders (`vault-sync` clones those with a backup repo); `<org>` and
topic folders come as you clone and file things.
At `chezmoi init`, answer the work folders question with `~/Documents/work`
and the vault questions with the two `Obsidian/` folders. Everything under
`work/` is then work for Claude (memory, journal, vault), in git or not;
work repos cloned elsewhere still count by their remote. Start Claude
inside `work/` or `personal/` (a repo, a topic, or the folder itself),
never in `~/Documents`: a session's folder decides work or personal for the
whole session, and `~/Documents` holds both. A session started in `work/`
itself (or the work vault) rather than a repo or project is your admin
assistant: daily prep, the journal, vault upkeep, to-dos and coordination.
It hands specialized work, like a repo deep dive, to the matching agent or
skill, or gives you a ready prompt to start a session where the work lives.

## Managed with Claude Code

After the first setup, changes are made by asking Claude Code, from any
folder: "add jq", "update everything", "change the tmux status bar". A global
instruction (`dot_config/claude/CLAUDE.md.tmpl`) hands it to the
`cradle-maintainer` agent (see Claude Code), which works in this repo, and
[CLAUDE.md](CLAUDE.md) tells it how to work here: where each kind of change
goes, how to test without touching the machine, and the update routine;
[DECISIONS.md](DECISIONS.md) holds the decisions already made.

For each change, Claude edits this repo and runs `scripts/check`. It then
summarises `chezmoi diff` and runs `chezmoi apply` (only its own targets
while another session has uncommitted edits in the repo), which always asks
you first: that's your one checkpoint. After the apply it commits and pushes on
its own. Commits in every repo follow Conventional Commits, with a
50-character summary line in the imperative and the body wrapped at 72, your rule (checked here
by `.githooks/commit-msg`), and a structured body: why first, then labelled sections of
bullets (`Removed:`, `Changed:`, `Kept:`, `Not changed:`), one-line facts on their own line,
`Tests:` as bullets and footers last, in about 25 lines; the full inventory never goes in the commit, only in a large change's pull
request description, for reviewers, and are signed; releases are annotated, signed SemVer tags (`v1.2.3`), bumped
from the commit types. Starting Claude in this folder skips permission prompts for the
read-only commands, the check, commits and pushes
(`.claude/settings.json`); force-pushing, skipping the hook, turning off
signing and deleting tags are blocked.

## Working with Claude: one hub, specialist agents

Your Claude work runs from one session, with agents doing the specialized
parts. The global instructions, agents, skills and hooks here are built for
this, so it's the cheapest and most consistent way to work.

- **The hub:** one Claude session started in your work folder (for example
  `~/Documents/Work`). It does daily prep, the journal, to-dos, vault upkeep,
  quick lookups and coordination, and it hands everything specialized to an
  agent. Starting it in the work folder means its lessons, and those of the
  agents it calls, go to the work database.
- **Agents, in the background:** each repo has its own agent (in
  private-cradle) that works in that repo from any folder; machine setup goes
  to `cradle-maintainer`; Notion writes go to a Notion agent (content as
  suggested edits you accept or reject in one line in chat, or in Notion,
  text you already approved word for word in chat written directly,
  small fixes made and logged, new
  pages, moves and deletes after you've seen the exact change and said
  yes); other work areas
  have their own agents (private-cradle's README lists them). Several can run
  at once while you keep talking to the hub, and their results and permission
  prompts come back to it. For follow-ups, refer to the agent ("ask the repo
  agent to also…") so the hub continues it instead of starting over,
  except after you sign a connector in again: an agent keeps the tools it
  started with, so the hub starts a fresh one. When a connector shows only
  its sign-in tool, the hub asks you to reconnect it before handing work
  off. The
  hub passes your OK on in full, word for word, and gives the agent the
  task, not the method: the agent's own file says how. An agent reports
  once, at the end, so work due within a couple of hours (an interview's
  prep) gets its own agent run; an agent whose work can be urgent (the
  recruiting agent) also sends that part to the hub early, as a message,
  before its final report. Agents run in parallel, but the hub shows you
  one report at a time, the first to finish first: one that arrives while
  you're working through another is held, with only a line saying it's
  in, until that one's decisions and follow-ups are done. An agent that
  must review a page the hub published as an Artifact gets its local
  source file, since agents can't open the hub's private pages.
- **A second session only when it pays:** real code changes in a repo, in a
  session started inside that repo (its own CLAUDE.md, tools and hooks load),
  closed once the pull request is open. There the session keeps the git
  work (branches, restacks, commits, pull requests) and your OKs, and
  hands research and the code itself to the repo's agent, the expert,
  then checks its report before committing. Every coding agent reviews
  its own diff as the repo's reviewers would, fixes what it finds and
  says so in its report, and the session doesn't call a change ready to
  push or open as a pull request until that review shows nothing left
  open, so human review brings no surprises; your decisions for the repo
  go in its notes file in private-cradle, which the session and the agent
  both read. Also multi-step git work there (a series of restacks,
  several pull requests), whose agent reports would pile up in the hub's
  history; or a long setup project in this repo. Before starting
  a piece of work the hub tells you, unprompted, whether it fits the hub or
  should move to its own session, and why. Routine runs it hands off (a
  `sync`, a `refresh`, the LinkedIn queue) go to their agent on Sonnet. A one-line change can stay in the hub: the repo's agent edits, and the
  hub commits it with the `contribute` skill.
- **Not sure where a task belongs?** Type `/workflow` (or ask "should this
  be its own session?") in the hub. The `workflow` skill answers hub, hub →
  an agent, a pane beside the hub, or a new session in its own tab, with the
  next step ready: the
  brief for the agent, or the folder and a first prompt for the new session.
  It also points out signs the hub is drifting (reading code itself, long
  inline Notion work, a session running for days).
- **Keep the hub fresh:** start a new session each morning, not yesterday's
  with `--continue`, and `/clear` between unrelated work. The hub suggests
  `/clear` (or `/compact` while work is in flight) itself at natural
  boundaries: a block change, a finished workstream, a big agent report
  digested; the daily note already holds the state. Use `--continue`
  only when work was still in flight when the session ended: an agent that
  hadn't reported, an approval not yet given, a draft partway through.
  What lasts is already outside the conversation (rules in CLAUDE.md and
  private-cradle, to-dos and projects in the vault, Notion and Linear,
  lessons in agentdb), and the morning prep, the journal hook's agenda and
  the lesson hook rebuild the day. A session kept for days gets condensed
  into summaries that drop detail, the exact wording of an approval
  included, and every turn gets slower and costlier.
- **Ending the day:** type `/journal close` (or say "close out my day") in
  the hub. It waits for background agents to report, writes what's still
  open (pending approvals, Notion pages with suggested edits still
  waiting, waiting-on items, in-flight work) into today's daily note under
  `## Open items`, and the Notion changes agents made directly under
  `## Notion log`, backs up the vault and reminds you to
  start fresh. The next morning's agenda lists those items.
- **A day plan:** when you agree a plan of time blocks with the hub, it
  goes in the daily note (a bold "Plan for <day>" line and a table under
  Notes), not on your calendar unless you ask. The next morning's agenda
  shows it and copies it into the new note, and through the day the hub
  keeps you on task and on time: it says which block you're in and
  what's next, flags a block running over and what to drop or move into
  an "Open" block, steers new requests into the open blocks unless
  they're urgent, and sends one phone push at a block change when you're
  likely away.

**Terminal layout:** one tab for work, with the hub and a shell pane beside it
for commands you run yourself, plus a tab per repo only while you're changing
it. A **pane** is for something that supports the hub's current task and that
you watch alongside it, for minutes: a sign-in, a password prompt, CI or a log,
a file in Neovim; it's never a second Claude session. A **tab** is for a second
Claude session, or anything you'll focus on by itself; close it when that work
ends. `/workflow` applies this too. A tab or session per area, or per agent, was the earlier layout and isn't
needed anymore.

## Day to day

The commands behind what Claude does, for reference:

| Task | Command |
|---|---|
| Edit a dotfile | `chezmoi edit ~/.bashrc` (or edit the source and `chezmoi apply`) |
| Preview changes | `chezmoi diff` |
| Pull and apply updates | `chezmoi update` |
| Add a CLI tool | add it to `dot_config/mise/config.toml` (`mise registry <name>` to check it's there), then `chezmoi apply` |
| Add an app | add a `cask` to `Brewfile.tmpl`, then `chezmoi apply` |
| Remove a tool or app | delete its line, `chezmoi apply`, then uninstall it by hand (`mise uninstall <tool>`, `brew uninstall --cask <app>`): cradle doesn't uninstall anything yet |
| Update tools | `mise upgrade` (tools set to `latest`; releases under a week old are skipped, `MISE_MINIMUM_RELEASE_AGE=0 mise upgrade <tool>` takes one anyway), then regenerate completions: `chezmoi execute-template <"$(chezmoi source-path)/run_onchange_after_25-completions.sh.tmpl" \| bash`; `brew upgrade` for apps |
| Change a tool version | edit `dot_config/mise/config.toml`, then `chezmoi apply` |
| Pin a version for a project | `mise use kubectl@1.34` inside the project |
| Update Neovim plugins | `:Lazy update` in Neovim, then `chezmoi re-add ~/.config/nvim/lazy-lock.json` (the lock file pins every machine to the same versions) |
| Update a pinned skill | open the history link above its entry in `.chezmoiexternal.toml`, read what changed, put the new commit in its `url`, then `chezmoi apply` |
| Archive past daily notes now | `daily-archive` (the 04:00 run logs to `~/Library/Logs/daily-archive.log`) |
| See how Claude was used this week (agents, skills, agentdb) | `setup-usage` (or `setup-usage YYYY-MM-DD` for since a day); the Monday setup review reads it |
| Back up the Obsidian vaults now | `vault-sync` (`--help` says what it does), with no arguments; a vault's or private-cradle's path is accepted and changes nothing (it backs them all up), any other argument is refused. It names any step that failed, ends with `vault-sync: all backed up` or `vault-sync: FAILED for <folder>`, exits 0 only when everything went through, and logs every run, from wherever it was started, to `~/Library/Logs/vault-sync.log` (the evening run also to `obsidian-journal.log`) |
| Use AWS in a terminal | `assume` (pick a profile) or `assume <account>/<role>`; `assume -c <profile>` opens the console. When Granted's sign-in lapses (Claude's read-only profiles stop working; a notification on weekday mornings says so), `assume` any profile in a terminal to renew it |
| Refresh GitHub's SSH host keys | only if GitHub rotates them (ssh then refuses to connect): regenerate `private_dot_ssh/known_hosts.github` from the `ssh_keys` list at https://api.github.com/meta |

Docker runs in a [Colima](https://github.com/abiosoft/colima) VM that a
LaunchAgent starts at login (log: `~/Library/Logs/colima.log`), with
`--ssh-config=false` so it leaves `~/.ssh/config` alone (`colima ssh` still
works). `colima stop`
frees its memory until the next login or `colima start`.

Settings for a single machine go in `~/.bashrc.local` and
`~/.ssh/config.local`, which this repo doesn't manage.

## Keyboard

Set up for a standard Mac keyboard, where Control sits beside `fn` at the
bottom-left corner:

- Caps Lock is Control, on every keyboard, through a LaunchAgent that runs
  `hidutil` at login. tmux's prefix (`C-Space`), Neovim's split movement and
  completion, fzf and readline all use Control.
- macOS's own `⌃Space` shortcut (select the previous input source) is turned
  off so it can't take the prefix, tmux's or Rex's
  (`run_onchange_after_40-macos-shortcuts.sh`).
- `⌘⇧4` copies a selected area of the screen to the clipboard, and `⌃⌘⇧4`
  saves it as a file: macOS's two shortcuts swapped, in the same script.
- Bash history prefix search is on `C-p`/`C-n` as well as Up/Down.
- tmux splits side by side with `\` instead of `|`, which needs Shift.

Alternatives considered and not set up, in case they're wanted later:

- **Caps Lock as Esc when tapped, Control when held.** `hidutil` can only swap
  one key for another, so this needs
  [Karabiner-Elements](https://karabiner-elements.pqrs.org): add
  `cask "karabiner-elements"` to the Brewfile, approve its driver in System
  Settings, add its "Change caps_lock to control if pressed with other keys,
  to escape if pressed alone" rule (or commit
  `dot_config/karabiner/karabiner.json`), and delete
  `local.caps-lock-control.plist` from the repo and from
  `~/Library/LaunchAgents` after `launchctl bootout gui/$(id -u)/local.caps-lock-control`.
- **One set of keys for tmux panes and Neovim splits.** Today Neovim splits use
  `C-hjkl` and tmux panes use the prefix then `hjkl`.
  [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator)
  makes `C-hjkl` cross both. It needs the plugin in Neovim plus its bindings in
  `tmux.conf`, and in shell panes inside tmux `C-l` (clear screen) and `C-k`
  (delete to end of line) then need the prefix first.
- **Command keys for tmux.** Ghostty can turn Command shortcuts into tmux
  keys, e.g. `keybind = cmd+1=text:\x001` (`\x00` is `C-Space`) to jump to
  window 1, or `cmd+t=text:\x00c` for a new window. These replace Ghostty's own
  tab shortcuts.

## Terminal: Ghostty + tmux, or Rex

chezmoi asks each machine which terminal it uses (`terminal`), and installs
only that one's files:

- **`ghostty`** (the default): Ghostty draws the terminal and tmux keeps
  sessions alive. Ghostty's first window runs `tmux-pick`, which attaches to
  a session. Installs the Ghostty cask, tmux (`dot_config/mise/conf.d/tmux.toml`),
  `tmux.conf`, Ghostty's config and `tmux-pick`.
- **`rex`**: [Rex](https://superlogical.com), from Ghostty's author, does
  both jobs in one app. None of the above is installed. Rex itself isn't
  either: there's no cask yet, so download the tester `.dmg` from the Rex
  Beta Discord. Rex is set up to work like Ghostty + tmux:
  - **Keys:** `~/.config/rex/init.lua` gives Rex `tmux.conf`'s keys on the
    same `⌃Space` prefix (`c`, `n`/`p`, `1`-`9`, `Tab`, `\`, `-`, `hjkl`,
    `⌃hjkl` to resize until Esc, `z`, `;`, `x`, `s`, `(`/`)`, `L`, `S`,
    `X` to close the session (`⇧⌘T` undoes it), `$`, `d` to close the
    window with sessions left running, `[` copy mode with
    vi keys, `]`, `r` to reload). `Tab`, `;` and `L` all run Navigate Back,
    which goes to the previous pane, tab, session or host, not only the last
    window, pane or session as in tmux: Rex replaced its separate "recent"
    actions with it in `0.1.0-preview.34`. Keep it in step with `tmux.conf`.
    Private Rex servers (`rex.host{...}`) go in `~/.config/rex/local.lua`,
    which `init.lua` loads if it's there and cradle doesn't manage. After
    editing either: `rex config check`, then `rex config reload` (prefix
    `r`; Rex doesn't watch the file). Outside Rex's own terminals the CLI is
    at `~/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex`.
  - **Settings:** Rex keeps them in macOS defaults (`com.superlogical.rex`).
    `run_onchange_after_41-rex-settings.sh.tmpl` writes the ones that differ
    from Rex's defaults: dark appearance, padding Y 10, tabs along the bottom
    (where tmux's status bar was; Rex has no custom status line), cursor style forced,
    Developer Mode on, updates that only notify, and notifications while Rex
    is in the background: a macOS notification when a program such as Claude
    reports done or blocked (Program Activity → Show system notifications)
    and programs' own OSC 9/777 notifications (Terminal notifications);
    macOS asks once to allow Rex's notifications. Rex's defaults already
    match the rest of Ghostty's config (font size 12, padding X 10, block
    cursor without blinking, Option as Alt). Ghostty's 150×50 window size
    has no Rex setting.
  - **Theme, by hand once per machine:** Rex has no built-in Gruvbox, so
    cradle installs Ghostty's own theme file at
    `~/.config/rex/themes/Gruvbox Dark` (pinned in `.chezmoiexternal.toml`).
    In Settings → Themes → Import Theme, press ⌘⇧G, paste that path, and
    pick it as the Dark Mode theme.

To switch a machine, run `chezmoi init` and give the other answer (or edit
`terminal` in `~/.config/chezmoi/chezmoi.toml`), then `chezmoi apply`. The
old terminal's apps and tools stay installed until you remove them.

Rex is still a beta; the rest of this section is why Ghostty + tmux is the
default, and when Rex can take over. Checked 2026-11-03 against its
[docs](https://www.superlogical.com/rex/docs), changelog and beta feedback
(through the `superlogical` MCP server): still a beta for invited testers,
with new builds almost daily (Mac `0.1.0-preview.25`, Linux server
`preview.12`) and no cask or download script until a public release:

| | Ghostty + tmux (today) | Rex (beta, checked 2026-11-03) |
|---|---|---|
| Sessions outlive the app | Yes, through tmux | Yes: a server keeps sessions running whether or not a client is attached |
| Remote | SSH, with tmux on the far end if wanted | Its own client/server, not SSH: a Rex server on Linux or FreeBSD, reached over Tailscale (or Headscale) or a network listener. Callers are trusted by how they connect; sign-in with SSH keys is planned. No Windows server yet |
| Scrollback and selection | Ghostty's, plus tmux's keyboard copy mode | Native (about 64 MiB scrollback), by mouse or a vi-style keyboard copy mode (`v`, `⌃v`, `y`; added by 2026-11-20) |
| Splits, tabs | tmux panes and windows (prefix `C-Space`) | Panes, tabs and floating windows on Command keys (`⌘D`, `⇧⌘D`, `⌘T`); any key can be rebound, including tmux-style prefix sequences. "Last pane" and tmux-style popups are accepted, not built |
| Extras | Ghostty shell integration, themes | Per-pane activity in tabs (working, blocked, done), asks before closing busy panes, open a session on the web, an iPhone/iPad app paired by QR code, Ghostty/iTerm theme import |
| Config | `dot_config/ghostty/config`, `dot_config/tmux/tmux.conf` | Lua `~/.config/rex/init.lua` holds keys, actions and hosts (`rex config check` / `reload`). Appearance and most other settings are only in the app's Settings; keeping them in a file was deferred, so chezmoi could manage only part of it |
| Updates | mise and Homebrew, when asked | The Mac app updates itself by default (can be turned off in its Settings) |
| Platforms | macOS, Linux | Mac and iOS apps; Linux and FreeBSD server. Linux and Windows apps not in testing |
| License | Both open source | Closed source and unfree; free to use, with no telemetry, account or license checks |
| Install | Brewfile cask, mise | Testers only: a Mac `.dmg`, iOS through TestFlight, Linux packages behind a Discord sign-in. More install options promised for the public release |

A Rex machine has no tmux, `tmux-pick` or `tmux.conf`; `init.lua` keeps the
`C-Space` prefix and its keys.

### What Rex needs before it's the default

Make `rex` the default answer when every row is met. The list covers what this setup and the way
it's run need, not tmux or Ghostty habits: with Rex, its own keys and ways of
working get learned from scratch. ✅ met, ◐ partly or unconfirmed, ❌ not
yet. Status as of 2026-11-03.

| | Rex must | Because | Status |
|---|---|---|---|
| 1 | Have a stable public release, with no open crash or input bugs in daily use | Daily tools here aren't betas; mise even waits a week before taking a new release | ❌ Tester previews only; the stable channel has no releases yet |
| 2 | Install and update from this repo: a Homebrew cask, or a mise tool for the CLI | Every app is a Brewfile cask and every CLI tool is in mise | ❌ A `.dmg` for testers; "more installation options for public release" |
| 3 | Update only when asked | Updates are run on purpose (Updating everything); Claude Code's own updater is off | ◐ Self-installs by default; turning that off is a Settings switch behind Developer Mode, not a file |
| 4 | Keep every setting in files chezmoi can manage: look (theme, font, padding, cursor), Option as Alt, keys, hosts | Claude makes every change in this repo; nothing is set by hand | ◐ `init.lua` holds keys, actions and hosts; Settings are plain `defaults` keys, written by a `run_onchange_` script (2026-11-20). Only importing a theme is still by hand |
| 5 | Let Claude check a config change without touching live sessions | Changes are tested in a throwaway home and an isolated tmux server, never on the live one | ◐ `rex config check <file>` checks a draft; an isolated test server is unconfirmed |
| 6 | Run Neovim fully: true colour, focus events (reload changed files), Option as Alt, Ctrl keys | Neovim is the editor; Option is Alt for word movement in bash and Neovim | ◐ Option-as-Alt setting exists (broken in floating panes); an open bug shifts true-colour values |
| 7 | Copy text from output and scrollback without the mouse, in whatever way Rex chooses | Work is keyboard-driven (Neovim, arrow keys off) | ✅ A vi-style copy mode (2026-11-20) |
| 8 | Keep sessions running after the window or app closes, and get back to them at launch | Work is left running between days | ✅ The server keeps sessions; a session picker and "new session on launch" exist |
| 9 | Work over plain SSH to hosts without Rex | Work and personal hosts are reached with SSH keys, per identity | ✅ `rex terminfo setup` / `host install` handle `TERM` |
| 10 | Copy from a remote program to the Mac clipboard | Copying from remote shells (OSC 52) | ✅ OSC 52 works; remote-Mac clipboard bugs are open |
| 11 | If persistent remote sessions are wanted: sign in to a remote Rex server with SSH keys, on any host, and let programs there use the Mac's clipboard | Work can be any git host, reached with its own key; Tailscale can't be assumed there. Neovim keeps its own registers and reaches the Mac clipboard only through `"+` | ❌ Tailscale or no authentication; SSH-key sign-in planned. On a remote server `"+` (`pbcopy`) lands on that machine's clipboard, not this Mac's (open request); on Linux, Neovim would need its OSC 52 clipboard set up |
| 12 | Set up Claude Code's Rex skill and hook inside this repo's Claude config | Claude Code runs in the terminal all day, from `~/.config/claude` (`CLAUDE_CONFIG_DIR`), managed by chezmoi | ✅ Rex sets them up itself at first launch, in `~/.config/claude`; both are now in the repo for Rex machines (2026-11-20) |
| 13 | Need no account and send no telemetry | Nothing here phones home or needs a sign-in to run | ✅ No telemetry, account or licence checks |

To recheck, ask Claude: it reads Rex's docs, changelog and feedback through
the `superlogical` MCP server.


## Layout

| Path | What it configures |
|---|---|
| `Brewfile.tmpl` | Homebrew formulae and apps; a template, so Ghostty is left out on Rex machines |
| `CLAUDE.md`, `DECISIONS.md`, `.claude/settings.json` | How Claude Code maintains this repo, the user's decisions (kept out of `CLAUDE.md`, which every session here loads, so it stays under Claude Code's 40,000-character warning), and which commands it may run here without asking. Not copied to `~` |
| `obsidian/` | Obsidian's Daily notes, Templates and core plugin settings, its app settings (`app.json`: readable line length off, so notes use the full pane width), the vault's templates (daily note, meeting, repo review, project, research, 1-1) and its community plugins (`plugins.json`: pinned releases with checksums), applied to the work vault by `run_onchange_after_35-obsidian.sh.tmpl`. Not copied to `~` |
| `dot_config/claude/skills/journal/`, `dot_local/bin/executable_journal-data`, `dot_local/bin/executable_template-drift.tmpl`, `dot_local/bin/executable_setup-usage`, `dot_local/bin/executable_quote-spaces`, `dot_local/bin/executable_obsidian-journal.tmpl`, `dot_local/bin/executable_journal-check.tmpl`, `private_Library/LaunchAgents/local.obsidian-journal.plist.tmpl`, `private_Library/LaunchAgents/local.obsidian-journal-retry.plist.tmpl`, `private_Library/LaunchAgents/local.obsidian-morning.plist.tmpl` | The work vault's journal (18:00, retried at 20:00 if it failed), `/journal close` to end the hub's day, and the weekday morning run (see Obsidian); `~/.local/bin/template-drift` lists the vault templates that differ from private-cradle's master copies, for the journal's setup friction; `~/.local/bin/setup-usage [YYYY-MM-DD]` counts the agents, skills, agentdb calls and main-session writes since a day (7 days ago by default), for the weekly setup review; `~/.local/bin/quote-spaces` quotes backslash-escaped spaces in the headless runs' commands; installed only when a work vault is set |
| `dot_local/bin/executable_mirror-edits` | Shows your edits to the work vault's mirror notes (notes copied in from elsewhere, such as Notion, with a `synced` property) since each was last synced, each with its last sync and the commits since, ignoring escape-only changes (`\$` against `$`); `--stat` lists the edited notes with counts instead of diffs, and naming notes shows only them, so a headless run never needs `git log` or a search of saved output (`--list`: every mirror note's path, `synced` and `source`, which the headless sync matches Notion's changed pages against), from the vault's git history (a note moved unchanged, in a commit of its own, keeps its last sync; the `vault-notes` skill says to move mirror notes that way; for an older date-only `synced`, a second sync pass that day isn't counted), so a sync doesn't overwrite them; installed only when a work vault is set |
| `dot_local/bin/executable_net-wait` | Waits up to 5 minutes for the network (Claude's API, and github.com over HTTPS and SSH for the backups) before the evening journal and the morning archive's backup, since launchd starts a run the Mac slept through as it wakes, often before Wi-Fi is back; installed only when a work vault is set |
| `dot_local/bin/executable_mcp-auth-check`, `private_Library/LaunchAgents/local.mcp-auth-check.plist.tmpl` | At login and every two hours, posts a macOS notification when an MCP server that signs in (Superlogical's) needs `/mcp` again; once a day while it stays signed out, never just for being offline. Log: `~/Library/Logs/mcp-auth-check.log` |
| `dot_local/bin/executable_aws-sign-in-check`, `private_Library/LaunchAgents/local.aws-sign-in-check.plist.tmpl` | Weekdays at 09:00 (or when the Mac wakes, if it slept through that), posts a macOS notification when your AWS sign-in has expired, so you `assume` before the day's work needs AWS (see "AWS for Claude"); never just for being offline. Log: `~/Library/Logs/aws-sign-in-check.log`, each failure's first line of text. Installed only when private-cradle is set |
| `dot_local/bin/executable_daily-archive.tmpl`, `private_Library/LaunchAgents/local.daily-archive.plist.tmpl` | Moves the work vault's past daily notes into month and week folders every morning (see Obsidian); installed only when a work vault is set |
| `.githooks/commit-msg` | Rejects commit messages that aren't Conventional Commits with a 50-character summary line and the body wrapped at 72: a wrong type or scope, a summary line over 50 characters or starting with a common verb not in the imperative ("added", "fixes", "updating"), no blank line after it, a body or footer line over 72 (a line with no spaces, such as a URL, may run over), a body section label (`Removed:`, `Changed:`, `Kept:`, `Not changed:`, `Tests:`) with text after it or no `- ` bullet under it, or a bullet's wrapped line not indented two spaces. `bootstrap.sh` turns it on with `git config core.hooksPath .githooks` |
| `scripts/check` | Renders every file into a throwaway home folder and checks it with the program that reads it (shellcheck, tmux, git, ssh, plutil, jq, Neovim, Ghostty, Homebrew), and warns about untracked files under `dot_local/bin/` (a script not added yet, or another session's work in progress). Run before every apply |
| `.chezmoi.toml.tmpl` | The questions chezmoi asks once per machine (name, email, signing key) and where the repo was cloned |
| `dot_config/mise/config.toml` | Every command-line tool and language server, installed by mise |
| `dot_bashrc`, `dot_bash_profile` | Shell entry points; they load `~/.config/bash/rc.d/*.bash` in order |
| `dot_config/bash/rc.d/` | Homebrew (`brew shellenv`'s output written out, so new shells don't run brew), environment, mise, completions, aliases, prompt |
| `dot_config/readline/inputrc` | Tab completion and prefix history search on Up/Down and `C-p`/`C-n` (bash's line editor) |
| `dot_config/git/` | Git config (SSH commit signing), global ignore, allowed signers. Commits are personal by default; repos on the work host (or its work orgs) switch to the work email and key (`work`) |
| `private_dot_ssh/` | SSH config (keys unlocked through the macOS keychain; a `git-work` host that points at the work git host and offers only the work key, so the host sees the work account) and GitHub's published host keys, so the first connection to GitHub is checked instead of trusted |
| `private_dot_docker/`, `.chezmoitemplates/docker-config.json` | Docker CLI: compose and buildx plugins from mise, logins in the macOS keychain. Merged into the live file like Claude Code's settings |
| `dot_config/nvim/` | Neovim: lazy.nvim, built-in LSP and completion (servers installed by mise), conform for formatting |
| `dot_config/tmux/tmux.conf`, `dot_config/mise/conf.d/tmux.toml` | tmux (prefix `C-Space`; the built-in keys it relies on are listed at the top) and its install. Ghostty + tmux machines only |
| `dot_config/ghostty/config` | Ghostty (Gruvbox dark). Its first window at launch runs `tmux-pick`. Ghostty + tmux machines only |
| `dot_config/rex/init.lua` | Rex's keys (`tmux.conf`'s, on the same `C-Space` prefix), actions and hosts; loads the unmanaged `local.lua` beside it. Rex machines only, with the Gruvbox Dark theme file from `.chezmoiexternal.toml` |
| `dot_local/bin/executable_vault-sync.tmpl`, `private_Library/LaunchAgents/local.vault-sync.plist.tmpl` | Backs up each Obsidian vault to its private git repo (see Obsidian), and private-cradle to theirs; installed only when one of those repos is set. The LaunchAgent only without a work vault; with one, the journal's evening run starts the backup |
| `dot_local/bin/executable_agentdb-mcp`, `dot_local/bin/executable_agentdb-native`, `dot_local/bin/executable_agentdb-recall.tmpl`, `dot_local/bin/executable_agentdb-skill-match`, `dot_local/bin/executable_agentdb-lesson`, `dot_local/bin/executable_is-work.tmpl` | `~/.local/bin/agentdb-mcp`: starts agentdb's MCP server on the work or personal database (see Claude Code). `~/.local/bin/agentdb-native`: builds agentdb's native SQLite engine when it doesn't load; `agentdb-mcp` runs it first. `~/.local/bin/agentdb-skill-match <db> <query>`: scores agentdb's saved procedures against a query (the similarity agentdb's own search doesn't print). `~/.local/bin/agentdb-recall`: Claude Code hook that brings up past lessons and saved procedures matching your prompts, logs the lessons read in full (`--log-read`), never shows a lesson a later critique supersedes (`Supersedes #N`) and offers the lesson review every 60 days (`--reviewed` records one). `~/.local/bin/agentdb-lesson edit|merge <work|personal> <id> <critique file> [fold ids]`: rewrites a lesson's critique and re-embeds it, keeping its id, or merges near-copies into it, after backing the database up to `~/.local/share/agentdb/backups` (the last 5 kept); for the lesson review. `~/.local/bin/is-work [folder]`: exits 0 when a folder is work (git's identity there, or inside a work folder); agentdb, the journal and Claude's choice of vault all use it; `is-work --folders` lists the work folders |
| `dot_local/bin/executable_claude-agents` | `~/.local/bin/claude-agents`: Claude Code's SessionStart hook that shows you the custom agents a session can use (see Claude Code) |
| `dot_local/bin/executable_gh-read-only` | `~/.local/bin/gh-read-only`: Claude Code's hook that keeps agents' gh from writing to read-only owners' repos (see Claude Code); installed only when private-cradle is set |
| `dot_local/bin/executable_aws-read-only`, `dot_local/bin/executable_tf-test-mocked` | `~/.local/bin/aws-read-only`: Claude Code's hook that keeps every Claude session on read-only AWS profiles (see "AWS for Claude"). `~/.local/bin/tf-test-mocked <folder>...`: `terraform test` in each folder whose tests mock every provider (the hook's own check), for testing many modules at once, each with the terraform mise pins in its folder; both installed only when private-cradle is set |
| `dot_local/bin/executable_linear-guard`, `dot_local/bin/executable_linear-admin` | `~/.local/bin/linear-guard`: Claude Code's hook that keeps every Linear write inside the teams private-cradle lists, and keeps Linear's API key to `linear-admin`. `~/.local/bin/linear-admin`: what the connector can't do (workflow states, templates, team labels, triage and cycles, issue links, edits to existing milestones and their order, moving an issue into or out of a milestone, an issue's place in its project's manual or priority order, a project's place in the projects' manual order, retitling or removing an issue's link attachments) for those teams, and the read-only `resolve` the guard asks to place an issue, project or milestone UUID, with the key from the keychain (see "Linear" under Claude Code); both installed only when private-cradle is set |
| `dot_local/bin/executable_notion-guard.tmpl` | `~/.local/bin/notion-guard`: Claude Code's hook that lets an agent's Notion writes through without a second prompt on pages under your root (shown by the agent's own fetches), sends a page edit or suggested edit to your prompt when the page isn't known to be yours or the edit is risky, and lets Claude resolve only suggested edits its own agents made (see Claude Code); installed only when private-cradle is set |
| `dot_local/bin/executable_tmux-pick` | Ghostty + tmux machines only. `~/.local/bin/tmux-pick`: lists tmux sessions, most recent first, to attach to or start a new one; starts one straight away if there are none. Esc or leaving tmux drops to a plain shell |
| `dot_config/claude/`, `.chezmoitemplates/claude-settings.json` | Claude Code (see below) |
| `.chezmoiexternal.toml` | Files downloaded from other repos, pinned to a commit (Claude Code skills, Rex's Gruvbox Dark theme) |
| `private_Library/LaunchAgents/` | The Obsidian ones run their script with Homebrew's bash, which needs Full Disk Access to read `~/Documents` (see After bootstrap). At login: starts Colima (Docker), loads SSH keys from the keychain into ssh-agent (git signs commits through it) and makes Caps Lock a Control key. Every morning at 04:00: archives the work vault's past daily notes. Weekdays at 09:30: private-cradle's morning steps, then the vault backups. Every evening at 18:00: the Obsidian journal, then the vault backups |
| `run_onchange_*` | Re-run `brew bundle`, `mise install` and completion generation when their inputs change, reload the LaunchAgents, register Claude Code's MCP servers, turn off macOS's `⌃Space` shortcut and make `⌘⇧4` copy to the clipboard, and write Rex's Settings (Rex machines) |

## Claude Code

Installed by mise and updated with `mise upgrade`; its own auto-updater is
turned off (`DISABLE_AUTOUPDATER`) so it doesn't install a second copy outside
mise. `CLAUDE_CONFIG_DIR`, set in mise's config, moves its config from
`~/.claude` and `~/.claude.json` to `~/.config/claude`. mise applies it however
it runs `claude`: in a shell, through its shims (the evening journal) or with
`mise exec`. Sign in once per machine with `claude auth login`.

| Kind of file | Where it lives |
|---|---|
| Settings (theme, env, plugins, marketplaces, permissions, hooks) | Add keys to `.chezmoitemplates/claude-settings.json` (it already makes `chezmoi apply` and `update` always ask first). `modify_settings.json` merges them into the live file, so these values win, and anything Claude Code writes itself (`/model`, `/config`) is kept. Deleting a key here doesn't remove it from the live file; remove it there too. `false`, empty and `0` values can't override a live value either. |
| Plugins | Add `"name@marketplace": true` under `enabledPlugins`. Claude Code installs them at the next session start. |
| Global instructions, rules, agents, commands | Plain files under `dot_config/claude/`. `CLAUDE.md` there says this Mac is managed from this repo (one change per area at a time: a setup change waits, or goes to the run already on it, while another run's uncommitted work in cradle touches the same area, checked again before each batch of edits, `scripts/check` and the commit, since another session can start later), that with private-cradle every Notion call passes the workspace ID kept in its `claude/notion.md` (the tools refuse the name), and that Claude edits only what you own, with your approval (never a colleague's document, a shared wiki or another team's system, and no to-dos for other people unless you ask; work someone else filed in a space you own, such as issues in your own tracker teams, it may triage, move or reorganize there when you ask, never rewrite or delete), that what Claude finds in a note or to-do is checked against the live source before it asks you to act on it (a Notion fetch can be stale, so a data source query or the page's edit time; if it can't check, it says so), that research and reports take each fact from its system of record, read live, with vault notes, mirrors and notes files only pointers and anything only they give labeled with its date, that with private-cradle Claude keeps learning your vernacular (shorthand, habitual typos, how you answer numbered lists, names), reading it from private-cradle's `claude/vernacular.md`, which it imports and adds to as terms are confirmed, that dates and times are written the international way (`YYYY-MM-DD` and the 24-hour clock, `HH:MM`, in replies, notes, to-dos, Notion and Linear text and agent reports; a weekday or a time zone label beside them is fine), that it spells the American way ("organization", not "organisation") in everything it writes for you, quotes and names aside, that a Slack link is the permalink Slack gives ("Slack": search with the `detailed` format or read the thread, since `concise` results have no permalink, and never build one from a timestamp), that Claude manages your Google Calendar when you ask ("Calendar", a pointer to the `calendar` skill below), that Claude only drafts for social media ("Social media": comments, posts and repost captions for you to paste; it never posts, comments, likes or reposts on your accounts, and never opens LinkedIn in a browser, since LinkedIn's terms forbid automated activity; `linkedin-guard`, below, backs it up), how every repo's git changes are made ("Git changes": Conventional Commits with a structured body in every repo, a pointer to the `contribute` skill, below, and gh's output read from stdout alone, never with `2>&1`, since gh prints agent hints on stderr), and that tests are part of every code change ("Tests": run and update the repo's tests, add tests for new or changed code in the same commit, nothing is done or committed until they pass, and say why when one can't be written; the code agents carry it too); add rules as `dot_config/claude/rules/*.md` and agents as `dot_config/claude/agents/<name>.md`. Every session loads this file and every agent's and skill's description, so they stay lean (2026-12-15): a rule only some tasks need lives in a skill with a one-line pointer here, and each description says when to use it and its key limits in at most 700 bytes (`scripts/check` checks it, private-cradle's too) |
| Skill: calendar | `dot_config/claude/skills/calendar/`: your rules for changing your Google Calendar (a request naming the change is the OK, an open one gets the exact changes shown first, your OK naming who's notified before anything that emails other attendees, events others organised only get your reply, a day plan goes on the calendar only when you ask, 30-minute default, rooms by their resource address). The global instructions' "Calendar" points to it, so it loads only for calendar work |
| Skill: vault-notes (work vault) | `dot_config/claude/skills/vault-notes/`: where repo deep dives, project notes and initiative research live in the work vault, their properties, and how they mirror Notion one way. The global instructions point to it, so it loads only when Claude writes one of those notes |
| Skill: notion-editing | `dot_config/claude/skills/notion-editing/`: the rules for every Notion write (ownership by ancestry; which changes go in as suggested edits, which are made directly and logged, and which need your OK; what counts as your OK, exact scope, checks before and after, logging, full-width pages, and a link, confirmed first, for every mention of another system such as a Linear issue, a repo or a Slack channel). The agents that write to Notion load it; the global instructions keep only a short "Notion" section |
| Skill: workflow | `dot_config/claude/skills/workflow/`: `/workflow` checks where a task should run under the one-hub workflow ("Working with Claude"): in the hub, handed to an agent, or in a separate session in its own tab, with the next step ready and any signs the hub is drifting |
| Skill: contribute | `dot_config/claude/skills/contribute/`: your rules for contributing to a repo other than cradle: the repo's contributing guide or Conventional Commits with a 50-character summary line in the imperative and the body wrapped at 72 (`build` and `ci` as distinct types), branches `<type>/<short-kebab-description>` with no issue ID, a Linear issue as a `Refs: <ISSUE-ID>` footer (its ID after triage), footers in any order as long as the `Refs:` ID, a sign-off matching the author (`git commit -s` or by hand) and the attribution lines are there and the body gives the why, a structured body in plain-text-friendly markdown (why in 2–3 lines, labelled sections of `- ` bullets, backticks for code, one-line facts such as `Plan:` on their own line, `Tests:` as bullets, footers last, no headings or bold, about 25 lines, with an example), one preview (first the repo's contributing guide and commit-lint config, read every time, with the file named and each rule that overrides the skill listed, or that there's none; the branch, diff led by every file it adds with strays flagged, the tests added or changed and their result, the review of the whole diff as its reviewers would read it, with what it found and fixed (the repo agent's when one made the change), so nothing surprises human review, the commit message, whose summary is the PR title, and the PR description: the commit body word for word, every footer included and nothing added (so a squash merge lands the approved message), updated after an amend, plus, only on a large change, the full inventory of files and edge cases for reviewers after it, never in the commit; no commit without passing tests) with one answer on how far to go (commit, push or open the PR), no review announcement (a Slack post some repos' notes ask for) for a pull request already approved, separate pull requests on the default branch for independent work, each merging on its own approval in any order, and a stack only when the order is required (merged from the bottom up, since a stacked pull request merged first lands in the branch below), each branch pushed as one squashed commit (tree checked unchanged, a backup kept as a lightweight, unpushed `backup/<branch>-<date>` tag, since git's `rebase.updateRefs` would drag a backup branch along in a restack), only the reviewers you name (GitHub's automatic code owner requests removed right after opening; with none named, the code owners are fine), and no comment or review on a pull request (an approval's text, inline comments and replies included, from any session, agent or skill such as `/code-review --comment`) until you've seen its exact text and said OK, a rule the global instructions' "Git changes" also carry. The global instructions point to it, so it loads only when Claude branches or commits |
| Rex (Rex machines) | Rex's `rex` skill (`dot_config/claude/skills/rex/`, the stub `rex skill setup` writes; it reads its guide from the installed `rex`) and its SessionStart hook (`modify_settings.json`), which tells Rex which session Claude runs in. Rex adds both itself at first launch; they're in the repo so applying doesn't remove them. |
| LinkedIn guard | `~/.local/bin/linkedin-guard`, a `PreToolUse` hook on every machine (`modify_settings.json`) on Claude in Chrome, the built-in browser and computer use: a call whose input names `linkedin.com` or `lnkd.in` is refused, in your sessions and agents alike, a backstop for the global instructions' "Social media" (Claude drafts; you open the link, paste, like and repost). If the script is missing or fails, calls naming LinkedIn are still refused and the rest pass. It can't see a click in a LinkedIn tab that's already open, so the written rule stays the guard. |
| Agent list at session start | `~/.local/bin/claude-agents`, a SessionStart hook (`modify_settings.json`, every machine) on startup, `/resume` and `/clear`. It shows you, not Claude, the custom agents the session can use, as `SessionStart:startup says: User agents: ...`: user agents from `~/.config/claude/agents/` and project agents from every `.claude/agents/` between the session's folder and its repo root, each with its name and the first sentence of its description. It follows symlinks, skips broken links and files without a name and description, and lists an agent once where Claude Code would use only one (the closest project agent; a project agent over a user one of the same name). It reads the files at each start, so it lists agents this repo doesn't manage too, and prints nothing when there are none. Built-in agents aren't listed. |
| Agent: cradle-maintainer | `dot_config/claude/agents/cradle-maintainer.md.tmpl`, the expert on this repo. Every session hands it setup changes and questions, from any folder. It reads this README, CLAUDE.md and DECISIONS.md before each task rather than repeating them, so it can't drift from them. It has both agentdb databases as its own servers (`agentdb-personal`, `agentdb-work`), so it learns from work and personal lessons wherever it's started. It edits, updates the docs and runs `scripts/check`, commits only the paths its change touched (stopping when it finds changes it didn't make), then stops and returns a summary of `chezmoi diff`, listing each file changed outside the repo and whether overwriting it is safe; the session runs `chezmoi apply` (your OK; `chezmoi apply --force` when every such file is safe, since a plain apply stops at a prompt Claude can't answer) and messages it back to check the result, commit and push. Skill deletes and updates in agentdb need your OK naming the skills, quoted by the session. Opus. |
| private-cradle | Anything about this setup that can't be public lives in `~/.config/private-cradle`, a private repo under your work account (chezmoi's `privateCradleRepo` question), never in this repo. Its `claude/` holds work skills, agents and settings. `run_after_46-private-cradle.sh.tmpl` links each `skills/<name>/` and `agents/<name>.md` there into Claude's config on every apply and removes links whose target is gone; it never replaces a real file. It also gives sessions started in a repo their repo agent's shared rules: for each checkout its `claude/repos/checkouts` lists, every worktree gets a git-excluded `CLAUDE.local.md` whose first line imports that repo's `claude/repos/<name>.md` and whose second imports its `claude/repos/<name>-notes.md`, your decisions for the repo and the work in flight, which sessions write there and the repo's agent reads (lines already in the file are kept below; a tracked one is left alone). Claude Code asks once per project to allow that import from outside the repo. `modify_settings.json` adds the `permissions.deny` and `allow` from its `settings.json`. The journal follows its `journal.md`, the weekday 09:30 run its `morning.md` and `/journal agenda` its `agenda.md`; both runs may read anything in it (read only) and also allows the tools listed in its `journal-tools`, where `<vault>` stands for the work vault's path (a rule names it exactly; a `*` there would also allow inserted git options). `vault-sync` clones it on a new machine and backs it up every evening. Claude's changes to its rules (skills, agents, steps, its README) wait on a branch in a worktree under `~/.config/private-cradle-changes/` until you approve them, then go into the live checkout and are pushed; nothing staged is live or pushed before that. Its own README says what's in it. |
| gh read-only owners | On machines with private-cradle, every Claude agent can read any repo with `gh` but can't write to repos of the owners listed in private-cradle's `claude/gh-read-only` (your work org); your own sessions (the main thread, not an agent) use gh read/write everywhere; the only thing checked there is printing gh's token (`gh auth token`, `--show-token`, `gh auth status -t`), blocked in every session. Your own repos stay read/write for agents too. `~/.local/bin/gh-read-only` is a `PreToolUse` hook on Bash in `modify_settings.json`; it tells an agent by the `agent_id` (a subagent) or `agent_type` (a session started with `claude --agent`) in its hook input (`--agent` forces the check). In an agent, a gh command is a read when it's on its list (view, list, diff, checks, status, logs, search, clone, `gh api` GET or a GraphQL query) or touches only gh's own config and account (alias, config, extension, keys, gists, login); everything else is a write. A write is checked against the repo it targets: `-R`/`--repo`, `GH_REPO`, a github.com URL, `gh repo` arguments, `--org`/`--owner`, `gh api` paths (`repos/<owner>/...`, `orgs/<org>/...`), else the git remotes of the folder it runs in, following a `cd` earlier in the command. It's blocked when that owner is listed, when the repo can't be told (add `-R owner/repo`), or when the list is missing; Claude sees why. Also blocked: `gh auth token` and `--show-token`, gh run through another program (`bash -c`, `xargs`, `env`, a variable; `uv`, `op` and `direnv` only through `run`/`exec`; `mise exec` or `mise x` with `--` is followed instead, the command after `--` checked as if run directly in the folder `-C`/`--cd` names, so `mise x -- gh pr view 1` passes and `mise x -- gh pr merge 1` on a listed owner's repo is still refused; `mise upgrade gh` runs nothing), and a command that doesn't parse (a `$(…)` inside double quotes is checked as a command of its own, so quotes inside it don't count as unbalanced). Inside single quotes, where the shell never runs it, a `$(…)` or backticks is text, so a grep pattern or an `echo` may quote a gh write (`bash -c '…'` still has its string checked, and a line with a here-document keeps every one checked). A here-document written to a file with `cat` or `tee` (`cat > f <<'EOF'`), or read as a commit or tag message (`git commit -F - <<'EOF'`), is data, so a README or workflow it writes may quote `gh api` (a quoted string with a space in it on its first line, such as `s='run bash later'`, doesn't count as a program that runs it); with an unquoted delimiter its `$(…)` and backticks are still checked, since the shell runs them. Fed to a shell, gh or an interpreter it's checked, except a Python body (`python3 - <<'EOF'`) that parses, names gh only inside strings or comments and names nothing that starts a program (`subprocess`, `os.system`, `exec`…). A body that's checked is read as shell commands, so gh started from inside Python or node isn't seen. Redirections such as `2>&1` aren't read as arguments. If the script is missing or fails, only commands that name gh are blocked, so Bash keeps working to repair it. It stops writes made by mistake or habit, not deliberately hidden ones (a name built from pieces, a script file run later), and doesn't see other ways to the API (`curl` with a token). |
| AWS for Claude | You sign in to AWS with [Granted](https://granted.dev) and IAM Identity Center: `granted sso populate` writes one profile per account and role to `~/.aws/config` (not managed here), each getting its keys through `granted credential-process` from Granted's keychain store; no keys in plain text, ever. `assume` (sourced by an alias in `30-aliases.bash`) gives a terminal any of your roles. The generated profiles have no region, so mise's `[env]` sets `AWS_DEFAULT_REGION=us-east-1` for terminals and Claude sessions alike; `--region` (or `AWS_REGION`) overrides it for one command. Claude sessions, the main thread and agents alike, use read-only roles only, prd included: on machines with private-cradle, `modify_settings.json` sets Claude's `AWS_PROFILE` to the default profile in private-cradle's `claude/aws-read-only`, which also lists the read-only roles (`role`) and roles that can also write but that Claude may use only for commands that read (`reads-only`: get-, list-, describe-… operations and `s3 ls`), such as a billing role, blanks `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` and `AWS_SESSION_TOKEN` (a session started from a shell after `assume` would otherwise inherit your write role), denies the file tools `~/.aws`, and runs `~/.local/bin/aws-read-only`, a `PreToolUse` hook on Bash. It checks the profile every `aws`, `terraform`, `tofu` and `terragrunt` command would use (`--profile`, `AWS_PROFILE` on the line, the session's; `$NAME` set earlier on the same line, as in `P=<profile>; aws --profile "$P" ...`, is expanded, while one it can't follow, such as a loop variable, is refused as the profile or the operation with a reason that says to write `--profile` out literally): its role in `~/.aws/config` must be listed (a `reads-only` one only for a reading operation), with no keys, `role_arn`, `source_profile` or other credential process beside it. It also blocks Terraform's writes (apply, destroy, import, state and workspace changes, and `terraform test` unless every test file mocks every provider the module uses with `mock_provider`, local-only ones such as random and null aside, no `.tf` file has a provisioner and a run block's `module` is a local folder, checked the same way; the module folder may come from `cd` or `-chdir` with a `$NAME` set earlier on the line), `assume`, Granted's commands other than `sso login` and `doctor`, `aws configure` other than list and get, setting AWS key or config-file variables, `~/.aws/credentials`, writing `~/.aws/config`, and those tools run through another program (`find` only through `-exec`, so a path or pattern naming terraform is fine; a static IaC scanner or linter, `checkov`, `trivy`, `tfsec`, `tflint` or `conftest`, started through `uvx`, `pipx run`, `npx`, `mise exec`, `timeout` and the like takes `terraform` as an argument, as in `uvx checkov --framework terraform -d terraform/`, when only options and their values come before it; run directly they pass anyway, and every other command on the line is checked as usual). `mise exec` or `mise x` with `--` is followed: `mise x -- terraform plan` (tool versions, `-C`/`--cd` and other options before `--`) is checked as if the command after `--` ran directly, in the folder `-C` names, so the repo's pinned terraform can be used for reads and `mise x -- terraform apply` is still refused. `timeout`, `nohup` and `nice` are followed the same way (`timeout 600 aws s3 ls ... --recursive` is checked as the `aws` command after the duration), so a long read can run with a limit or in the background; several profiles are several literal `aws` commands on one line, not a loop. A tool held in a variable set earlier on the line (`TF=~/.local/share/mise/installs/terraform/1.15.8/terraform; $TF validate`) is checked as that tool; one set from a `$(…)` or a loop that names an AWS tool (`TF=$(mise which terraform); $TF plan`, `for t in terraform tofu; do $t plan; done`) is refused. A profile set in a mise config's `[env]` is out of its reach, as it is for a tool run directly through mise's shims. To test many modules at once (a loop, every module of a worktree, the same module across several worktrees), Claude runs `tf-test-mocked <folder>...` instead of a loop the hook can't follow: the shell expands the globs and variables, and it runs the hook's check on each folder, tests only those that pass with the terraform mise pins in that folder (a worktree's repo pin; only the binary's path, never mise's `[env]`; PATH's when there's none), runs `init -backend=false` first in a folder never initialised and checks it again after, with AWS credentials and `TF_CLI_ARGS*` cleared, takes no terraform options and ends with a summary of what passed, failed or wasn't run. A here-document fed to a program that doesn't run it (`python3 -`, `cat > file`) is data, so text it writes may mention AWS commands; fed to a shell it's checked (a quoted string with a space in it on its first line, such as `s='mise x'`, doesn't count as naming one), and under an unquoted delimiter (`<<EOF`, not `<<'EOF'`) its `$(…)` and backticks, which the shell runs, are checked too. A `$(…)` inside double quotes is checked as a command of its own, so quotes inside it don't break the line; inside single quotes, where the shell never runs it, a `$(…)` or backticks is text, so a grep pattern or an `echo` may quote a refused command (`bash -c '…'` still has its string checked, and a line with a here-document keeps every one checked). If the script or the list is missing, only AWS commands are blocked. It stops mistakes and habits, not deliberately hidden calls (a profile named in a script, an SDK or a kubeconfig); the role's own permissions are the real limit. An AWS MCP server, if one is ever added, must run with the read-only profile in its env. When Granted's sign-in lapses, Claude asks you to `assume` any profile in a terminal, which renews it; Claude never signs in itself. So you hear of it before the workday, `aws-sign-in-check` (a LaunchAgent, weekdays at 09:00 or on waking) runs `aws sts get-caller-identity` on that default profile and posts a macOS notification when Granted reports the sign-in expired or missing (its credential process only reports it; it doesn't open a browser); any other failure, such as being offline, is only logged. It can't warn of a sign-in about to expire: that would mean reading Granted's token store, which `aws-read-only` keeps from Claude. `/journal agenda` still checks the same way at the first prompt of the day |
| Claude in Chrome | `claude-settings.json` sets `CLAUDE_CODE_ENABLE_CFC=1`, so every interactive session starts with the Chrome extension's browser tools (`mcp__claude-in-chrome__*`), without `/chrome` first. `/chrome`'s own "Enabled by default" lives in Claude Code's unmanaged state file (`.claude.json`), so a new machine wouldn't have it; the variable comes with every apply. Needs Chrome and the Claude extension signed in on the machine (not managed here); headless `claude -p` runs don't connect. `--no-chrome` turns it off for one session |
| Remote Control and phone pushes | `claude-settings.json` turns on `remoteControlAtStartup` (every interactive session connects to Remote Control, so you can follow and answer it from the Claude app or claude.ai/code), `inputNeededNotifEnabled` (a phone push when a permission prompt or a question waits for you, while Remote Control is connected) and `agentPushNotifEnabled` (a push when Claude decides one is worth sending, with its `PushNotification` tool). A turn that simply ends sends nothing on its own, so the global instructions ("When the user is away") tell Claude to send one after a task of more than a few minutes, or before stopping to wait for you after long work. Needs a claude.ai sign-in on a Pro, Max, Team or Enterprise plan (not API keys or Bedrock); headless `claude -p` runs don't connect. Every push goes through Remote Control: in a session where it's off or disconnected (turned off for that session, or it failed to connect), nothing reaches the phone, and Claude Code has no other channel for it; on a Rex machine, Rex's macOS notifications still fire. Turning one off in `/config` lasts only until the next `chezmoi apply` |
| Linear | On machines with private-cradle, Claude writes to Linear only in the teams private-cradle's `claude/linear-guard` lists (the user's own; a team they take over is added there), and never to one it marks `blocked`; nothing outside the user's teams is ever closed. `linear-guard`, a `PreToolUse` hook on Linear's MCP tools (plugin and connector names) in every session, lets reads through (`SearchEntities`, `RetrieveEntities`, `DescribeEntityTypes`, `List…`, `Get…`, `Query…` and the like) and allows a write (`CreateIssue`, `UpdateIssue`, `PostComment`, `CreateProject`, `UpdateProject`, `CreateIssueLabel`, `CreateProjectMilestone`, `CreateProjectUpdate`, `CreateDocument`, file attachments) only when each team (key or ID; names aren't unique), issue (`KEY-123`) and project (`P-KEY-123`, named for its lead team) it names is listed; an issue or project UUID, which most of the connector's fields take, is placed by asking Linear with `linear-admin resolve` (read-only): an issue by its team, a project by every team it's in, all of which must be listed, and a lookup that fails refuses. A project dependency (`CreateProject`'s or `UpdateProject`'s `projectRelations`: blocks, blocked by, starts or ends with, or `unrelatedTo` to remove one) passes only when the project and every related one are UUIDs Linear places wholly in listed teams. `CreateIssue`'s milestone (`{"id": <uuid>}`) passes when the issue's project is given by UUID and Linear (`resolve --milestone`) places the milestone in that project, all of whose teams are listed, the issue's team among them. It refuses what it can't place (a project name, an update by a comment's, milestone's or document's own id, a cycle, any other milestone, release, share, delegate, initiative, customer or Slack sync field), and every delete, archive, bulk update, initiative, workspace label or other write tool. Broken, it blocks Linear writes and lets reads through. `linear-admin` does what the connector can't, and `resolve --issue|--project|--milestone <uuid>` (read-only, one JSON line each with the item's team keys; a milestone's are its project's, with that project's id) is what the guard asks: `relations` (`list`, `add`, `remove` issue links: blocks, blocked by, related, duplicate of, between issues of listed teams, since the connector's relation reads (`get_issue` when found) are stale or incomplete, so links are checked with `relations list`, which gives each link's creation time (Linear adds a related link for every issue named in a description or comment, so the agent lists before writing and tells new links from old after), and set or removed through it to verify the result; `remove` deletes only the link, one per run, an existing link isn't added twice, and one `add` takes several link types, each repeatable and comma-separated: `--blocked-by A-1,A-2 --related A-3`; every issue it names is checked before any link is made; Linear can drop an issue's other links as a side effect, such as its related links when it's marked a duplicate, so `add` reads the links again and warns about any that went, and a `--duplicate-of` dry run lists the links that may go; Linear's API leaves out links to issues in teams outside the key's, or gives them as `outside key`, and the list's `note` says to read those with the connector), `states`, `templates` and `labels` (`list`, `create`, `update`) (`templates list` gives what the connector's `list_templates` does: the team's own and the workspace's, each with its scope and, for a sub-team's inherited copy, its source; `templates show --id` prints one template's raw stored `templateData`, read-only, for a listed team's or a workspace template) and `team` (`show`, `update` for triage and cycles) and `milestones` (`list`, in the project's order, and `update` of an existing milestone's name, description or target date, or its place in that order with `--before`/`--after <milestone>` of the same project, read back after: `--project P-KEY-n --id <milestone>`; it asks Linear for the milestone's project and refuses unless it's that project, led by a listed team with none of its teams blocked, since the connector's `UpdateProjectMilestone`, by a milestone's id, is refused by the guard, which can't tell its project without asking Linear) and `issues milestone --issue KEY-n (--set <milestone> | --clear)` (moves a listed team's issue into a milestone of its own project, or out of its milestone while it stays in the project, then reads the issue back; the connector can't clear one: `null` is refused and `""` changes nothing) and `issues order --issue KEY-n (--before|--after) KEY-n [--priority]` (moves a listed team's issue right before or after another of the same project, or of the same team when neither is in a project, by setting its `sortOrder` halfway to the neighbor, which is the Manual order; `--priority` sets `prioritySortOrder` instead, the order within one priority that a view ordered by Priority shows, both issues having the same priority; the order is read back, and the connector can set neither) and `projects list (--team KEY | --view <uuid>)` (read-only: projects by status column, then the manual order, `sortOrder`, as a board grouped by status shows them, with a view's stored ordering and grouping read through the API's schema; Linear keeps one manual order for projects) and `projects order --project P-KEY-n (--before|--after) P-KEY-n` (moves a project led by a listed team, with none of its teams blocked, though a `lookup-only` team may share it, right before or after another in that order, reads it back, and notes when the two sit in different status columns) and `attachments` (`list --issue KEY-n`; `update --issue KEY-n --id <attachment> --title/--subtitle` and `remove`, for an issue's plain link attachments, such as a branch or commit link whose title went stale after a restack, since the connector can only add one: it asks Linear first that the attachment is on that issue, refuses an integration's own, such as a GitHub pull request's, and `remove` deletes the attachment alone, never the issue; `find --url <branch or PR URL, or a branch name>`, read-only, lists every issue the key can read with an attachment whose URL or title contains it, since a branch is often attached to issues its name doesn't mention), for listed teams only (a team the list marks `lookup-only` is refused by everything but `resolve`, so the guard can place its issues while `linear-admin` stays out of it), with no other deletes; it checks an item belongs to the team before changing it, prints each change, and `--dry-run` stops there. It reads the API key from the keychain at run time (service `linear-admin`, account `api-key`) and reports a permission error as one, without retrying; the guard refuses any other `security` keychain command (`find-…`, `export`…) on a line naming that item, any keychain dump, and any command naming Linear's API host. Those words in prose don't count, and a here-document written to a file (`cat > draft.md <<'EOF'`, a commit message) is data; one fed to a shell or an interpreter is checked. Setting up the key: see "Linear's API key" in After bootstrap |
| Notion edit guard | On machines with private-cradle, your own sessions only read Notion: every write goes to an agent (the one for its area, or the generic `notion` agent). On your own pages (a trial since 2026-12-09) content changes arrive as Notion suggested edits, which the hub lists numbered with their diffs for you to accept or reject in one line ("accept 1, 3", "reject 2"; an agent carries it out) or in Notion, content whose exact text you approved word for word in chat is written directly and logged as approved in chat (since 2026-12-11, so you don't accept it twice), mechanical ones (properties for a decision you stated, IDs and links, verified fixes, typos and formatting) are made and logged, a big rewrite is one diff and one "publish", and new pages, deletes, moves, sharing, schema and views still need your approval quoted for the exact change. `~/.local/bin/notion-guard`, a `PreToolUse` hook on every Notion tool under both names (`modify_settings.json`), lets reads through, refuses any other Notion tool in a session that isn't an agent, and refuses resolving a suggested edit unless an agent's own transcript shows an agent made it (never someone else's or yours), asking when its page isn't known to be yours; there's no allow rule for resolving, so Claude Code's permission check still weighs your quoted decision. In an agent, editing a page (`notion-update-page`) and suggesting an edit (`notion-create-suggested-edit`) run without a prompt, so the `notion-editing` skill's rules are what guard them; the hook brings your prompt back for a suggestion on a page it can't place, and for a page edit when the page isn't a root listed in private-cradle's `claude/notion-guard` or the `source` of a note in the vault folders listed there (minus its `skip` folders; private folders are never read), or the edit uses `replace_content` or `allow_deleting_content`, changes the title or icon, or isn't an ordinary edit. In auto mode that prompt reaches you, not the classifier. A missing list or script, or input it can't read, also prompts. Under your root (since 2026-12-10) your OK in chat is the one approval: a page also counts as yours when the agent's own fetches walked to it from the root, and there an agent may also create pages and databases, comment, duplicate, change views and schema (not trash it or drop a column) and resolve its own suggestions without a prompt; moves, deletes, rewrites, title and icon changes still prompt. A mirrored page moved out of your tree still passes until its note changes; the written rules cover that. |
| Skills from GitHub | Add an entry to `.chezmoiexternal.toml`, pinned to a commit, with a link to the skill's history so updates can be checked by hand. Your own skills go in `dot_config/claude/skills/<name>/SKILL.md`. |
| MCP servers (user scope) | Claude Code stores these in its own state file, so they're registered by `run_onchange_after_45-claude-mcp.sh.tmpl`: add an `add <name> '<json>'` line there and the server's tool to mise. It replaces a server of the same name; removing a line doesn't unregister it (`claude mcp remove --scope user <name>`). |
| MCP server: agentdb | [AgentDB](https://github.com/ruvnet/agentdb) (`npm:agentdb` in mise), vector memory with reflexion, skills and a causal graph as MCP tools. Work and personal memories are separate databases in `~/.local/share/agentdb/`: `~/.local/bin/agentdb-mcp` starts the server in the session's folder and uses `work.db` when `is-work` says it's work: git's identity there is the work one (the same remote rules as commits) or the folder is inside one of the work folders chezmoi asked for (in git or not), otherwise `personal.db`. Without a work identity everything is personal. To change the work folders, edit `workFolders` (full paths, `;` between them) in `~/.config/chezmoi/chezmoi.toml` and `chezmoi apply`. The global instructions tell Claude to search it before real tasks and store what it learned after (`reflexion_retrieve`, `reflexion_store`); nothing is stored automatically. `agentdb-recall` (a `UserPromptSubmit` hook) searches with your prompts and hands Claude the closest lessons in full, each once per session: up to 3 on the first real prompt (score 0.45 or more), then up to 2 on later prompts of 6+ words (0.5 or more), so a long session gets lessons for each new topic. The score is the similarity, raised or lowered 0.05 each time a later lesson's critique said it helped or wasn't relevant: every critique ends with a `Lessons used: helped #12; not relevant #95.` line, and a run that taught nothing new stores just `Nothing new.` and that line, which the hook never shows. Each lesson read in full is logged too, by sessions and their agents alike (`agentdb-recall --log-read`, a `PostToolUse` hook on `agentdb_get`), and `agentdb-recall --stats` lists each lesson's counts for the review: times the hook showed it, sessions and agents that read it (each subagent on its own), helped and not relevant; it ends with the lessons that name a procedure no longer in agentdb, for the review to rewrite, then the superseded lessons, for the review to delete. A lesson found wrong is replaced, not edited: the corrected one's critique starts `Supersedes #N`, and the hook never shows #N again. Slash commands, short replies and other sessions' messages are skipped. It also brings up the closest procedure an agent saved as an agentdb skill (similarity 0.55 or more, one per prompt), marked as not yet reviewed. A run that followed a procedure ends its `Lessons used:` line with `procedures used: #31`, and `--stats` lists each procedure's counts too: times the hook brought it up and times a critique named it used (agentdb's own `uses` counter stays 0: nothing calls `skill_feedback`); `setup-usage` counts `skill_get` reads and runs that named one. Agents update a procedure rather than add a near-copy and never save one that restates a written rule; `cradle-maintainer` fixes procedures a rule change contradicts, and the 60-day review folds stable ones into skills and deletes the rest. Every 60 days it reminds you, once a day until done, to review the lessons: Claude offers to run `cradle-maintainer`'s lesson review, which suggests lessons to turn into rules and ones to remove, and you decide. A session keeps the database it started with, so start Claude in the repo, not in a parent folder of work and personal repos. `agentdb-mcp work` or `agentdb-mcp personal` picks one outright. cradle is the one exception to the split: sessions started in it also get `agentdb-work` (registered at local scope for this folder, on machines with a work identity), and `cradle-maintainer` has both, so setup work learns from every lesson. agentdb needs its native SQLite engine (better-sqlite3), which mise's npm backend never builds: `agentdb-mcp` runs `agentdb-native` before each start, which builds it from source when it doesn't load (the first start after installing agentdb or upgrading node takes about 15 seconds), and refuses to start without it. `/mcp` in Claude Code shows whether it's connected. Saving a lesson (`reflexion_store`) is allowed in `modify_settings.json`, so auto mode doesn't refuse it; deletes and procedure updates still ask. |
| MCP server: superlogical | [Superlogical's Rex community server](https://www.superlogical.com/rex/docs/beta/community-mcp), hosted over HTTP, so nothing is installed: Rex's docs, every release's changelog, and past and current Rex Beta Discord threads, for reading up on Rex (see Terminal). It signs in with Discord OAuth and needs membership of the Rex Beta Discord: run `/mcp` in Claude Code, pick `superlogical` and sign in. Named `superlogical`, not `rex`, as Superlogical recommends, so it doesn't clash with Rex's CLI and skills. Its sign-in lapses after about a day (Superlogical's refresh tokens expire; reported in the Rex Beta Discord and deferred), so `mcp-auth-check` notifies you when to sign in again. |
| Not managed | `.claude.json` (sign-in, per-project state), history, sessions, the plugin cache, and anything synced from your claude.ai account (connectors, synced skills; see [claude.ai connectors](#claudeai-connectors)). |

## claude.ai connectors

Some of this setup only works through connectors in your claude.ai account.
They're connected there (claude.ai → Settings → Connectors), not by this repo,
so a new machine gets them as soon as you sign in to Claude Code with that
account; a missing connector only turns its feature off. Three things to
know:

- Headless runs (`claude -p`, like the evening journal) load them too
  (2.1.314 didn't; 2.1.323 does, checked 2026-11-23 from a terminal), but
  can only use the tools they're allowed. The evening journal is allowed
  read tools only: Slack's, Google Calendar's (list, get and search
  events), Drive's and Docs' for attached meeting notes, and whatever the
  `journal-tools` in private-cradle lists (checked headless 2026-11-23),
  and `notion-update-page` and `notion-create-suggested-edit` are denied
  there, though the settings allow them. A
  call that times out or drops its connection is tried twice more; the
  next session you open still fills in whatever it couldn't reach.
- Some arrive under another name: Slack can come as the Slack plugin
  (`mcp__plugin_slack_slack__*`) instead of the connector
  (`mcp__claude_ai_Slack__*`), so what uses Slack accepts both.
- They belong to the claude.ai account, not to a folder, so they don't follow
  the work/personal split: every session, in any repo, sees the same Google
  and Slack accounts.
- A connector's sign-in can lapse: Claude then sees only its
  `authenticate` tool. Reconnect it (claude.ai → Settings → Connectors, or
  `/mcp`); an agent started before that keeps the tools it had, so the
  hub starts a fresh one for that work.
- What a connector may do (read only, or also write) is set when you connect
  it, and may be limited by a claude.ai organisation admin or by the service's
  own admin.

| Connector | Access needed | What in cradle depends on it |
|---|---|---|
| Slack | read, and send for one typed command | The journal's `## Slack` section (conversations you were in, mentions, DMs). With private-cradle, a work skill you start by typing its command sends one fixed DM with an ad hoc Google Meet link; the send is in that skill's `allowed-tools`, never a settings allow rule, so no other session, agent or headless run can send (test `meet_skill`). |
| Google Calendar | read and write | The journal's `## Meetings` section (the evening run and the start-of-session catch-up) and `/journal agenda` (today's meetings as headings to take notes under), which only read it. Every session also reads it before giving anything a date or time (a to-do's start or due date, a deferral, a day-plan block, a suggested slot), since it's the source of truth for your availability: out of office, PTO and events (the global instructions' "Calendar"). Write access lets Claude manage your calendar when you ask (the `calendar` skill, which the global instructions' "Calendar" points to): create, update, move and delete events and reply to invites. A request naming the change is your OK for it; an open one ("clear my afternoon") gets the exact changes shown first; a change that would email other attendees needs your OK for it, saying who's notified; events others organised only get your reply. New events, and slot searches for them, are 30 minutes unless you give another length; when no 30-minute slot fits, Claude says so and offers the options. Rooms are checked and booked by their `@resource.calendar.google.com` address: the connector has no room directory, and Notion Calendar's room search needs Workspace admin access. No allow rule (your call, 2026-12-09): each write goes through Claude Code's permission check, and the headless journal runs aren't allowed any. |
| Google Drive | read and write | Searching Drive from Claude, and meeting notes docs attached to calendar events, which the journal reads. Write access lets Claude create files. |
| Google Docs | read and write | Creating and editing Docs from Claude, and reading meeting notes for the journal. |
| Google Sheets | read and write | Creating and editing Sheets from Claude. |
| Notion | read, and write with your OK | The work vault's `Projects/` notes and repo deep dives, mirrored from Notion (the source of truth): the team's projects, initiative research docs, and deep dives as child pages of the project or research doc they inform. Reading mirrors them; creating or changing them in Notion first needs write. The evening journal may only read it (search, fetch and data-source queries, under the plugin's name or the connector's), to bring the mirrors up to date; its runs aren't offered Notion's `notion-get-context`, which Notion's server tells every session to call first and a run couldn't approve. Every page Claude creates there is full width (`full_width: true`), as the `notion-editing` skill says. With private-cradle, only agents write to Notion (`notion-guard` refuses writes in your own sessions), and in them editing a page (`notion-update-page`) and suggesting an edit (`notion-create-suggested-edit`, which needs a Business or Enterprise plan) are allowed without a prompt; creating, moving or deleting pages still prompts. That makes the `notion-editing` skill's rules the only guard on them: only pages under a root you declared in private-cradle (checked by page ID before every write), content as suggestions you accept or reject in chat or in Notion, mechanical changes made and logged with their basis, the rest only with your OK for the exact change; `notion-guard` (see Claude Code) brings the prompt back for pages it can't place and risky edits, and lets agents resolve only suggestions agents made, on your word. The evening journal denies both outright, and lists the day's Notion write calls. It may arrive as the Notion plugin (`mcp__plugin_Notion_notion__*`). |
| Claude Docs | read and write | Working docs (claude.ai artifact links) the hub writes and hands to agents; private-cradle's agents that take such tasks read them with the guide and read tools only, no write tools. |

## Obsidian

Work and personal notes are separate vaults. chezmoi asks each machine for
a work vault (only with a work identity) and a personal vault; leave either
blank for none. Claude Code works with them directly as files, with no plugin
or MCP server:

- Both vaults are extra working folders in every session. Claude's
  instructions say to use the one matching the session (work when `is-work`
  says the session's folder is work, otherwise personal) and to reach into
  the other only when asked. Folders you name as private, per vault, are
  blocked for Claude's file tools, and the global instructions forbid reading
  them any other way. Neither the vault paths nor the folder names are in
  this repo.
- **The personal vault** is unstructured and ad hoc: cradle writes nothing
  to it, with no daily notes, templates or journal. Private notes about
  this setup go in private-cradle instead (see Claude Code).
- **Backups:** Obsidian doesn't sync between machines here; each vault is
  its own private git repo instead (chezmoi asks for the SSH URLs). Create
  them empty first: the personal one on your GitHub account, the work one on
  the work host, in a work org or under your work account listed among the
  work orgs, so git commits and pushes with the work identity. `vault-sync` runs every evening at 18:00, started by the
  journal's run once today's note is written (on a machine without a work
  vault, by its own LaunchAgent); again after the journal skill fills in the
  Slack and Meetings summaries in your next session (Claude may run it
  without asking); and on demand. It commits what changed, rebases onto anything another machine
  pushed and pushes. Obsidian's window layout (`workspace.json`) and trash
  stay out. On a new machine it clones each vault into its folder. If two
  machines changed the same lines, it leaves the vault as it was and shows a
  notification; resolve it with git in the vault. The journal leaves the
  vaults' backup commits out.
- **The work vault** is structured and automated, as below.
- **Note types:** every note has a `type` property (`daily`, `hub`,
  `repo-review`, `reference`, `plan`, `project`, `research`, or one a skill sets), and Bases filter
  on it; tags are only for topics like `aws` or `terraform` (plus
  `#waiting` on a to-do that's someone else's move). A to-do is a quick
  item that doesn't take long but mustn't be forgotten; bigger work is a
  project or an action item in its owning note. When Claude can't tell,
  it asks, and the answer joins a short list of examples in private-cradle
  (`claude/todo-examples.md`), so the definition adapts. Each to-do lives in
  one place: an area's where its skill says (such as a hub note's Action
  items), a project's next steps in its project note, anything else in a
  daily note; a deferred one carries a Tasks start date (`🛫`), and
  `Home.md` lists them in two Tasks queries, "Now" and "Waiting on
  others". Hub notes tie
  areas together: `Home.md` at the root, `Engineering/Engineering.md` (with
  a Repos base) and `<Area>/<Area>.md` for other areas. Claude's global
  instructions say all of this, so notes it writes follow it.
- **Repo deep dives** (a review of a code repo, from any project or a repo
  agent) go in `Engineering/Repos/<repo>/`, one folder per repo, as
  `<repo> Review.md` from `Templates/Repo Review.md` (properties `repo` as
  `org/name`, `commit`, `reviewed`, `local_path`, and `project`, `source`,
  `synced` for the Notion mirror; a callout at the top; sections Start here,
  Architecture, How it's deployed, Risks and gaps, Improvement roadmap,
  Open questions), with that repo's follow-up notes such as migration
  plans beside them (`type: plan`, same `repo`). A large review splits its
  topics into notes beside it, `<repo> <Topic>.md` (`type: reference`,
  `repo`, `commit`, `reviewed`, `part_of: "[[<repo> Review]]"`), and keeps
  Start here, the key decisions, the roadmap and a `## Topics` list linking
  them. A deep dive belongs to the project it informs: it lives in Notion,
  the source of truth, as a child page of that project's page (topics
  under it), and the vault copy is a one-way mirror with `source`,
  `synced`, `project: "[[<Project>]]"` and the top callout; changes go to
  Notion first. One whose scope spawns several initiatives is initiative
  research (below) and lives under its research doc (its notes get
  `research: "[[<Doc>]]"` instead of `project`); one with no project yet
  stays vault-only until there is one.
- **Projects and initiatives** live in Notion, the source of truth (the
  team's Projects page and its initiatives database); the vault's notes
  are one-way mirrors, like the hiring pages. A new project is created in
  Notion first, then mirrored, and changes go to Notion first. Each is one
  note in `Projects/`, from `Templates/Project.md` (`status` idea, active,
  paused or done, `owner`, `priority` high, medium or low, `target` date,
  `related` links, `source` its Notion page, `synced` when last mirrored;
  a callout at the top saying it mirrors Notion; sections Goal, Why,
  Scope, Plan, Open questions, Log), listed by `Projects/Projects.base`,
  which lives in the vault. In Notion, links to pages that exist there are
  mentions and links to vault-only notes are plain text; the vault keeps
  its wikilinks. A project with
  supporting notes gets its own folder, `Projects/<Project>/`, with
  `<Project>.md` as the main note and its plans and references beside it
  (their own `type`, plus `project: "[[<Project>]]"`). Plans and findings
  that started in a repo deep dive move there once they become project
  work, and the repo review links to them.
- **Initiative research** is the intake for larger ideas: a research
  database beside the initiatives database, one doc per research
  write-up, proposal or deep dive whose scope spawns several initiatives
  (scope for a single project stays under that project). A doc goes
  Draft → In review (reviewers, a review-by date) → Accepted → Broken out,
  or Parked or Declined with the reason; its sections are Context,
  Findings, Options, Recommendation, Proposed initiatives (one line and a
  one-sentence scope each), Open questions and Decision log. Breaking out
  an accepted doc makes each proposed initiative a row (status Idea)
  related back to the doc, once you OK the exact list of rows. The vault
  mirrors each doc one way in `Projects/Initiative Research/`, from
  `Templates/Research.md` (`type: research`, `status`, `kind`, `owner`,
  `reviewers`, `review_by`, `initiatives`, `source`, `synced`); a project
  note broken out of one gets `spawned_from: "[[<Doc>]]"`.
- **Mirrors catch up every evening:** the evening journal's work steps
  (private-cradle) bring the vault's Notion mirrors up to date, reading
  Notion only, and list what changed in the daily note. A mirror note you
  edited in the vault is never overwritten: `mirror-edits <vault>` shows
  each mirror note (a note with a `synced` date) whose text changed since
  the commit that last changed its `synced` line, with the diff, and the
  sync lists such a note as a conflict for you to settle instead. Since
  `vault-sync` commits the vault many times a day, "changed since the last
  commit" would miss most edits. A note whose `synced` changed since the
  last commit, or that isn't committed yet, counts as just synced. Each
  sync writes the time in `synced` (`YYYY-MM-DDTHH:MM`, the `vault-notes`
  skill), so a second sync on the same day starts a new base instead of
  looking like your edit; escape-only changes (`\$`) don't count either.
- Daily notes are configured from `obsidian/` in this repo: today's is
  `Daily/YYYY-MM-DD.md` and starts from `Templates/Daily.md` (`type` and
  `date` properties and `## Notes`, `## Meetings`, `## Terminal`, `## Slack`).
- **The daily notes archive:** only today's note stays at the top of
  `Daily/`. `daily-archive` moves each earlier one into a folder per month
  and week, `Daily/YYYY-MM MMMM/Week N/` (e.g.
  `Daily/2026-11 November/Week 4/2026-11-24.md`): Week 1 is days 1–7,
  Week 2 days 8–14, Week 3 days 15–21 and Week 4 the 22nd to the month's
  end, so every month has four week folders. It runs every morning at
  04:00 (on waking, if the Mac was asleep) from a LaunchAgent, and again at
  the start of `/journal agenda` (allowed without asking), so a morning the Mac was off is still
  covered; never in the evening run, when the note is still today's. It
  moves only files named like a date, never overwrites or deletes: if the
  archive already has a note for that day (say Obsidian made a new empty
  one when you opened a past day from its top-level name), it leaves both
  and says so, for you to merge. Then it backs up the vaults with
  `vault-sync`, from the LaunchAgent once the network is up (`net-wait`,
  up to 5 minutes). With nothing to move, its log says "Nothing to
  archive." Links like `[[2026-11-23]]` still work, since Obsidian
  finds notes by name. The journal looks for a past day's note in the
  archive first, and creates a missing past day's note straight in its
  archive folder.
  `Templates/Meeting.md` starts a meeting's notes: `### HH:MM` with the
  current time. Give "Templates: Insert template" a hotkey in Obsidian
  (Settings → Hotkeys), then it's the hotkey, "Mee", Enter. A
  `run_onchange` script merges the settings into the work vault's `.obsidian/` files, keeping anything else set in
  Obsidian, and writes the templates; edit them here, not in Obsidian, since
  the next apply overwrites them. If the vault hasn't been opened in
  Obsidian yet, it waits, and the first apply after opening it writes them.
  Obsidian picks up the settings when it next opens the vault.
- **Team notes:** once hires land, `Team/` (not a private folder) holds a
  hub, `Team/Team.md`, and per direct report a running 1:1 note from
  `Templates/1-1.md` (`type: one-on-one`: working agreements and goals at
  the top, then one dated heading per meeting with their topics, yours,
  your Notes, follow-ups and growth) and a performance baseline compiled
  from the hiring loop, plus `Team/Team Composition.md`, the team as
  hired against the roles. A private agent (`team`) keeps them from the
  first hire; nothing is created before. They stay in the vault and its
  git backup: no contact details, nothing in Notion or elsewhere.
- **Plugins** (the work vault's set is managed here): the core Slash
  commands plugin (type `/` in a note for any command), and three community
  plugins: Tasks (`obsidian-tasks-plugin`, task queries with due dates),
  Homepage (`homepage`, opens `Home.md` on startup, which is its default, so
  it has no settings here) and Advanced Tables (`table-editor-obsidian`,
  Tab and Enter edit Markdown tables). `obsidian/plugins.json` pins each to
  a GitHub release with the SHA-256 of every file; the apply downloads only
  what the vault doesn't already have, installs a plugin only if all its
  files match, then turns them on, keeping any other plugins and each
  plugin's own settings (`data.json`). Quit Obsidian before the apply (or
  reload it right after, without touching settings), since a running
  Obsidian can write its old plugin list back. To update one: read its
  release notes at `https://github.com/<repo>/releases`, take a release at
  least a week old, put its version and checksums (`shasum -a 256`, or
  each asset's `digest` from GitHub's API) in `plugins.json`, and apply.
  Updating in Obsidian works until the next change here puts the pinned
  version back. Not chosen: Dataview (Bases covers queries), Templater
  (the core templates are enough), Obsidian Git (`vault-sync` backs up)
  and Linter (it would rewrite frontmatter Claude manages).
- **Meeting notes during the day:** `/journal agenda` (or "add today's
  meetings") first archives the past daily notes (above), then puts today's
  Google Calendar events into `## Meetings` as
  `### 10:00 Title (with who)` headings; type your notes under them, or start
  one with the Meeting template for a meeting that isn't there. Running it
  again adds only new events. It also lists the last weekday's unchecked
  `## Open items` (from `/journal close`), and, where Claude has AWS access,
  says in one line whether your AWS sign-in is still valid
  (`aws sts get-caller-identity` on Claude's default profile), so you can
  `assume` before a deep dive that needs live AWS. With private-cradle it
  then follows its `agenda.md` (such as the day's LinkedIn queue of
  drafted comments, ready to paste). On weekdays, Claude does it once a day without
  asking, saying so in one line: when you start it, or at your first message
  of the day in a session left open overnight.
- `/journal [YYYY-MM-DD]` writes that day's daily note sections:
  `## Meetings` (that day's Google Calendar events matched to your notes by
  time, your notes kept as written, plus a short summary under each and your
  action items at the top; attached notes docs are read too),
  `## Terminal` (what you did in each work Claude Code session, grouped by
  project, and your work commits; personal ones are left out) and `## Slack` (conversations you took part in, were
  mentioned in or were sent as DMs, leading with what's waiting on you). It
  creates the note from the template if needed and replaces only its own
  sections, except Meetings, where it merges and keeps your notes. Meetings
  and Slack come from [claude.ai connectors](#claudeai-connectors); a source
  with nothing that day gets `- Nothing.`
- `/journal close` (or "close out my day") ends the hub's day: it lists
  background agents that haven't reported and waits for them, then writes
  pending approvals, Notion pages with suggested edits still waiting,
  waiting-on items and in-flight work into today's note under
  `## Open items` as Tasks items (`#waiting` for someone else's move;
  a link where the item already lives elsewhere), the Notion changes agents
  made directly under `## Notion log`, backs up and reminds you
  to start a fresh session tomorrow. Only when you ask; never in the
  evening run.
- A LaunchAgent runs it every evening at 18:00 (on waking, if the Mac was
  asleep), only if there were work sessions or commits that day, then runs
  `vault-sync` either way. Log:
  `~/Library/Logs/obsidian-journal.log`. That run is headless and is
  allowed only read tools (Slack under either name, Google Calendar,
  Drive and Docs for attached notes, private-cradle's tools, and reading
  the skills' own files, such as a skill's mode files; see
  [claude.ai connectors](#claudeai-connectors)), so it writes every
  section. It can't answer a permission prompt, so its prompt tells it
  (and any agent it starts) to run one read-only command at a time, each
  program by its name (`ls`, `grep`, `mirror-edits`; a full path such as
  `/bin/ls` is refused), and to write files with the Write tool. A path
  written with backslash-escaped spaces (`2026-12\ December`) would need
  an approval, so `quote-spaces`, a hook these runs alone get (through
  `--settings`), rewrites it in single quotes before the permission check,
  which then judges the rewritten command as usual. It needs Full Disk Access for Homebrew's bash (Getting started,
  After bootstrap); without it, the log says so instead of "Nothing
  happened today", and the next session tells you and writes that day's
  summary. It keeps the Mac awake while it runs (`caffeinate`; closing
  the lid on battery still sleeps it) and waits up to 5 minutes for the
  network (`net-wait`: Claude's API and github.com). A run that fails the
  network's way (no network, a timeout, a name that doesn't resolve, the
  Mac asleep mid-run) is tried again, 3 attempts 3 minutes apart; before
  each retry `vault-sync` commits what the cut-off attempt wrote, and the
  retry is told to refresh it in place, so nothing is written twice. A
  second LaunchAgent, `local.obsidian-journal-retry`, runs
  `obsidian-journal retry` at 20:00: if the 18:00 run failed or never
  finished, it runs it again, taking the day back so a session doesn't
  write it too; otherwise it does nothing. Only one evening run goes at a
  time. When the 18:00 run stops on the usage limit, the log says so with
  the reset time Claude gave, and the retry waits until just after that
  reset before running (if it's after 23:29, the next session writes the
  day instead). If it still fails (or the Claude run fails some other
  way), the
  log says so and the next session writes that day's whole summary
  without asking. The same happens when the lid is closed on battery past
  midnight (the run only crawls through the Mac's brief dark wakes, and
  an attempt that would start the next day isn't started, so it never
  writes the wrong day), when Claude ends without writing the day's
  Terminal section, and when an earlier day's run never finished and
  nothing is still running it. The prompt names the day it's for. A connector that times out partway (Ashby, Slack) gets
  two more tries inside the run; what's still missing is caught up below. For whatever else it couldn't write, a hook (`journal-check`, run when Claude starts and on
  each message, checking once a day) looks at the last weekday's note; if its Meetings section isn't
  summarised yet (marked `%% journal %%`, hidden in reading view) or its
  Slack section is empty, Claude says in one line that it's catching up and
  fills them in, without asking, then backs up the vaults. The same hook
  adds today's agenda the same way, and catches up a failed morning run
  (below).
- **Work steps:** the journal also follows `journal.md` in private-cradle
  (see Claude Code), which can add sections of its own.
- **Cheap routine runs** (2026-12-15): the evening, retry and morning runs
  use Sonnet (`claude -p --model sonnet`), and so does the `journal` skill
  in a session (`model: sonnet`: `/journal agenda`, `/journal close` and
  the catch-ups `journal-check` starts). Their prompt gives the run's
  start time and a checks folder, `~/.local/state/cradle/journal/checks/`,
  kept between runs, where private-cradle's steps keep their change
  checks: a step whose sources haven't changed since it last ran is
  skipped and writes nothing, so a quiet day costs little.
- **Morning steps:** a second LaunchAgent, `local.obsidian-morning`,
  runs `obsidian-journal morning` on weekdays at 09:30 (on waking, if the
  Mac was asleep), so the day's notes are ready before it starts. It
  follows `morning.md` in private-cradle, whatever the day held, with the
  evening run's read-only tools, then runs `vault-sync`, so the evening
  run sees what it wrote as its own and updates it rather than adding a
  copy. Without `morning.md` it does nothing. It logs to the same file.
  It retries network failures as the evening run does. When it can't run
  (no access to `~/Documents`, no network, or the Claude run fails), it posts a macOS notification and
  leaves a `morning-failed` marker with the reason; `journal-check` then
  has the next Claude Code session that day tell you why (with the log
  path) so it gets fixed, and run the morning steps for the day itself.
  Once fixed, `obsidian-journal morning` re-runs the job by hand. A good
  run, morning or evening, clears the marker.
- **One writer at a time:** the morning and evening runs take turns on the
  daily note: one that finds the other writing waits up to 30 minutes,
  then leaves its day to the next session, as when it fails. While a run
  writes, `journal-check` offers nothing (the next message checks again),
  and a session about to write the note runs `obsidian-journal status`
  first (it says which run is writing, if any).
- `journal-data [YYYY-MM-DD]` prints what the summary is built from: your
  prompts and Claude's replies (shortened) in work sessions, every Notion
  write Claude called in them or their subagents (time, tool, command,
  page, and whether it was made), where the setup got in the way (`#
  Setup friction`: refused or hook-blocked tool calls and approvals nobody
  could give, in work sessions, subagents and the headless runs; the
  "Setup friction:" lines Claude and agents reported; lessons stored
  before any search for lessons in the same session or agent run; vault
  templates that differ from private-cradle's master copies (`template-drift`,
  today only, read-only); the journal log's
  failures; a `## ` heading the day's note has twice, such as a second
  `## Recruiting` from a rerun; and the previous day's headless runs, for what went wrong after
  that day's report ran, minus what it already listed), and your commits
  in work git repos up to four folders below home or below a work folder
  (any session's folder too), judged by `is-work`; a worktree's commits
  come under its main repo, once. The sessions are printed last, after
  the shorter sections, so a reader that cuts a long output short still
  gets them (2026-12-21). Shell history is not used.
  It skips a malformed session line but fails if jq is missing or fails,
  so the evening log says "journal-data failed" instead of "Nothing
  happened today".
- **Setup friction and the weekly setup review:** the journal ends Terminal
  with `**Setup friction:**` lines for what got in the way that day (not
  blocks that worked as intended). Every Monday, `/journal agenda` puts a
  "Setup review" block in the day plan (the first free 30 minutes from
  09:45, placed around the day's meetings; you can move it), listing
  last week's days with friction, or saying there was none
  (`setup-usage <Monday>` lists them too; `journal-check` is a
  once-a-day hook, so by hand it prints nothing but its `--help`). In
  it `cradle-maintainer` reviews the week's friction and how the setup
  was used: agents (which ran, how hand-offs went, hub work an agent
  should have had), skills (used, unused, misfired, missing), agentdb
  (lesson quality, search and store habits) and workflow efficiencies.
  It reads `~/.local/bin/setup-usage` (counts from Claude Code's
  transcripts since a day, never their text, each agent run once even
  when a resumed session copied it; in agentdb's habits a main session's
  lessons from the hook count as its search, and the headless journal
  runs, which skip agentdb, are left out; and the days whose notes have
  friction), the daily notes and
  `agentdb-recall --stats`, and returns one ranked table of at most
  about eight fixes and improvements (expected behavior, not
  workarounds), each made by the agent that owns it after you OK it;
  a week that needs more than the block gets a longer one proposed. A
  week with no session on Monday gets the review offered at its first
  session instead.

## What changed from the old setup

| Old setup | Now |
|---|---|
| `bash` | Same drop-in folder, moved to `~/.config/bash/rc.d`. The prompt shows path and git state via git's own `__git_ps1` (`*` unstaged, `+` staged, `%` untracked), `user@host` only over SSH, and a red `❯` after a failed command; the kube namespace and terraform workspace are gone. History is timestamped and saved per command but no longer shared live between open shells. A readline `inputrc` adds case-insensitive completion and prefix history search on Up/Down and `C-p`/`C-n`. `go install` targets `~/.local/bin`. Completions are generated once and lazy-loaded by bash-completion@2. `KUBECONFIG` is back to the default `~/.kube/config` |
| `asdf` | mise |
| `go`, `kubectl`, `helm`, `terraform` | mise (`latest` globally, pinned per project) |
| `python`, `miniconda`, `base-env.yaml` | uv; Python versions and environments are per project. mise keeps one global Python, pinned to the version gcloud needs |
| `ruby`, `rust` | Dropped (Rust was only there to build Alacritty) |
| `packages` | mise for CLI tools, Brewfile for apps. Homebrew git is replaced by Apple's. Removed: `ack` (use ripgrep), `tree`, `exa`, `aws-iam-authenticator` (use `aws eks get-token`), compiler libraries asdf needed, `ansible`, `argo`, `mkdocs`, `ctags`, `brew-cask-completion`, `curl`, `wget`, `make`, `telnet`, `watch`, `ncdu`, `gopass`, `ccrypt`, `aws-vault`, `coreutils`, `gnu-sed`, `gnu-tar`, `jq` (macOS ships it), `yq`, `kubectx` (use k9s or `kubectl config`), `bats-core`, and the Keybase, Signal, Chrome, Hammerspoon and Karabiner apps |
| `vim` | Neovim. NeoBundle is now lazy.nvim. ALE, vim-go and black are now LSP and conform, with Neovim's built-in completion. Helm charts get helm-ls and Compose files get Docker's language server (filetype rules in `lua/config/filetypes.lua`). polyglot and the syntax plugins are replaced by Neovim's built-in syntax highlighting. ack.vim is now fzf-lua. gitgutter is now gitsigns. Dropped: fugitive, surround, repeat, endwise, targets, tabular, indent guides, vim-test, markdown-preview and TypeScript support |
| `git` | Separate personal (GitHub) and work (any git host) identities, chosen by the repo's remote. Commits and tags are signed with SSH, not GPG. `git pull` rebases instead of merging. Current git settings are added (zdiff3, histogram diff, autoSetupRemote, etc.); settings that are now git's or Apple's defaults are dropped. Aliases that duplicated others or that signing-by-default made redundant (`ca`, `amend`, `ci`, `cs`, `csa`, `ris`, `tsa`, `dc`, `head`, `fap`, `r`, `ra`, `lg`, `lgs`) are removed, as are the rarely used `rero`, `rht`, `dh1`, `ff`, `ms`, `mc`, `ignore`/`ignored`/`acknowledge`, and the plain shortcuts `co`, `sw`, `b`, `aa`, `di`, `ds`, `rc`, `fa`, `dlb`, `drb`. Fetch no longer prunes local tags. The log aliases share one `--pretty=line` format |
| `gpg` | Dropped. SSH keys go in the macOS keychain instead of gpg-agent |
| `tmux` | Same prefix (`C-Space`), colours and `hjkl` pane movement. Splits are now `\` and `-`, resizing moved to `Ctrl-hjkl` so `L` jumps back to the last session again, `S` creates a named session and `X` closes the current one after asking. Windows and panes are numbered from 1; mouse support is on; copy mode uses vi-style `v`/`y` (to the macOS clipboard through Ghostty). The status bar shows the session name instead of the kube context, plus a PREFIX flag and the date and time (`Wed 2026-12-24 12:49`). Settings tmux removed or now defaults are dropped, and `reattach-to-user-namespace` is gone |
| `alacritty` | Ghostty, with its built-in `Gruvbox Dark` theme (the same palette). Block cursor everywhere, including the prompt; Option works as Alt. The first window at launch opens a tmux session picker |
