# Changelog
All notable user-facing changes to the SDSC bot.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [4.16.0] - 2026-12-06

### Added

- An admin can clear every session from one date, leaving that date with no
  sessions. The repeating weekly template must stay non-empty, and an
  explicitly cleared date stays cleared when the template is later edited.

### Fixed

- A two-week group whose first week has no sessions no longer sends a picking
  prompt or a reminder for that group.
- The four-week absence count ignores cleared, holiday, and exam weeks.
- Scheduling milestones use the same clock as the configured times, so they
  stay correct on hosts that are not set to UTC.

## [4.15.2] - 2026-11-14

### Changed

- Releases publish only the bundles; verification uses the digest GitHub attaches to each asset instead of a duplicate `.sha256` file.

## [4.15.1] - 2026-11-14

### Changed

- x86 asset renamed to `amd64`, matching Debian architecture naming.

## [4.15.0] - 2026-11-14

### Added

- Release builds for aarch64 alongside x86_64; assets are named
  `sdsc-bot-<version>-x86.tar.gz` and `sdsc-bot-<version>-arm64.tar.gz` and
  `sdsc.sh` fetches the one matching the host architecture.

### Fixed

- Admin API selected-week cases no longer depend on today's date.

## [4.14.3] - 2026-11-02

### Changed

- Announce role-grid upgrades only when that user's button labels or ordering
  differ from the grid they last received.

## [4.14.2] - 2026-11-02

### Changed

- Keep the reminder confirmation result to the requested status line only.

## [4.14.1] - 2026-11-02

### Fixed

- Run the bot as a lingering user service and perform updates without sudo.
- Deploy local packages on the current machine without SSH, downloads, or builds.
- Session reminder confirmations now remove their inline controls on every
  terminal path, and successful results no longer leave a Dismiss button.

### Changed

- Deployment and rollback preserve bundle ownership by the configured
  unprivileged service account instead of resetting it to root.

## [4.14.0] - 2026-11-02

### Added

- Added default-on per-session reminders for current allocated recipients,
  including out-members, with per-recipient opt-out, a separate global
  `session-reminder` outbound switch, and durable catch-up/deduplication.
- Added `/config_remind`, reminder status, and once-per-release role-grid refresh for
  existing users.

### Changed

- Moved add-out-user, ask, and broadcast controls off the admin grid and into
  More Commands while retaining their slash commands and aliases.
- Track the systemd service for the unprivileged `sbo` runtime account and
  document migration, deployment ownership, and user acceptance before cleanup.

## [4.13.2] - 2026-10-27

### Fixed

- `/mystatus` labels the persisted attendance count as `Attendance`.

## [4.13.1] - 2026-10-27

### Fixed

- `/mystatus` now shows the persisted attendance balance without a per-location
  breakdown or listing attended sessions.

## [4.13.0] - 2026-10-26

### Added

- Added role-scoped Telegram commands to list pending registrations and pending
  members, plus a read-only authenticated API for console registration lists.

## [4.12.2] - 2026-10-26

### Fixed

- Console API keys are now authorized only for the configured console account;
  admin-owned keys are rejected across API routes. Attendance corrections use
  the console-wide scope, and `/bind_key` has been removed.

## [4.12.1] - 2026-10-26

### Fixed

- Admin user rosters now show persisted aggregate session balances for members,
  omit location-by-location counts, and no longer show a redundant empty group
  for out-members.

## [4.12.0] - 2026-10-26

### Added

- Added admin-bound console keys and server-authoritative attendance-correction
  targets, previews, and one-time confirmed apply requests.

## [4.11.2] - 2026-10-26

### Fixed

- Manual attendance dates now display in the readable `YYYY-Mon-DD` format,
  with `Sept` used for September, while stored dates remain canonical.

## [4.11.1] - 2026-10-26

### Fixed

- Manual attendance corrections now show the selected member's session count,
  last-attended date, and persisted balance, then require confirmation of a
  complete before-and-after preview. Prompts and previews can be cancelled and
  are dismissed when another command starts.

## [4.11.0] - 2026-10-26

### Added

- Added admin attendance-balance corrections with group and global-admin scopes,
  optional last-attended dates, and persistent attendance summaries.

### Changed

- Reconciled last-attended dates after attendance reversals and refreshed
  legacy same-day absence notices without duplicating the original notice.

## [4.10.1] - 2026-10-26

### Changed

- Standardized multiword slash commands to underscore-separated names,
  abbreviating `remove` as `rm`; previous slash spellings remain supported.

## [4.10.0] - 2026-10-26

### Added

- Added configurable initial/follow-up attendance reminders and absence
  reminders, each with an independent weekday and local time.
- Anchored attendance and absence reminders to the latest completed Saturday
  through Friday session block.

### Changed

- Availability guidance now reports each weekend's configured lock weekday,
  date, and time.

## [4.9.1] - 2026-10-23

### Fixed

- `/rm_allocate_entry` confirmation now names recipients whose notices were
  sent and separately reminds the operator about recipients who were not
  notified.

## [4.9.0] - 2026-10-17

### Added

- Added authenticated selected-week schedule retrieval and temporary/recurring schedule preview and commit APIs.
- Added selected-week allocation removal targeting outside the rolling window, with server-side lock validation.
- Expanded the Telegram temporary removal picker to four-week pages with continuing navigation and visible locked weeks.

## [4.8.1] - 2026-10-17

### Fixed

- Clarified the temporary schedule prompt's week selection, date syntax, and
  optional maximum-person examples.

## [4.8.0] - 2026-10-17

### Added

- Added authenticated allocation-removal preview and execution endpoints with
  current-window validation, whole-session temporary overrides, and batched
  removal notices controlled by the schedule-change route.
- Added the gadmin `/rm_allocate_entry` selection and confirmation flow for
  allocations in the current two-week window, including locked dates.
- Added console confirmation controls to remove an allocation or delete a
  session from one week without changing the recurring schedule.
- Set-time confirmation now lists allocations affected by its schedule mutation
  and states whether schedule-change notifications are enabled.

### Fixed

- Temporary session changes preserve surviving allocation and availability
  entries while removing only data belonging to removed sessions.

## [4.7.6] - 2026-10-17

### Fixed

- Temporary `/settime` changes now preserve availability and allocations for
  sessions that remain, while removing records only for deleted sessions.

## [4.7.5] - 2026-10-11

### Fixed

- Interactive attendance marking now supports staged Done/Cancel actions and
  closes its controls when finished.
- Temporary `/settime` week labels show the correct Monday-Sunday calendar
  range, and selection controls close before previews appear.
- Typed admin and console wizards now dismiss stale Cancel controls before
  showing their next step or result.
- Set-exp and group-assignment pickers now have cancellation paths.

