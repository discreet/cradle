---
name: journal
description: Write or refresh a work daily note's "Meetings", "Terminal" and "Slack" sections (and any private-cradle adds) from the day's Calendar meetings and the user's notes, work Claude Code sessions, git commits and Slack conversations; add today's meetings as note headings (`/journal agenda`); and close out the hub's day (`/journal close`: open items into today's note for tomorrow's fresh session). Use when the user asks to journal, log or summarise a day into Obsidian, add today's agenda, or close out, wrap up or end their day; the evening LaunchAgent also runs it.
model: sonnet
---

# Journal

Three modes: **agenda** (`/journal agenda`, or "add today's meetings") puts
today's meetings into the note so the user can take notes under them; the
**summary** (`/journal [YYYY-MM-DD]`) writes the day's sections; **close**
(`/journal close`, or "close out my day") ends the day's hub session.

## The Meetings section

Shared by both modes. The user takes notes here during the day; never change
or remove their text. It looks like this:

```markdown
## Meetings
**Action items**
- [ ] Send the rollout plan to Dana (Platform sync)

### 10:00 Platform sync (with Dana, Lee)
- user's own notes, untouched
> [!summary]
> - Decided: roll out on Thursday.

### 14:05 Vendor call
- user's own notes
%% journal %%
```

- Meeting headings are `### HH:MM Title (with who)`, in time order, naming a
  team or a few people rather than every guest. The user also adds headings
  as `### HH:MM` plus a few words of their own (from `Templates/Meeting.md`),
  possibly before the meeting's real start time.
- Yours to write and rewrite: the meeting headings, the `**Action items**`
  list at the top, the `> [!summary]` callout at the end of a meeting, and the
  marker on the section's last line: `%% agenda %%` once the agenda is in,
  `%% journal %%` once it's summarised. Everything else is the user's.
- **Matching** a user heading to an event: the event in progress at that
  time, else the one starting within 15 minutes after it. Rewrite a matched
  heading in the format above, keeping the user's notes under it. Leave a
  heading that matches no event as it is (an unscheduled meeting). Never put
  two headings for the same event; merge by moving the user's text under one.

## Agenda

1. **Archive** yesterday's and older notes first: run `daily-archive`, if
   it's installed, even when the rest of this mode is skipped (it moves each
   past `YYYY-MM-DD.md` from the top of the daily notes folder into its
   month and week folder; see "Finding or creating the note"). It prints
   what it moved. If it skipped a note because the archive already has one
   for that day, or says it has no access, tell the user what it printed;
   it never overwrites, so both copies are kept for them to merge.
2. **Day plan:** if the previous weekday's note (or today's) has a
   `**Plan for <Ddd> YYYY-MM-DD**` block for today in its `## Notes` (the
   bold line and the table under it), show it to the user and, unless
   today's note already has it, copy it to the top of today's `## Notes`
   (find or create the note as below). It goes on the calendar only if
   the user asks (global instructions, "Calendar").
   The hub keeps the user to it through the day (global instructions).
