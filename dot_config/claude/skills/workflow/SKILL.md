---
name: workflow
description: Sanity check for the user's one-hub workflow - decide whether a task belongs in the hub session itself, in a background agent from the hub, or in a separate Claude session in its own terminal tab, and give the exact next step. Use when the user runs /workflow, or asks whether something should be its own session, tab or agent ("should this be separate?", "am I doing this in the right place?").
---

# Where should this task run?

The user works from one hub session (a session started in the work folder)
that hands specialized work to agents running in the background (README's
"Working with Claude: one hub, specialist agents"). Answer for the task the
user names, or the one under way if they don't name one.

## Decide

Go down the list; the first match wins.

1. **Stays in the hub, done inline:** daily prep, the journal, to-dos, vault
   upkeep and links, a quick lookup or status check, a light task in a
   specialist's area that its rules leave to the hub (such as a card lookup
   during a meeting), and coordinating agents.
2. **Hub → an agent, in the background:** anything an agent covers, even if
   it's long. A question about a repo, a deep dive or a small edit there
   goes to that repo's agent; a change to the machine's setup to
   `cradle-maintainer`; a Notion write to the Notion agent for its area
   (private-cradle's README lists the agents). A follow-up continues the
   same agent. A small code fix can stay here too: the repo's agent edits,
   then the hub commits it with the `contribute` skill.
3. **A separate session, in its own tab:** only for
   - **real code changes** in a repo: several files, writing and running
     tests, iterating on a design or on CI, anything you'd want the repo's
     own CLAUDE.md, tools and hooks for. Start it inside the repo; close it
     once the pull request is open;
   - **a long setup project** in cradle (an hour or more of back-and-forth).

   Never for work an agent can do, and never one session or tab per area or
   per agent.

## Signs the hub is drifting

Mention any you see, even if the user asked about something else:

- the hub itself is reading many source files in a repo, or editing code
  across files (→ the repo's agent, or a repo session for real changes);
- the hub is making many Notion reads or writes inline (→ the Notion agent
  for that area);
- one specialist topic has gone back and forth for many turns in the hub
  (→ hand it to its agent, or a separate session if it's real code work);
- the session has run for days, or was compacted (→ start fresh: a new
  session, or `/clear` between unrelated work).

## Answer

Keep it short:

1. **Verdict:** one of "hub", "hub → `<agent>`", or "new session in
   `<folder>`, its own tab", with a one-line reason tied to the list above.
2. **The next step**, ready to use:
   - hub: just carry on;
   - agent: offer to hand it off now, with the brief you'd send;
   - new session: the steps (open a new tab, `⌃Space c`; then
     `cd <folder> && claude`), a ready first prompt that carries what the new
     session needs (the goal, what's decided, the relevant notes or files,
     and that the `contribute` skill applies before committing), and what the
     hub keeps meanwhile (a to-do pointing to the work). Don't open tabs or
     run anything in the terminal yourself unless the user asks.
3. Any drift signs from above, one line each.

If the user disagrees with the verdict, do it their way; if they say it
should become a rule, it goes into cradle's CLAUDE.md and README through
`cradle-maintainer`.