## [4.7.4] - 2026-10-11

### Fixed

- Temporary `/settime` week labels now show the correct Monday-Sunday calendar range.

## [4.7.3] - 2026-10-08

### Fixed

- Auto group assignment now counts existing regular members and fills the
  smallest group first instead of round-robining only new members.

## [4.7.2] - 2026-10-08

### Fixed

- `/setexp` now lists only members whose experience differs from the selected
  target.

## [4.7.1] - 2026-10-08

### Fixed

- `/setexp` now lists only members whose experience differs from the selected
  target.

## [4.7.0] - 2026-10-08

### Added

- Added the interactive gadmin `/assigngroup` flow with auto previews,
  per-group member selection, skipped-handle reporting, and confirmation.
- Deaggregated oversized Dart test suites into focused files and support
  harnesses.

## [4.6.2] - 2026-10-07

### Fixed

- Dismissed the handle-entry prompt's Cancel control when the removal batch is
  submitted or completed.

## [4.6.1] - 2026-10-07

### Fixed

- Dismissed the inline removal controls after confirmation, cancellation, or
  an invalid removal request.

## [4.6.0] - 2026-10-07

### Added

- Added the gadmin `/removeuser` batch flow for archiving active users and
  cancelling pending registrations, with matching console support.

## [4.5.1] - 2026-10-07

### Fixed

- Replaced the admin group-users button with all-status, moved `/groupuser` to
  More Commands, and renamed the repick button to `(re)pick`.

## [4.5.0] - 2026-10-07

### Added

- Group-admin status now shows each regular member's last recorded attendance
  date. Out-members are excluded because their attendance is not tracked.

## [4.4.2] - 2026-10-07

### Fixed

- Restored clickable repick session buttons by preserving the slot payload in
  callback data.

## [4.4.1] - 2026-10-07

### Changed

- New out-members now default to no availability notifications. Existing saved
  notification preferences remain unchanged.

## [4.4.0] - 2026-10-06

### Added

- Added independent active-outreach controls for prompts, reminders,
  schedule-change re-prompts, allocation notices, checker lists, attendance and
  absence reminders, `/ask`, and broadcasts through the authenticated API and
  desktop console Schedule panel.

### Fixed

- Availability pickers now preserve session capacity metadata when reading
  allocations, so allocated counts such as `1/4` are rendered correctly.

## [4.3.7] - 2026-10-06

### Fixed

- Availability pickers now preserve session capacity metadata when reading
  allocations, so allocated counts such as `1/4` are rendered correctly.

## [4.3.6] - 2026-10-06

### Fixed

- Replaced invalid hyphenated slash commands with `/checkstatus` and
  `/synccalendar`.
- Kept `check-status` as a checker button only; `/checkstatus` is the
  console-only testing command and is described in `more-cmd`.

## [4.3.5] - 2026-10-06

### Fixed

- Added spacing before the privileged `/start` `more-cmd` guidance.

## [4.3.4] - 2026-10-06

### Fixed

- Restored descriptions beside every visible `/start` button instead of
  showing button names alone.

## [4.3.3] - 2026-10-06

### Fixed

- `/start` now visibly lists every role button under its Console, Global
  admin, Admin, Member, Out-member, or Checker section.
- `more-cmd` keeps the same effective-role color in the visible `/start`
  sections and the attached keyboard.

## [4.3.2] - 2026-10-06

### Fixed

- Restored visible role sections in `/start` for console, global-admin, admin,
  member, out-member, and checker users while preserving the complete role
  buttons.
- Grouped `more-cmd` output by Console, Global admin, and Admin roles and kept
  button-backed commands out of the additional-command list.

## [4.3.1] - 2026-10-06

### Changed

- Renamed the additional-command button to `more-cmd`.
- Styled `more-cmd` blue for admins and red for global admins.
- Updated `/start` to point privileged users to the `more-cmd` button.

## [4.3.0] - 2026-10-06

### Added

- Added a green `more-commands` button for console, admin, and global-admin
  grids. It shows additional slash commands not already represented by buttons,
  with entries filtered by the user's roles and permissions.
- Added canonical `/allstatus` and `/allusers` command names while retaining
  `/status` and `/users` compatibility.

### Changed

- Admin, global-admin, and console `/start` messages no longer list commands;
  the console retains its `/grid` guidance. The existing member, out-member,
  and checker start messages remain role-specific.
- The retired-member `/start` message now thanks the person and expresses hope
  to see them in the future.

## [4.2.1] - 2026-10-06

### Fixed

- Restored the `all-status` and `all-users` text commands and listed them in
  `/start`, while keeping their buttons off the admin and global-admin grids.

## [4.2.0] - 2026-10-06

### Added

- `/adduser` and `/addoutuser` accept whitespace-separated batches, both in
  direct commands and the confirmation wizard.
- Added the out-member control to the admin grid.

### Changed

- Removed `/status` and `/users` from admin grids while keeping them as typed
  commands.
- Removed outdated sharp-hour allocation promises from member guidance; new
  availability is allocated immediately.

## [4.1.1] - 2026-10-04

### Fixed

- Schedule API and runtime milestones now preserve and apply editable
  weekdays as well as times.

## [4.1.0] - 2026-10-04

### Added

- Persisted runtime controls for prompt, reminder, lock, and checker weekdays
  and times.
- Authenticated schedule read/update API for the desktop console.

### Changed

- Scheduler and rolling windows now use the persisted timing configuration.
- Removed the experience control from Telegram role grids while preserving the
  `/setexp` admin command and existing allocation logic.

## [4.0.2] - 2026-10-04

### Fixed

- Included users' preferred names in the desktop console user payload.

## [4.0.1] - 2026-10-04

### Fixed

- Prevented out-members from becoming global admins.
- Added notification preference reads for the desktop console.
- Kept allocated out-members visible in attendance data while disabling their
  attendance actions.

## [4.0.0] - 2026-10-03

### Added

- **Out-members.** Added the out-member role, notification preferences, and
  the `notify` control alongside the normal availability grid.
- **Role conversions.** Added `/addoutuser` and latest-request-wins handling
  for pending member, out-member, checker, and admin roles.
- **Independent console identity.** The console can operate alone or alongside
  any normal account role without being auto-created as a member.

### Changed

- Out-members remain eligible for availability and allocation but are excluded
  from attendance, experience, group, ask, broadcast, and absent-member flows.

## [3.2.5] - 2026-10-03

### Fixed

- **Set-time conflict UI.** Choosing same-session or separate-session now
  replaces the conflict prompt instead of leaving its old buttons visible.
- **Set-time input guidance.** The prompt now names `[<max-num-ppl>]` and shows
  both a max-limited and an unlimited input example.

## [3.2.4] - 2026-10-03