3. **Monday's setup review:** on a Monday, add a `Setup review` block to
   today's plan, unless it has one. Place it after step 5 has listed
   today's events: the first free 30 minutes from 09:45 that no event or
   plan block takes (09:45–10:15 when that's free; the user's default
   length); without Calendar tools, 09:45–10:15, saying it wasn't checked
   against meetings. With no plan yet, start one (the `**Plan for <Ddd>
   YYYY-MM-DD**` line and a Time | Block table) at the top of today's
   `## Notes`. It's the week's review of how the setup was used (agents,
   skills, agentdb, procedures) and of its friction: the hook's message
   (`journal-check`, once a day, so not by hand) names the past week's
   days with `**Setup friction:**` lines, which the block lists, or it
   reads `Setup review: no setup friction last week, usage only`;
   `setup-usage <that Monday>` lists the same days at any time. When the block comes, hand the review
   to `cradle-maintainer` ("Setup review": friction and improvements
   grouped by cause, fixes proposed for the user's OK). The user can move
   it.
4. **Day:** today. Skip steps 5 and 6 if Google Calendar tools
   (`mcp__claude_ai_Google_Calendar__*`) aren't available, and say so.
5. List today's events (see "Which events" below).
6. Find or create today's note (below), then add a heading for every event
   that has none, in time order, matching existing headings as above. Keep
   everything already in the section, and end it with `%% agenda %%` unless
   it already ends with `%% journal %%`. Running it again later in the day
   adds only new events.
7. **Yesterday's open items:** if the last weekday's note has a
   `## Open items` section (from `/journal close`), list its unchecked
   items to the user in one line each, so the fresh session starts from
   them. Don't copy them: each lives in that note until it's done.
8. **AWS sign-in:** where Claude has AWS access (`AWS_PROFILE` is set in
   the session), run `aws sts get-caller-identity --output text` once, on
   that default profile (read-only; one Identity Center sign-in covers
   every profile), and say in one line whether it worked. When it fails
   with an expired or missing sign-in, say the user should `assume` any
   profile in a terminal before handing out work that needs live AWS (a
   repo agent's deep dive would otherwise run on the code alone); never
   sign in yourself. Any other error: quote its first line.
9. **Work steps:** if `~/.config/private-cradle/claude/agenda.md` exists
   (in private-cradle, the private side of cradle), follow it for today.
   Sections it adds are its own, and its rules hold here too.

## Close

Only when the user asks (never in a headless run). The hub starts fresh each
morning, so anything still open has to be written down before the session
ends.

1. **Background agents:** list every agent started in this session that
   hasn't reported yet (name and task). If there are any, say so and stop:
   finish the close when they've reported, unless the user says to close
   now; then each one is in-flight work (step 2).
2. **Collect what's open** from this session: approvals the user hasn't
   given (an apply, a Notion or Linear change, a commit), items waiting on
   someone else, and work in flight (an agent that hasn't reported, a draft
   partway through, a change made but not committed), each with where it
   lives (the agent's name, the file, the Notion page, the ticket). Notion
   pages agents left suggested edits on are open while any is still
   pending: check each with `notion-get-comments` (a read; pending ones
   have `kind="suggested_edit"`).
3. **Write them into today's note** (find or create it as below) under
   `## Open items`, replacing that section if it's there and touching
   nothing else (add it after `## Notes`, or at the top of the body). One
   Tasks item each, the to-do rules applying: `- [ ] Approve …`,
   `- [ ] … #waiting` for someone else's move, `- [ ] Resume …` for work in
   flight, with a few words on where to pick it up. An item that already
   lives elsewhere (a hub note's Action items, a project note, Linear) gets
   a link to it, not a copy. A page with suggestions waiting is `- [ ]
   Review suggested edits on [<title>](<url>)`. Nothing open:
   `- Nothing.` Then, when agents made Notion changes directly this session
   (the `notion-editing` skill's mechanical changes and published
   rewrites), write their log lines from the agents' reports under
   `## Notion log` after it, replacing that section if it's there.
4. **Tomorrow's plan:** if the user agrees a plan for the next working
   day, write it into today's `## Notes` as a `**Plan for <Ddd>
   YYYY-MM-DD**` line and a table (Time | Block, with "Open" buffer
   blocks), on the calendar only if the user asks; tomorrow's agenda
   copies it forward.
5. **Back up:** run `vault-sync`, as in the summary's last step.
6. **Remind the user** to start a new session tomorrow morning rather than
   `--continue` this one, unless they've just left work in flight that only
   this conversation holds.

## Summary

1. **Day:** today, unless the user names a date. Use `YYYY-MM-DD`.
2. **Terminal:** run `journal-data <day>`. It prints each work Claude Code
   session of that day (folder, the user's prompts and Claude's replies,
   shortened), the Notion write calls in them (`# Notion writes`), where
   the setup got in the way (`# Setup friction`: refusals, hook blocks,
   approvals nobody could give, "Setup friction:" lines sessions and agents
   reported, the journal log's failures), and the user's commits in work
   git repos. The sessions come last, since they're most of the output:
   when the output is cut short or saved to a file, the other sections are
   still read in full. Personal sessions
   and repos are left out on purpose; never add them. The Notion writes
   are for a section that lists them, if private-cradle's steps add one;
   Terminal doesn't repeat them.
3. **Slack**, only if Slack tools are available, under either name: the
   claude.ai connector's `mcp__claude_ai_Slack__*` or the Slack plugin's
   `mcp__plugin_slack_slack__*` (same tools after the prefix; a session has
   one or the other). Otherwise leave Slack out and say so. With `slack_search_public_and_private`
   (`sort: timestamp`, `response_format: concise`, following `cursor` until
   there are no more pages):
   - messages the user sent: `filters: "from:<@USER_ID> on:<day>"`;
   - messages mentioning them: `keywords: ["<@USER_ID>"]`, `filters: "on:<day>"`;
   - DMs and group DMs they received: `filters: "on:<day>"`,
     `channel_types: "im,mpim"`.
   The user's ID is in the search tool's description, or from
   `slack_read_user_profile`. Read a thread with `slack_read_thread` only when
   the search results don't make the conversation clear. Concise results
   carry no permalink: a message the note links is found again with
   `response_format: detailed` (the global instructions' "Slack").
4. **Meetings**, only if Google Calendar tools are available; otherwise leave
   the Meetings section exactly as it is and say so. List the day's events
   (see "Which events"). If an event has meeting notes attached (a Google
   Doc) and Google Drive or Docs tools are available, read them too
   (Drive's `read_file_content` or Docs' `read_doc`). In the evening run
   only read tools are allowed; a source whose call is refused is one you
   couldn't reach (step 6).
5. If there are no meetings, sessions, commits or Slack messages, say so and
   skip to step 8.
6. **Write the sections.** Keep each short enough to skim in a minute, and use
   `[[wikilinks]]` only to notes that already exist in the vault.
   - `## Meetings`, as described above: a heading for every event, matched to
     the user's headings. Under each meeting the user took notes for (or that
     has attached notes), a `> [!summary]` of a bullet or two: what was
     decided and what the user is to do. Collect the user's action items from
     all meetings in `**Action items**` (`- [ ]`, with the meeting in
     brackets). End with `%% journal %%`.
   - `## Terminal`, grouped by project or repo: a few bullets on what was done
     and why, decisions made and anything left open (not a list of commands),
     then the commits, one line each: `abc1234 subject`. Last, when
     `# Setup friction` lists anything: `- **Setup friction:**` with one
     sub-bullet per distinct problem, in plain words with where it happened
     and, if the day's sessions say, whether it's fixed already (one line
     for several refusals of the same thing; a block that did what it
     should, such as a refused write, isn't friction: leave it out). These
     lines feed the weekly setup review; nothing else goes there.
   - `## Slack`, grouped by channel or DM: what each conversation was about,
     what was decided, and what's still waiting on the user (questions put to
     them, requests, follow-ups they promised). Lead with anything waiting on
     the user.
   - A source you checked that had nothing gets one line, `- Nothing.` (in
     Meetings, keep any notes and still end with `%% journal %%`). A
     connector call that times out or drops its connection gets two more
     tries, a few seconds apart; a source still failing is one you couldn't
     reach. Leave it as it is (the next interactive session catches it up)
     and end your reply with one line for each: the source and its error.
7. **Update the note:** replace Terminal and Slack if the note has them (up to
   the next `## ` heading) and touch nothing else; otherwise append them.
   Merge Meetings as described above instead of replacing it.
8. **Work steps:** if `~/.config/private-cradle/claude/journal.md` exists (in
   private-cradle, the private side of cradle), follow it for the same day, even when step
   5 found nothing else. Sections it adds are its own; leave them to it,
   and its rules hold here too.
9. **Back up:** run `vault-sync`, if it's installed, so the vault's backup
   repo has the new summary (it's allowed without asking). Skip this when
   your prompt says the run backs up after you (the evening run). If it
   fails, tell the user what it printed.

## Which events

The user's primary calendar for the day. Keep the events they organised or
didn't decline; leave out all-day events (out of office, holidays, working
location) and blocks with no other guests (focus time).

## Finding or creating the note

The work vault is named in your global instructions; the journal is only
ever written there, never to the personal vault. Read
`<vault>/.obsidian/daily-notes.json` if it exists: `folder` is where daily
notes live (default: the vault root) and `format` is the file name as a
Moment.js date format (default `YYYY-MM-DD`).

Only today's note stays at the top of that folder, `<folder>/<day>.md`.
Every morning `daily-archive` moves the older ones into
`<folder>/YYYY-MM MMMM/Week N/<day>.md`, with the month's English name
(`Daily/2026-11 November/Week 4/2026-11-24.md`); Week 1 is days 1–7, Week 2
days 8–14, Week 3 days 15–21 and Week 4 the 22nd to the month's end. So for
an earlier day, look in its archive folder first, then at the top (not
archived yet). Never make a second note for a day that has one.

In a session (not the scheduled run itself), run `obsidian-journal status`
before writing a daily note: when it says a run is writing the note, tell
the user and write after that run ends, then refresh what it wrote rather
than adding a second copy of a section.

If the note doesn't exist, create it where it belongs: today's at the top;
an earlier day's (catching up a day nobody opened a note for) straight in
its archive folder, creating the folders, since the next archive run would
move it there anyway. Create it from the template named by `template` in
the settings (`<vault>/<template>.md`), with `{{date}}`, `{{date:FORMAT}}`
and `{{title}}` filled in for that day. Without a template, create the note
with the properties `type: daily` and `date` (`YYYY-MM-DD`) and only the
sections you write. If the note has no `## Meetings`, add it
before `## Terminal` (or at the end).

## Leave out

Secrets (tokens, passwords, keys, connection strings, meeting passcodes,
meeting links and dial-in numbers), anything from vault folders you must not
read, and details about other people beyond what the work needs.
