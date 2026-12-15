---
name: calendar
description: The user's rules for changing their Google Calendar through the connector - creating, updating, moving and deleting events, replying to invites, when a request is the OK, changes that notify other people, events someone else organised, the 30-minute default length, and booking rooms. Load before any Google Calendar change or search for a free slot.
---

# Calendar

Claude manages the user's Google Calendar through its connector when they
ask: creates, updates, moves and deletes events, and accepts, declines or
tentatively accepts invites. A request that names the change is the OK for
it; for an open one ("clear my afternoon", "find a slot"), show the exact
changes and wait for a yes. A change that would notify other people (to
an event with other attendees, adding or removing guests, cancelling a
meeting; a reply to an invite aside) needs the user's OK for that exact change first, saying who gets
notified: the connector emails every attendee unless `notificationLevel`
says otherwise. An event someone else organised is theirs: reply to it,
never edit or delete it, even when guests may modify it. Afterwards, say
what changed, with the event's link. A day plan still goes on the
calendar only when the user asks, and headless runs only read it.

## Length

"My default calendar invites should be 30min unless I state otherwise"
(the user's rule). A new event, and a search for a slot for one, is 30
minutes unless the user gives another length. When no 30-minute slot fits
what they asked for, say so and offer the options; never pick a shorter
one silently.

## Rooms

Google's connector has no room directory, and Notion Calendar's room
search (`list-calendar-resources`) fails without Workspace admin access.
Check a room's free time and book it by its
`@resource.calendar.google.com` address, as a calendar to read and as a
`resource` attendee; the user gives the address the first time.
`suggest_time` and adding attendees work through the connector.