### Fixed

- **Capacity visibility while editing schedules.** `/settime` now documents
  the optional max and echoes `[max N]` in every acknowledgement and
  confirmation line.

## [3.2.3] - 2026-10-03

### Changed

- **Overlapping session classification.** `/settime` now asks whether
  overlapping same-day/location sessions are one session with different
  durations or two separate sessions before confirming the schedule.
- Same-session choices share one capacity pool without inventing a merged time
  range.

## [3.2.2] - 2026-10-03

### Fixed

- **Release analyzer warning.** Removed an unused removal-picker local so the
  release analyzer passes cleanly.

## [3.2.1] - 2026-10-03

### Changed

- **Session removal flow.** `/settime` removal now presents the current
  sessions as tick buttons and confirms the selected removals instead of
  requiring the operator to retype session lines.

## [3.2.0] - 2026-10-03

### Added

- **Per-session capacity.** Schedule lines may now end with a positive maximum
  such as `sat 09:00 15:00 Pasir Ris 5`; omitted maxima remain unlimited.
- **Immediate allocation.** Availability is allocated immediately in indication
  time order, while the previous sharp-hour path remains available as a
  deprecated compatibility path.
- **Capacity-aware pickers.** Limited sessions show `allocated/max` and become
  unselectable when full.

## [3.1.1] - 2026-10-03

### Fixed

- **Repick window visibility.** Locked weekends remain visible as locked
  context while the next open weekend stays selectable.
- **Holiday opt-out labels.** Holiday buttons now name the holiday period,
  such as recess week, winter holiday, or summer holiday, and opt out across
  the contiguous period.

## [3.1.0] - 2026-10-03

### Added

- **Guided schedule changes.** `/settime` now offers temporary or persistent
  changes, then add, remove, or rewrite actions. Temporary changes target one
  week and can resolve a weekday explicitly with `day as YYYY-MM-DD`.
- **Automatic overlapping-pick cleanup.** Selecting a new booked or backup
  session automatically unticks conflicting booked/backup choices in the same
  week, while overlapping backup choices remain allowed.
- **Set-time grid button.** Global-admin grids now include `set-time` as the
  button form of `/settime`.

## [3.0.6] - 2026-09-17

### Changed

- **Removing the global admin returns them to a regular member.** It used to
  archive them as `old` (no prompts, no allocation); now their group is
  dissolved and they stay an active member.
- Transient long-polling network hiccups are logged once per 30 minutes
  ("auto-retrying") instead of dumping the full exception on every retry.

### Added

- The attendance payload marks each session with `started`, so the console can
  tell which sessions can be marked yet.

## [3.0.5] - 2026-09-17

### Changed

- **`/settime` acknowledges each line properly.** Instead of "Added 1
  session(s)" every time, the bot counts up ("Added session 2 (2 so far)")
  and lists exactly what it just parsed, numbered as in the final
  confirmation. Several lines in one message are acknowledged as a range.

## [3.0.4] - 2026-09-17

### Changed

- **`/status` shows the response tally plainly.** "Responded: x/y" is now
  followed by "Still to respond (n)" and, when the quiet rule skips someone,
  "Not prompted this cycle (n)", so the numbers add up to the registered
  members instead of an ambiguous "+n pending".

## [3.0.3] - 2026-09-17

### Fixed

- **`/settime` no longer saves an empty schedule.** A location that resolves
  automatically (a built-in name, or any approved alias) is now written into
  the draft, so the confirmed activity list is saved as real sessions. If no
  location resolves, the save is refused instead of wiping the schedule.
- **Only members who indicated availability are asked to pick again** after a
  schedule change. Members who did not respond, or answered "not available",
  are left alone.
- The save confirmation reports the number of re-prompted members correctly.

## [3.0.2] - 2026-09-17

### Fixed

- **`/start` help now lists the new commands.** The console section gains
  `/locations`, `/addlocation` and `/addalias`, and the global-admin section
  gains `/settime`.

## [3.0.1] - 2026-09-17

### Fixed

- **Leftover sessions from the old Saturday-only model no longer appear.**
  Startup now hides and removes any session that is not part of the current
  schedule template, so stale rows cannot resurface in the pickers or the
  allocation pool.

## [3.0.0] - 2026-09-17

### Added

- **`/settime` (global admin).** Replace the activity schedule from chat: send
  one line per session (`day startTime endTime location`, e.g.
  `sat 9:00 13:00 PR`), then `done`; the bot lists the parsed sessions and asks
  for confirmation with a button. Any weekday is allowed, times accept many
  spellings (`9`, `9:00`, `9am`, `3pm`), and locations match their names and
  aliases. A typed command only — it never appears in the role grid.
- **Dynamic locations.** Sessions are no longer tied to the two built-in
  places: a console can approve new ones with aliases (`/addlocation`,
  `/addalias`, `/locations`, or the desktop console app). A location the bot
  does not recognise in `/settime` becomes a new-location request; once the
  console approves it, the global admin is told and can confirm the list.
- **Admin API:** `GET /api/locations`, `POST /api/locations` and
  `POST /api/locations/{id}/approve`; per-user attendance now also reports a
  `byLocation` map alongside the `ocbc`/`pasirRis` counts.

### Changed

- **Schedule template instead of fixed AM/PM slots.** Recurring sessions come
  from a stored template (seeded from the old slot windows on upgrade, so
  nothing changes until the first `/settime`). Availability pickers, allocation
  and attendance follow the template's days and times, and a member can no
  longer be booked into two sessions whose times overlap.
- Session labels show the real time range (e.g. `Pasir Ris · Saturday
  09:00-13:00`) instead of AM/PM.

### Fixed

- **Schedule changes rebuild only the open weekends** and re-prompt the members
  whose availability was cleared; already-locked weekends keep their schedule.

## [2.1.0] - 2026-09-17

### Added

- **Console global-admin management.** The admin API can now appoint and
  remove the singleton global admin (`POST /api/users/{id}/gadmin`), so the
  desktop console no longer needs the Telegram `/addg` `/rmg` commands to
  hand the role over. The one-global-admin rule is enforced in the same
  transaction as the change.

## [2.0.5] - 2026-09-14

### Changed

- **Global-admin commands.** Renamed `/add-gadmin` and `/rm-gadmin` to
  `/addg` and `/rmg` for Telegram command compatibility.

## [2.0.4] - 2026-09-14

### Fixed

- **Broadcast cancellation.** The broadcast wizard's Cancel button no longer
  enters the member availability-cancellation flow.

### Changed

- **Role display.** Global admins appear above normal admins in roster views,
  and a console global admin is displayed as `gadmin` only.

## [2.0.3] - 2026-09-14

### Fixed

