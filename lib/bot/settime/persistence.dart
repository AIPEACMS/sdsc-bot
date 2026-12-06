part of '../settime.dart';

extension SetTimePersistence on SetTime {
  /// Stores the template and rebuilds every open weekend. Temporary changes
  /// preserve availability and allocations for sessions that remain.
  Future<void> _apply(Context ctx, int userId, _Draft draft) async {
    final now = config.toLocal(Config.nowUtc());
    final w = scheduleRuntime.window(now);
    final rows = draft.afterRows;
    if (rows == null || (rows.isEmpty && !_clearsWeek(draft, rows))) {
      await ctx.editMessageText(
        '⚠️ Nothing was saved — the activity list is unchanged.',
        replyMarkup: null,
      );
      return;
    }

    final removedAllocations = _allocationsAffected(draft, rows);
    final affected = <int>{};
    if (draft.scope == _SetTimeScope.temporary) {
      final sat = draft.targetSaturday!;
      final isCurrentWindowWeek = sat == w.sat0 || sat == w.sat1;
      if (draft.action != _SetTimeAction.remove && !isCurrentWindowWeek) {
        await ctx.editMessageText(
          '⚠️ That date is outside the current two-week window. '
          'The activity list is unchanged.',
          replyMarkup: null,
        );
        return;
      }
      final deadline = RollingWindow.fromSat0(
        sat,
        schedule: scheduleRuntime.schedule,
      ).deadlineFor(sat);
      final locked = !now.isBefore(deadline);
      if (locked) {
        await ctx.editMessageText(
          '⚠️ That week is already locked. The activity list is unchanged.',
          replyMarkup: null,
        );
        return;
      }
      // A cleared week that opens the current group has nobody left to pick:
      // do not collect affected members, so no "pick again" prompt goes out.
      // Allocation-removal notices are unaffected.
      final clearsFirstWeek = rows.isEmpty && sat == w.sat0;
      if (!clearsFirstWeek) {
        for (final a in repo.availabilityForWeekend(sat)) {
          if (a.available) affected.add(a.userId);
        }
      }
      repo.replaceScheduleOverride(
        sat,
        rows,
        tzOffsetHours: config.timezoneOffsetHours,
      );
    } else {
      repo.replaceScheduleTemplate(rows);
      for (final sat in [w.sat0, w.sat1]) {
        if (w.locked(sat, now)) continue;
        for (final a in repo.availabilityForWeekend(sat)) {
          if (a.available) affected.add(a.userId);
        }
        repo.clearScheduleOverride(sat);
        repo.clearWeekendAvailabilityAndAllocations(sat);
        repo.setWeekendAllocated(sat, false);
        repo.replaceSessionsForWeekend(
          sat,
          rows,
          tzOffsetHours: config.timezoneOffsetHours,
        );
      }
    }

    final scheduleChangeEnabled = repo.activeOutreachEnabled('schedule-change');
    var removalNotified = 0;
    var removalFailures = 0;
    if (scheduleChangeEnabled) {
      final byUser = <int, List<Session>>{};
      for (final (user, session) in removedAllocations) {
        byUser.putIfAbsent(user.id, () => []).add(session);
      }
      for (final entry in byUser.entries) {
        try {
          await bot.api.sendMessage(
            ChatID(entry.key),
            AllocationRemovalNotice.message(
              entry.value.map(
                (session) =>
                    AllocationRemovalNotice.escape(_sessionName(session)),
              ),
            ),
            parseMode: ParseMode.html,
          );
          removalNotified++;
        } catch (e) {
          removalFailures++;
          LogRing.log(
            'settime removal notice failed for user ${entry.key}: $e',
          );
        }
      }
    }
    for (final uid in affected) {
      final user = repo.findUser(uid);
      if (user == null) continue;
      state.forgetAvailability(uid);
      state.availabilityMessages.remove(uid);
      if (!scheduleChangeEnabled) continue;
      try {
        await service.showAvailability(
          user,
          w,
          '🗓 <b>The activity sessions have been updated.</b>\n'
          'Please pick your availability again.',
        );
      } catch (e) {
        LogRing.log('settime availability re-prompt failed for user $uid: $e');
      }
    }

    LogRing.log(
      'settime: ${draft.scope.name} ${draft.action.name} '
      '(${rows.length} rows); '
      '${scheduleChangeEnabled ? affected.length : 0} members re-prompted'
      '; $removalNotified removal notices, $removalFailures failures'
      '${scheduleChangeEnabled ? '' : '; suppressed ${affected.length} re-prompts (route disabled)'}',
    );
    await ctx.editMessageText(
      '✅ <b>Saved.</b> The activity list is updated'
      '${affected.isEmpty
          ? '.'
          : scheduleChangeEnabled
          ? ' — ${affected.length} member(s) asked to pick again.'
          : ' — re-prompts are disabled.'}',
      parseMode: ParseMode.html,
      replyMarkup: null,
    );
  }

  DateTime _saturdayOf(DateTime date) => DateTime(
    date.year,
    date.month,
    date.day,
  ).subtract(Duration(days: (date.weekday + 1) % 7));

  String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  String _html(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}
