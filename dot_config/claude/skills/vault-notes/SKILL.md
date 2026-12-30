---
name: vault-notes
description: Conventions for the work Obsidian vault's repo deep dives (Engineering/Repos/<repo>/), project notes (Projects/) and initiative research (Projects/Initiative Research/) - where each lives, its properties, how it mirrors Notion one way, and how a deep dive splits into topic notes. Load before writing or changing one of these notes, from the vault or from a code repo (including repo agents writing a review).
---

# Repo deep dives, projects and initiative research

The user's rules (2026-11-30 to 2026-12-03). Notion is the source of truth
for projects, research and the deep dives that inform them; the vault
mirrors them one way. Writing to Notion follows the `notion-editing` skill
and happens in an agent.

- A deep dive into a code repo belongs to the project it informs. It
  lives in Notion, the source of truth, as a child page of that project's
  page in the initiatives database, with its topic pages under it. A deep
  dive whose scope spawns several initiatives is initiative research
  instead (below): it lives under its research doc, and the initiatives
  broken out of it relate back to that doc. One with no project yet stays
  vault-only until one exists.
  The work vault keeps a copy in that repo's own folder,
  `Engineering/Repos/<repo>/`, one folder per repo, so the Repos base still
  finds it: `<repo> Review.md` from `Templates/Repo Review.md` (properties
  `type: repo-review`, `repo` as `org/name`, `commit`, `reviewed`,
  `local_path`, and once it's in Notion `source` (its Notion page),
  `synced` and `project: "[[<Project>]]"`, or `research: "[[<Doc>]]"`
  under a research doc, with the top callout saying it mirrors Notion). Like the project notes, that copy is a one-way mirror:
  changes go to Notion first, never from the vault back. Its follow-up
  notes, such as a migration plan, go in the same folder with `type: plan`
  (or another fitting type) and the same `repo`. A large review splits its
  topics into notes beside it, `<repo> <Topic>.md`, with `type:
  reference`, `repo`, `commit`, `reviewed` and `part_of: "[[<repo>
  Review]]"` (plus `source` and `synced` when mirrored); the review keeps
  Start here, the key decisions and the roadmap, plus a `## Topics` list
  linking them. This holds for repo agents writing such notes too.
- The team's projects and initiatives live in Notion, the source of truth
  (a Projects page with an initiatives database). The work vault's
  `Projects/` notes are one-way mirrors of them, Notion to vault: a new
  project is created in Notion first (with the user's OK, like any Notion
  edit), then mirrored, and a change to a project goes to Notion first,
  never from the vault back. Each project gets one note in `Projects/`,
  from `Templates/Project.md`: `type: project`, `status` (idea, active,
  paused, done), `owner`, `priority` (high, medium, low), `target` (a
  date), `related` (wikilinks), `source` (its Notion page) and `synced`
  (when it was last mirrored), and a callout at the top saying it mirrors
  Notion and that changes go to Notion first. Links: in Notion, a
  page that exists in Notion is a mention and a vault-only note is plain
  text; the vault keeps its wikilinks. A project with supporting notes (plans,
  findings, references) gets its own folder: the main note is
  `Projects/<Project>/<Project>.md` (`type: project`), and the supporting
  notes beside it keep their own type (`plan`, `reference` and so on) and
  add `project: "[[<Project>]]"`. A project with no supporting notes stays
  a single note in `Projects/`. Work that began in a repo deep dive moves
  into the project folder once it becomes project work (a migration plan
  and its findings leave `Engineering/Repos/<repo>/`), and the repo review
  keeps a link to them. `Projects/Projects.base` lists notes with
  `type: project`, subfolders included.
- Larger ideas start as initiative research: an initiative research
  database beside the initiatives database holds one doc per research
  write-up, proposal or deep dive whose scope spawns several initiatives.
  A doc goes Draft, In review (with reviewers and a review-by date),
  Accepted, then Broken out, or Parked or Declined with the reason; its
  body is Context, Findings, Options, Recommendation, Proposed initiatives
  (one line and a one-sentence scope each), Open questions and a Decision
  log. Breaking out an accepted doc turns each proposed initiative into an
  initiatives row (status Idea) related back to the doc, after the user
  OKs the exact list of rows, and then the doc is Broken out. Scope that
  informs a single project isn't research: it stays under that project.
  The vault mirrors each doc one way, like the project notes, in
  `Projects/Initiative Research/<Doc>.md` from `Templates/Research.md`
  (`type: research`, `status`, `kind`, `owner`, `reviewers`, `review_by`,
  `initiatives` as wikilinks, `source`, `synced`), and a project note
  broken out of one has `spawned_from: "[[<Doc>]]"`.
- **`synced`** is when a mirror pass last wrote the note, as a local
  date and time to the second, `YYYY-MM-DDTHH:MM:SS` (2026-12-14; minutes
  only, `YYYY-MM-DDTHH:MM`, from 2026-12-07, the least-magic fix the user
  asked for; a date alone is from before then). Every pass that writes a
  mirror note, even only its `synced`, sets it to the current time, so
  each pass changes the line and `mirror-edits` counts only what came
  after it as the user's edits; with a date alone, a second pass on the
  same day looked like one. A page has changed since the note when its
  last edit is later than `synced`; against a `synced` in minutes, an edit
  within that same minute counts as already mirrored (the pass that wrote
  it ran right after; setup friction, 2026-12-14: same-minute pages were
  re-fetched every night). A date alone can't tell: a session sync
  compares every note in its tree with a date-only `synced` whose page was
  edited on or after that date, and stamps each with the full time. The
  callout's "synced YYYY-MM-DD" stays a date. Setting `synced` says the
  whole note matches the page as just fetched, so every write to a
  mirror note sets it, a partial one included (one accepted suggestion,
  one section), or `mirror-edits` later reads that text as the user's
  edit (setup friction, 2026-12-30). Before setting it, compare the rest
  of the note's mirrored text and properties with that fetch and bring
  any other difference level too; when one can't be (the user's own
  edit there), leave `synced` as it was and report the note as needing
  a sync, since a newer `synced` would hide the page's other changes.
  A note `mirror-edits` lists is called the user's edit only after that
  comparison: text that already matches the page was written by an
  earlier pass.
- Moving a mirror note (one with `synced`) to another folder: move it
  unchanged and run `vault-sync` before editing it, so the move is
  committed on its own. `mirror-edits` looks past an exact move to the
  note's last sync; a move committed together with edits counts as a
  sync and hides the user's edits made before it.