- **Broadcast cancellation.** The broadcast wizard's Cancel button no longer
  enters the member availability-cancellation flow.

### Changed

- **Role display.** Global admins appear above normal admins in roster views,
  and a console global admin is displayed as `gadmin` only.

## [2.0.2] - 2026-09-14

### Changed

- **`/start` help.** Global admins now see inherited admin commands under a
  separate Admin section and global-admin-only commands under a Global admin
  section.

## [2.0.1] - 2026-09-14

### Fixed

- **Role grids.** Console command-only controls no longer appear in the grid.
  Global admins now see their inherited normal-admin controls in blue, their
  member controls in green, and only global-admin-specific controls in red.

## [2.0.0] - 2026-09-14

### Added

- **Global administrator role.** The bot now supports exactly one persisted
  global admin, with atomic appointment/removal and safe migration of the
  existing console administrator.

### Changed

- **Role separation.** Console controls and global-admin controls are now
  independent, with command ownership and Telegram grids reflecting each role.
- **Archived users.** Former users remain stored for recovery but are hidden
  from Telegram roster and status views.

## [1.14.2] - 2026-09-14

### Changed

- **Backup allocation preference.** Experienced members prefer OCBC and newer
  members prefer Pasir Ris when choosing among offered backup sessions. Members
  with an OCBC attendance streak of two or more prefer Pasir Ris, with a
  fallback to OCBC when no Pasir Ris option is offered.

### Fixed

- **Cross-weekend allocation.** A booked session and a backup session at the
  same time on different weekends are now treated as separate allocations.

## [1.14.1] - 2026-09-14

### Fixed

- **Cross-weekend allocation.** A booked session and a backup session at the
  same time on different weekends are now treated as separate allocations.

## [1.14.0] - 2026-09-14

### Changed

- **Profile information.** `/setinfo` now collects only a member's preferred
  name. Legacy full name, school email, and matriculation fields remain
  deprecated for database and API compatibility but are no longer shown.
- **Console controls.** Removed the console `full-info` command and grid button.

## [1.13.2] - 2026-09-14

### Fixed

- **Availability picker formatting.** Slot edits now render emphasis instead of
  showing literal HTML tags.
- **Broadcast confirmation previews.** Operator-supplied text is escaped before
  HTML rendering, so angle brackets cannot break the confirmation.

## [1.13.3] - 2026-09-14

### Changed

- **Profile information.** `/setinfo` now collects only a member's preferred
  name. Legacy full name, school email, and matriculation fields remain
  deprecated for database and API compatibility but are no longer shown.
- **Console controls.** Removed the console `full-info` command and grid button.

## [1.13.1] - 2026-09-09

### Fixed

- **Console `/start`.** The welcome message now escapes the literal
  `/broadcast <message>` placeholder, so Telegram accepts and sends it.

## [1.13.0] - 2026-09-08

### Added

- **Checker onboarding.** The console can queue checkers with `/addcheck`, and
  new checkers receive checker-specific onboarding controls on first contact.

### Changed

- **Availability timing and tools.** Prompts now start Monday at 6:00 PM;
  manual `/ask` uses prompt or reminder wording while the availability window
  is open. Prompt, reminder, and allocation remain available as typed admin
  commands but are no longer grid buttons.
- **Broadcast controls.** The admin grid now includes a broadcast button, and
  `/broadcast <message>` is documented as the direct broadcast form.

### Fixed

- **Holiday opt-outs.** Reminders and manual asks now respect holiday opt-outs.
- **Broadcast confirmation.** Direct broadcasts retain their message through
  confirmation and discard it when cancelled.

## [1.12.4] - 2026-09-08

### Added

- **Exact outbound-message audit time.** New prompt, reminder, checklist, and
  attendance message records retain a non-key Singapore-time `sent_at` value
  alongside their existing daily deduplication entry.

## [1.12.3] - 2026-09-08

### Fixed

- **Unhold works while messages are held.** `unhold` now immediately reopens
  the message gate before replying, instead of trying to send a confirmation
  that the hold gate then dropped.

## [1.12.2] - 2026-09-07

### Fixed

- **One backup allocation per bundle.** A member with backup picks on both
  bundle weekends now receives one backup allocation total; restarting the bot
  also reconciles an existing duplicate down to the earlier allocation.
- **Preserved dismissed picker messages.** Starting another command now removes
  the prior picker's buttons without replacing its text with a closure message.

### Changed

- **Profile-first member status.** `my-status` now presents saved information
  before the availability, allocation, and attendance status.

## [1.12.1] - 2026-09-07

### Fixed

- **Global allocation visibility.** `all-status` continues to show checker
  allocations; only `group-status` filters allocation entries to its group.

## [1.12.0] - 2026-09-07

### Added

- **Group admin views.** Admins can now use `group-status` and `group-users`
  to see only their own group's responses, allocations, and member details.
- **Console profile directory.** The console's `full-info` view lists every
  user's saved profile information without attendance statistics.

### Changed

- **Clearer status views.** The admin grid now labels global views as
  `all-status` and `all-users`; status and allocation lists use a member's
  preferred name with their handle when available.
- **More useful member status.** `my-status` now shows the saved full name,
  preferred name, school email, and matric number; it names both bundle dates,
  uses concrete dates for selected slots, and distinguishes no response from
  dates explicitly marked unavailable.

## [1.11.3] - 2026-09-07

### Fixed

- **Unfinished controls close when starting another command.** A valid command
  now dismisses the prior availability picker or input prompt instead of
  leaving it active-looking, and command labels are no longer saved as wizard
  answers.

## [1.11.2] - 2026-09-07

### Fixed

- Re-pick delivery tests now use a fixed clock instead of depending on the
  current date.

## [1.11.1] - 2026-09-07

### Fixed

- **Working command labels in prompts.** Availability prompts now say
  `re-pick`, and cancellation prompts say to tap Cancel, rather than exposing
  obsolete slash commands that do not respond.

## [1.11.0] - 2026-08-18

### Added

- **`/resetgrid`** — returns the console to its own grid after previewing
  another role's grid (previously mentioned in the /grid hint but missing).

### Changed

- **`/grid` preview now includes the check grid.** The console can cycle
  console → admin → check → member to see what each role's buttons look like.
- **The console can run `/check-status`** while previewing the check grid, so
  the checker's output is actually testable from the console.
- **`/status` shows the full allocation table** for both weekends of the
  current bundle (per-session member lists, same format as the check tier's
  report) — admins no longer need the console app to see who is on what
  session.

## [1.10.4] - 2026-08-18

### Fixed

- **Allocation no longer lost to a restart.** The dynamic allocation run is
  armed as a one-shot timer at the next sharp hour after an availability
  change — a restart in between dropped it silently, leaving re-picked
  members unallocated until their next change. The scheduler now re-optimizes
  the open weekends on every tick (startup + 12h safety net), so a pending
  allocation always lands.

## [1.10.3] - 2026-08-17

### Added

- **Add a checker directly.** The console's "Add check" registers (or queues
  for first contact) a user straight into the check tier — no more
  add-member-then-convert. The admin API's add-user endpoint accepts an
  optional tier, and queued users keep their tier until auto-registration.

## [1.10.2] - 2026-08-17

### Changed

- **No more duplicated instructions.** The picker mechanics (tap once =
  backup 🟢, twice = booked 🔒, every 🔒 allocated plus one 🟢) now live in
  one place — the hint shown under every picker — instead of being repeated
  in the prompt and reminder texts. The prompts now carry only context
  (greeting, not-available, contact).

## [1.10.1] - 2026-08-17

### Changed

- **Clearer availability instructions.** The picker, prompts and reminder now
  spell out what each tap means — tap once = backup 🟢, tap twice = booked
  🔒 — and the allocation outcome: every session you book 🔒 is allocated to
  you (one per time slot), plus one of your 🟢 backups. The confirmation and
  status list label the 🔒/🟢 symbols the same way.

## [1.10.0] - 2026-08-17

### Added

- **Per-slot commitment.** Each session in the availability picker now
  toggles through three states: tap once to offer it (you can attend if
  needed), tap twice to book it (you want to attend), tap again to unselect.
  Booked sessions are allocated first — every one of them, one per time slot
  (a member can never be in two places at once) — then each member is
  allocated to one of their offered sessions. There are no capacity limits:
  anyone who wants a session gets it.
- **Friday-evening allocation list for checkers.** Every Friday at 9 PM the
  full allocation for the coming weekend is pushed to the check tier — a
  final confirmation list the backend sends on its own, in addition to the
  on-demand status button.

### Changed

- **The allocation message now depends on when it is sent.** Before the
  weekend's Friday deadline it says you can change your pick with re-pick;
  after the deadline it asks you to message the contact instead.
- **The availability confirmation and status list distinguish booked (🔒)
  from offered (🟢) sessions.**

## [1.9.0] - 2026-08-17

### Added

- **Monday absence alert.** Every Monday, the group admin is reminded when a
  member has not attended for 4+ consecutive weeks, and is asked to reach
  out personally (the alert explicitly says not to just use the automated
  prompt). It repeats each Monday while the streak holds and stops once the
  member attends. Holiday/break weeks neither count nor reset the streak;
  members who joined recently are only flagged once 4 weeks have passed.

### Changed

- **The /start help now matches the button grid.** Commands that have a grid
  button are listed by their button label (hold, add-user, mark-attend,
  re-pick, …) instead of the slash form; commands without a grid button keep
  their slash form. The slash commands themselves all still work.

### Removed

- **The /help command.** It was not a real help command (only a grid reset),
  and the button-grid hint pointing at it has been removed.

### Fixed

- **The profile wizard's Cancel button no longer appears mid-walk.** It
  showed up as soon as the member typed their first answer; it is now only
  offered when re-running /setinfo over already-saved profile data, where
  cancelling actually protects something.

## [1.8.9] - 2026-08-17

### Fixed

- **The profile wizard's Cancel button no longer appears mid-walk.** It
  showed up as soon as the member typed their first answer; it is now only
  offered when re-running /setinfo over already-saved profile data, where
  cancelling actually protects something.

## [1.8.8] - 2026-08-17

### Added

- **The profile wizard now also asks for the school email** — a 4th step,
  after the matric no., collected by /start and /setinfo like the rest of
  the profile.

## [1.8.7] - 2026-08-17

### Changed

- **Early birds are locked in.** A dynamic run no longer re-optimizes members
  who are already allocated — it only fills the remaining seats with
  newly-indicated members. Nobody is moved or un-allocated by a later
  indication (corrects the 1.8.6 whole-weekend re-optimization).
- **/repick revokes your allocation.** Repicking moves you out of the
  allocation pool; you are re-decided at the next sharp hour together with
  the current availability.
- **OCBC rotation is 3 sessions, counted by attendance.** A member is not
  allocated to OCBC 3 sessions in a row (corrects the 1.8.6 2-week rule).
  The streak now counts consecutive sessions attended: marking a member
  present at OCBC extends it, present at Pasir Ris resets it.

### Added

- **Profile fields.** Members are prompted (via /start, or /setinfo) for
  their full name, preferred name and matric no. — three quick steps, with a
  Cancel button once anything is saved.

### Fixed

- **/status counts responders correctly.** A member who responded to both
  weekends was counted twice ("responded 4/2"); it now counts distinct
  members.
- **/start help texts updated** to the current command set (including
  /setinfo, /allocate, /broadcast).

## [1.8.6] - 2026-08-16

### Changed

- **Allocation is now dynamic.** Every availability indication (Done or Not
  available) arms a re-optimization at the next sharp hour, over the current
  availability of both open weekends. The Friday batch allocation is
  deprecated and no longer fires.
- **The allocator re-optimizes the whole weekend each run** — the current
  best solution wins. Members whose assignment changed are re-notified;
  members dropped by a re-optimization are told their slot is gone.
- **OCBC rotation tightened to 2 weeks.** A member is no longer allocated to
  OCBC 2 weekends in a row (previously 3), unless there is no alternative.
- **Slots are balanced.** After the greedy fill, members are spread across
  the morning/afternoon sessions of each location so no slot is overstuffed
  while another sits empty.

## [1.8.5] - 2026-08-16

### Fixed

- **The availability confirmation renders as HTML and names the real
  allocation hour.** The bold "You will get allocated at ..." line is sent
  with HTML parsing (the tags were showing literally), and the hour is the
  next sharp hour after the member indicated — not a fixed evening time.
- **The allocation notice renders as HTML too** — the bold session label
  was showing as literal tags.

## [1.8.4] - 2026-08-16

### Fixed

- **The picker's Cancel button aborts the in-progress /repick** instead of
  withdrawing the saved answer: the toggles made in this session are
  discarded and the previously saved availability is kept.

## [1.8.3] - 2026-08-16

### Added

- **A Cancel button at the bottom of the availability picker** — but only
  for members who have already answered this bundle. Tapping it withdraws
  their saved availability for the still-open weekends.

### Changed

- **The availability confirmation tells members when the allocation goes
  out.** After "Thank you! Here is what you told us: ...", a bold line
  announces the sharp hour (e.g. "You will get allocated at 6:00 PM").
- **The "not available" confirmation says "by Friday"** instead of "before
  then" when pointing members to /repick.

## [1.8.2] - 2026-08-16

### Changed

- **`/users` shows attendance counts instead of the user id.** Each entry now
  lists `ocbc × n, pr × n` (sessions attended at each venue). The console
  account is listed by its current rank — admin while an admin, member when
  demoted to member — and disappears entirely once no longer a member.

### Fixed

- **The "not available" confirmation now reminds members they can change
  their mind.** The reply after marking yourself unavailable includes
  "Changed your mind? Send /repick to update before then."

## [1.8.1] - 2026-08-16

### Fixed

- **The re-pick picker stays anchored to its bundle.** Toggling a slot no
  longer re-anchors the keyboard to the clicked weekend, which had shifted
  the weekend headers (and the check marks) one week into the future.
- **The picker's date header rows are inert.** Tapping a "Sat 15 Aug"
  header is answered instantly instead of leaving a pending spinner.

## [1.8.0] - 2026-08-16

### Fixed

- **Mark attendance (`/confirm`) now lists only the current week's four
  Saturday sessions** (Sat AM/PM × OCBC/PR) instead of every session of the
  rolling window. Each button carries a status mark scoped to the admin's own
  group: blue when some of the group's members are still unmarked, green when
  all are marked, and no icon when nobody from the group is allocated. The
  member list inside a session shows only the admin's own group.
- **Mark attendance rolls over at Saturday 00:00.** Until then the previous
  Saturday's sessions can always still be marked; the header names which
  weekend is being marked.
- **Re-picking and pressing Done with nothing selected** is now treated the
  same as "Not available" instead of confirming "(none)".
- **Messages now name the group leader.** The "Questions? Message …" line in
  prompts and the allocation notice use the member's group admin instead of
  the configured contact placeholder (which read "TBD" when unset).

### Changed

- **There are no Sunday sessions.** Sessions, availability and allocation are
  Saturday-only; the availability picker labels each weekend by its date
  ("Sat 15 Aug", no arbitrary week numbers) so it is clear which week a slot
  belongs to. Stale Sunday rows from earlier versions are ignored.

## [1.7.0] - 2026-08-12

### Added

- **Rolling availability windows.** Availability is now per-weekend with a
  weekly sliding bundle (current + next weekend) instead of a fixed 2-week
  cycle with a single deadline. Each weekend locks on its own Friday 18:00
  and is allocated right after; the picker always shows the current and
  next weekend and never closes mid-week.
- **2-week quiet rule.** Members who answer a bundle (available or not
  available) are not prompted again for the next 2 weeks. Non-responders
  are re-prompted the following week for the rolled bundle.
- **3-state attendance** — present, not-participated, or unmarked — with a
  recoverable tap-cycle. A "not participated" mark dismisses the unmarked
  reminders for that member.
- **Attendance-marking reminders.** Each Sunday the bot reminds every
  group's admin about members with no attendance mark, again on Monday, and
  surfaces it in the console log so the operator can chase slow admins.
- **Sessions, availability, allocations and attendance are keyed by
  weekend** instead of by 2-week cycle; existing databases migrate
  automatically on startup.

### Changed

- **`/start`, `/status`, `/mystatus` and the picker speak in bundles and
  per-weekend lock times** instead of cycle milestones.

## [1.6.0] - 2026-08-12

### Added

- **Groups are now numeric (1, 2, …) and led by admins.** The legacy letter
  groups are migrated automatically (A→1, B→2). Every admin leads their own
  group: promoting a member to admin hands them the lowest free group number
  (so a disbanded group is reclaimed, never skipped) and they leave their
  previous group.
- **Demoting an admin dissolves their group** — all its members, including
  the demoted admin, become group-less until reassigned.
- **Auto-assign groups** (`POST /api/assign-groups`): randomly and evenly
  distributes members without a group across the admins' groups. Checkers
  and former members are never assigned; admins are never assigned.
- **Manual group change** (`POST /api/users/{id}/group`): move a member to
  another admin-led group, or remove them from their group. Blocked for
  admins — they own their group until demoted.
- **New members start with no group** and are assigned later, automatically
  or manually.

## [1.5.1] - 2026-08-12

### Fixed

- **A console who steps down as admin now shows as `console | member`**
  instead of just `console` — the member group is reported explicitly for a
  plain member (including the console), and stays hidden only while admin is
  present (admin implies member).
- **The attendance endpoint also reports each session's `day` and `slot`**
  so the console can pair the Pasir Ris and OCBC sessions of the same slot
  into a timetable.

## [1.5.0] - 2026-08-12

### Added

- **The console user can demote themselves.** The tier API no longer blocks
  the console id, so the operator can retire as a member (tier `old`, admin
  cleared) while staying the console: no weekly prompts, no allocation, and
  the user shows as `console | old`. Promoting back is a tier change away.
- **The attendance endpoint reports each session's location and weekend**
  (`location`, `weekendIndex`), so the console can split the sheet into
  Pasir Ris / OCBC and cluster it by week.

### Changed

- **`/start` for a retired console** (tier `old`) lists only the console
  commands plus a note that they will not be prompted or allocated — the
  admin and member command lists are hidden until they re-promote.

## [1.4.0] - 2026-08-12

### Added

- **Admin API now drives the whole cycle**, so the desktop console's new
  Tools screen can run the operations the admin commands could:
  `POST /api/prompt`, `/api/remind`, `/api/allocate` run the cycle op now;
  `POST /api/ask` sends the availability picker to one member;
  `POST /api/broadcast` sends a message to every member;
  `GET`/`POST /api/attendance` list sessions with allocated members and
  toggle each member's attendance.
- **User management via the API**: `POST /api/users` adds a member by
  @handle (registered now or queued for first contact),
  `POST /api/users/{id}/admin` grants or strips the admin flag without
  touching the member tier, `POST /api/users/{id}/exp` sets experience.
- **`/api/users` now reports every group** a user belongs to (`groups`),
  most significant first — the console user is reported as
  `console | admin` instead of a single collapsed tier.

### Changed

- **`/reindicate` is now `/repick`** — the command and every mention were
  renamed to match the grid button.
- **`/holiday` command removed** — holiday opt-out now happens via the
  "Skip me this holiday" button on the prompt.
- **`/start` message cleaned up**: the member section matches the grid
  (`/repick`, `/mystatus`), and no removed commands are advertised.

## [1.3.1] - 2026-08-11

### Fixed

- **Typed slash commands were being swallowed.** The message bookkeeping
  middleware short-circuited the chain for any command, so commands typed
  directly (`/addkey`, and any admin/console slash command) never reached
  their handlers. Grid buttons were unaffected (they send plain text). The
  middleware now always continues the chain, so typed commands work again.

## [1.3.0] - 2026-08-11

### Added

- **Every incoming message is now logged.** The bot records each message it
  receives (sender + text, truncated) into the log ring and journal, so the
  console's Logs tab shows what actually arrived — no more invisible command
  attempts.
- **Time-based log retention.** The log ring keeps lines for a configurable
  window (default 14 days) and prunes older ones, instead of an opaque line
  cap. The window is set from the console via `POST /api/log-retention` and
  persisted across restarts; `GET /api/state` reports the current value.

## [1.2.0] - 2026-08-11

### Added

- **The admin API now has its own identity.** The bot generates an Ed25519
  keypair on first use (persisted in the DB) and signs every API response.
  `GET /api/server-info` exposes the public key and fingerprint so the console
  app can pin it on first connect after out-of-band verification. A fake
  backend can no longer pose as the bot even if it registers the console's
  public key — every response must be signed by the pinned server identity.

## [1.1.1] - 2026-08-11

### Fixed

- Admin API would not start on a fresh database with no console keys
  registered yet, so the very first key could never authenticate. The API now
  always listens; with no keys it rejects every request.

## [1.1.0] - 2026-08-11

### Changed

- **Console app authentication is now asymmetric.** The desktop console app
  generates an Ed25519 keypair on first run, the operator registers its public
  key with the console-only `/addkey` command, and every admin-API request is
  signed (timestamp + nonce + path + body hash). Registers with `/keys`,
  revokes with `/rmkey`.
- **The calendar-sync cron token never authorizes the admin API.** The two
  credentials are now fully separate — the loopback IPC token is scoped to
  the calendar sync only. The optional admin `ADMIN_API_TOKEN` remains as a
  manual bearer fallback.

## [1.0.1] - 2026-08-11

### Fixed

- Admin API would not start without a dedicated admin token because the
  calendar-token fallback was never used. An unset token now correctly falls
  back and the API serves as intended.

## [1.0.0] - 2026-08-11

### Added

- **Admin HTTP API**: a token-authenticated HTTP server the new desktop
  console app talks to over the tailnet — list users, change a user's tier,
  set/reset the debug date, trigger a calendar sync, hold/unhold, and read
  recent logs. The token comes from the secret env file (`ADMIN_API_TOKEN`,
  falling back to the calendar IPC token); the port defaults to 8738.
- **In-memory log ring**: everything the bot logs is kept in a bounded
  buffer and served by `GET /api/logs`, so the console app can show
  copyable machine logs without touching journald.
- **`check` tier**: a non-member who only reports — their single button,
  `check-status`, prints this week's allocation (who is assigned to which
  session).
- **`old` tier**: archived former members — no buttons, no prompts, never
  allocated. Admin promotion is cleared when someone is moved to old.
- **Hold/unhold**: console-only buttons. `hold` suppresses every outgoing
  message (block & drop — nothing queues or replays) while the bot keeps
  running and the admin API stays reachable; `unhold` resumes. Persisted, so
  a restart keeps the bot held.

### Changed

- **Console buttons trimmed to hold/unhold.** Everything else the console
  used to do in Telegram (add-admin, set-date, reset-date, sync-calendar)
  now lives in the desktop console app. The commands still work when typed.
- **Admin grid drops `set-group`** — group changes move to the console app.
- **`check`/`old` users are excluded** from availability prompts, reminders,
  allocation, broadcasts, the `/ask` picker and the `/status` counts.
- `/users` now shows each member's tier.

## [0.9.0] - 2026-08-10

### Added

- **Availability timeline moved into the session week**: members are asked
  the same week the sessions happen — prompt Monday 08:00, reminder
  Thursday 18:00, deadline Friday 18:00, allocation Friday 19:00 sharp (the
  hour after the deadline). The confirmation message tells each member the
  exact allocation time (e.g. "Allocation runs at Fri 14 Aug at 7:00pm
  sharp") instead of leaving them guessing weeks ahead.
- **Sharp scheduling**: the scheduler arms a one-shot timer to the next
  milestone instead of relying only on the 12h tick, so prompts, reminders,
  deadline closure and allocation fire on their scheduled hour.
- **Smarter allocation**: experienced members are satisfied first, the
  "no OCBC 3 cycles in a row" rule is honoured, and each member is allocated
  at most one session per weekend so volunteers spread evenly across
  sessions.
- **Member status** (`/mystatus`): shows what the member indicated this
  cycle, what they are allocated to, and their attendance (total, plus
  OCBC/PR split).
- **`/adduser` wizard**: pressing the button asks for one handle, then
  shows a Confirm button before anything is added.
- **`/prompt` and `/remind` confirm first**: they show a confirmation
  dialog instead of messaging everyone immediately.
- **Holiday opt-out**: the holiday availability prompt carries a
  "Skip me this holiday" button; opting out (button or `/holiday`) stops
  further prompts and reminders for that holiday.

### Changed

- **Grid buttons**: attendance marking is now `mark-attend` (was
  `confirm`); the `allocate` and `announce` buttons are removed (allocation
  is automatic, and broadcast moves to a group chat); the member `holiday`
  button is gone — holiday prompts arrive automatically.
- **Allocation notice** no longer references a fixed Friday bail cut-off.

## [0.8.0] - 2026-08-10

### Added

- **Per-location availability picks**: the availability grid now lists each
  session with its location (e.g. `OCBC Sat AM`, `PR Sat PM`) as separate
  toggles, so members can say which location they can cover. Previously one
  toggle covered both locations of a slot. Existing slot-level picks are
  read as "both locations" (no data loss).

### Fixed

- **`/status` shows calendar context**: the sessions line now reads
  `sem1, week 5 & 6` (or `sem2`) when inside a semester, and
  `winter holiday` / `summer holiday` / `middle break` for breaks, instead
  of the raw ISO week. Prompt/reminder/deadline dates now include the
  weekday (e.g. `Mon 3 Aug`).
- **Prompt no longer chides new members**: the "we noticed you have not
  attended the past 2 weeks" variant is only used when the member joined
  more than 2 weeks ago AND the semester has been running for 2+ weeks.
  Fresh members and holiday-period cycles get the regular prompt.

## [0.7.1] - 2026-08-10

### Fixed

- **`/start` reply failing with HTTP 400 for the console**: the console
  section mentioned `/sync-calendar <yaml>`, and the literal angle brackets
  were parsed as an HTML tag, so Telegram rejected the whole reply (grid
  included) and nothing appeared on screen. The placeholder now uses square
  brackets (`[yaml]`), matching the older `<telegram_id>` fix.

## [0.7.0] - 2026-08-10

### Changed

- **`/start` list trimmed to current commands**: removed the retired
  `/holidayset` and `/holidayclear` lines; added the console's
  `/sync-calendar` to the console section and its grid.
- **More interactive command responses**: the picker/wizard pattern from
  `ask`/`announce` now covers the remaining argument-taking commands.
  - `add-user` / `add-admin` → picker of users who have contacted the bot
    but aren't registered yet (paginated, tap to add).
  - `set-exp` / `set-group` → pick the value first (experienced/newbie,
    A/B), then pick the member.
  - `set-date` → asks you to send the date as the next message (with a
    Cancel button) instead of demanding it inline.
  - `sync-calendar` → asks you to paste the calendar YAML as the next
    message (with a Cancel button).

## [0.6.0] - 2026-08-10

### Added

- **Academic-calendar integration**: the bot ingests the NTU academic
  calendar YAML (from the `parse-ntu-calander` tool) and derives break
  weeks automatically — recess weeks become mid-term breaks, the S1→S2 gap
  becomes the winter break, and post-semester weeks become the summer break.
- **Calendar IPC endpoint**: the bot exposes a token-authenticated loopback
  TCP listener; a cron script pushes the year's calendar YAML into the
  running process without a restart.
- **`calendar-sync.sh`**: yearly (Aug 1) side-script that fetches the
  calendar YAML from the parse repo and pushes it via IPC; fails silently
  if the year isn't published yet.
- **`/sync-calendar`** (console): manually apply a calendar YAML.

### Removed

- Manual admin holiday commands (`/holidayset`, `/holidayclear` and their
  grid buttons) — breaks now come from the academic calendar.

## [0.5.0] - 2026-08-10

### Added

- **Interactive command responses**: commands that need arguments now show
  inline buttons instead of a dead-end "Usage:" message.
  - `ask` → paginated member picker (6 per page, ⬅➡ paging) → tap a member
    to send them the availability picker.
  - `announce` (broadcast) → asks you to type the message, then shows a
    [Send] [Cancel] confirmation before sending to all members.
  - Reusable picker API (`Pickers`): paginated member picker + confirm
    dialogs, with a 10-minute wizard timeout.

### Fixed

- **Grid buttons now actually run their commands**: the text middleware
  previously consumed every message before the button-press handlers could
  run — pressing a grid button did nothing. Handlers now continue the
  middleware chain.
- **Admin inline callbacks (confirm, setexp, setgroup) now work**: the
  member callback handler was consuming all callbacks first.

## [0.4.1] - 2026-08-10

### Changed

- **Grid button labels never wrap**: every word in a button label is at most
  8 characters (Telegram folds longer words). Long commands are split into
  two short words (e.g. `set-holiday`, `clear-holiday`, `add-admin`,
  `re-pick`).

## [0.4.0] - 2026-08-10

### Changed

- **Command grid buttons show no leading slash** (e.g. `status` not
  `/status`); pressing a button still runs the command.
- **Grid buttons are color-coded by tier**: green = member commands, blue =
  admin, red = console. A member sees only green; an admin sees blue +
  green; the console sees all three.

## [0.3.2] - 2026-08-10

### Fixed

- **`/start` greeting failing with HTTP 400**: the help text used literal
  angle brackets (`<telegram_id>`, `<YYYY-MM-DD>`) inside an HTML-parsed
  message; Telegram rejected them as malformed tags and the whole reply
  (including the command grid) never sent. Placeholders now use square
  brackets.
- **Availability timestamps stored as UTC instead of UTC+8**: the member's
  pick was written with UTC wall-clock components labeled as local time.
- **Attendance recency ignored the debug clock**: `/setdate` now also drives
  the "attended in the past N days" prompt selection.
- **Week/cycle math pinned to UTC+8** (Singapore): all week and availability
  calculations consistently use the configured offset (default 8); tests
  cover the UTC→Singapore day boundary.

## [0.3.1] - 2026-08-10

### Fixed

- **Console auto-registers on first `/start`**: the console (configured via
  `CONSOLE_ID`) is registered as an admin member on first `/start`, so the
  console grid appears immediately instead of `/start` staying silent.

## [0.3.0] - 2026-08-10

### Added

- **Reply-keyboard command grids**: a persistent button grid above the
  message bar, one per role and strictly nested (member ⊂ admin ⊂ console).
  Each user sees the grid of their highest role; the grids never merge.
- **`/grid`** (console): cycle through the console/admin/member grids to
  preview what each role sees; `/help` returns to the console's own grid.
- **`/help`**: re-sends the user's command grid.

## [0.2.1] - 2026-08-10

### Fixed

- **Graceful shutdown on SIGTERM/SIGINT**: the bot now stops the update
  fetcher instead of hanging, so `systemctl restart` and `sdsc.sh update`
  complete cleanly instead of waiting out the systemd stop timeout.

## [0.2.0] - 2026-08-10

### Added

- **Console role**: the first user (configured via `CONSOLE_ID` in the secret
  env file) has admin rights + debug rights, but is not an admin per se and
  can step down from admin later.
- **Gated `/start`**: a user must first be added by an admin before `/start`
  responds. Until then the bot stays silent (no reply, no traffic). Once
  added, `/start` shows the user's own usable command list, filtered by role.
- **`/adduser @handle`** (admin): add a member by handle, persisted to the DB.
  No message-first requirement — a not-yet-seen handle is queued and the user
  is auto-registered the first time they contact the bot.
- **`/addadmin @handle`** (console): promote a user to admin (also queued and
  auto-promoted on first contact if not yet seen).
- **`/demote`** (console): the console can step down from admin; admins cannot
  remove each other.
- **Debug clock** (console): `/setdate YYYY-MM-DD [HH:MM]` temporarily
  overrides "now" to test prompt/reminder/allocation timing; `/resetdate`
  clears it.
- **Same-day message dedupe**: a given message kind is never sent to the same
  user twice in one local day (prompt, reminder, allocation).
- **Scheduler tick reduced** from 5 minutes to 12 hours.
- **CI/CD**: GitHub Actions lint/test/build on every push, and a release
  workflow that builds the bundle and publishes it as a GitHub Release when
  a `v*` tag is pushed. The VM pulls builds via `./sdsc.sh update`.

### Changed

- **Member messages rewritten** in plain, human-readable English (prompt,
  reminder, allocation, holiday variants, confirmations).
- **Console id** no longer hard-coded — read from `CONSOLE_ID` env (secret
  file, never in the repo); `ADMIN_IDS` env removed.
- **One-command deploy** via `deploy.sh` (build → bundle → copy to the
  production VM → extract + restart).
- **README slimmed** to a minimal description.

### Removed

- Public self-registration flow: members can only exist after an admin's
  `/adduser`.
- `ADMIN_IDS` environment variable (admin promotion is now `/addadmin`).
- Identifying information (handles, org names) from code, README, and git
  history.

## [0.1.0] - 2026-08-08

### Added

- Initial SDSC volunteer-scheduling bot with two-week availability prompts,
  session allocation, admin attendance marking, and SQLite-backed state.
