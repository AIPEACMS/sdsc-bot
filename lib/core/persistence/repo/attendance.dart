part of '../../repo.dart';

extension RepoAttendance on Repo {
  /// Per-weekend allocation flags (in settings) so a weekend is allocated
  /// exactly once even if the scheduler ticks repeatedly.
  bool weekendAllocated(DateTime sat) =>
      getSetting('alloc_${_dayKey(sat)}') == '1';

  void markWeekendAllocated(DateTime sat) =>
      setSetting('alloc_${_dayKey(sat)}', '1');

  /// Clears the allocated flag so the dynamic allocator may run again (used
  /// when the schedule changes for an open weekend).
  void setWeekendAllocated(DateTime sat, bool value) =>
      setSetting('alloc_${_dayKey(sat)}', value ? '1' : '0');

  // -------------------------------------------------------------- attendance

  /// Sets an explicit mark: `attended = true` for present, `false` for not
  /// participated. Recoverable: [clearAttendance] removes the mark.
  void setAttendanceState(int userId, int sessionId, {required bool attended}) {
    final tx = raw;
    tx.execute('BEGIN IMMEDIATE');
    try {
      tx.execute(
        '''
INSERT INTO attendance (user_id, session_id, attended)
VALUES (?, ?, ?)
ON CONFLICT(user_id, session_id) DO UPDATE SET
  attended = excluded.attended,
  confirmed_at = CURRENT_TIMESTAMP
''',
        [userId, sessionId, attended ? 1 : 0],
      );
      tx.execute('COMMIT');
    } catch (_) {
      tx.execute('ROLLBACK');
      rethrow;
    }
  }

  void clearAttendance(int userId, int sessionId) {
    final tx = raw;
    tx.execute('BEGIN IMMEDIATE');
    try {
      tx.execute(
        'DELETE FROM attendance WHERE user_id = ? AND session_id = ?',
        [userId, sessionId],
      );
      tx.execute('COMMIT');
    } catch (_) {
      tx.execute('ROLLBACK');
      rethrow;
    }
  }

  /// The leader of [groupId] (the admin owning that group), or null.
  User? groupAdmin(String groupId) {
    if (groupId.isEmpty) return null;
    final rows = raw.select(
      'SELECT * FROM users WHERE group_id = ? AND '
      '(is_admin = 1 OR is_global_admin = 1) LIMIT 1',
      [groupId],
    );
    return rows.isEmpty ? null : User.fromRow(rows.first);
  }

  bool hasAttendedInPastDays(int userId, int days) {
    // Recency uses the persisted local calendar date, not when the mark was
    // recorded, so manual corrections and session marks share one predicate.
    final last = findUser(userId)?.lastAttendedDate;
    if (last == null) return false;
    final localNow = Config.nowUtc().add(const Duration(hours: 8));
    final since = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
    ).subtract(Duration(days: days));
    return !last.isBefore(since);
  }

  DateTime? lastAttendedDate(int userId) {
    final manual = findUser(userId)?.lastAttendedDate;
    if (manual != null) return manual;
    final rows = raw.select(
      '''
SELECT MAX(s.start_at) AS last_attended
FROM attendance a
JOIN sessions s ON s.id = a.session_id
WHERE a.user_id = ? AND a.attended = 1
''',
      [userId],
    );
    final value = rows.first['last_attended'] as String?;
    return value == null ? null : DateTime.parse(value);
  }

  /// The number of consecutive session weekends up to [latestSat] in which
  /// [userId] had no positive attendance, counting backward from [latestSat].
  /// An attended weekend resets the streak; cleared, holiday and exam weeks
  /// neither count nor reset; weekends before the member registered do not
  /// count.
  int consecutiveAbsentWeeks(int userId, DateTime latestSat) {
    final weekends = raw
        .select(
          'SELECT DISTINCT weekend_start FROM sessions '
          'WHERE weekend_start <= ? ORDER BY weekend_start DESC',
          [_dayKey(latestSat)],
        )
        .map((r) => DateTime.parse(r['weekend_start'] as String))
        .toList();
    if (weekends.isEmpty) return 0;

    final attended = raw
        .select(
          'SELECT DISTINCT s.weekend_start FROM attendance a '
          'JOIN sessions s ON s.id = a.session_id '
          'WHERE a.user_id = ? AND a.attended = 1',
          [userId],
        )
        .map((r) => r['weekend_start'] as String)
        .toSet();
    final lastAttended = findUser(userId)?.lastAttendedDate;
    if (lastAttended != null) {
      final day = DateTime(
        lastAttended.year,
        lastAttended.month,
        lastAttended.day,
      );
      final saturday = day.subtract(Duration(days: (day.weekday + 1) % 7));
      attended.add(_dayKey(saturday));
    }

    final registeredAt = findUser(userId)?.registeredAt;

    var streak = 0;
    for (final sat in weekends) {
      // A week the member had no chance to attend (before they joined).
      if (registeredAt != null && !sat.isAfter(registeredAt)) break;
      // Attended → the streak ends here.
      if (attended.contains(_dayKey(sat))) break;
      // A cleared weekend had no sessions to attend: neither count nor reset.
      if (getSetting('schedule_override_empty_${_dayKey(sat)}') == '1') {
        continue;
      }
      // Holiday and exam weeks neither count nor reset the streak.
      if (holidayOn(sat) != null || examWeekOn(sat)) continue;
      streak++;
    }
    return streak;
  }

  /// Applies a persistent correction after rechecking role and scope under
  /// the same write transaction as the balance/date update. The explicit
  /// manual date is a baseline; a later actual session date takes precedence.
  bool applyManualAttendance(
    int adminId,
    int targetId,
    int delta, {
    required bool allMembers,
    String? lastAttendedDate,
  }) {
    final tx = raw;
    tx.execute('BEGIN IMMEDIATE');
    try {
      final admin = findUser(adminId);
      final target = findUser(targetId);
      final permitted =
          admin != null &&
          target != null &&
          (allMembers
              ? admin.isGlobalAdmin
              : (admin.isAdmin || admin.isGlobalAdmin) &&
                    admin.group.isNotEmpty &&
                    target.group == admin.group) &&
          target.memberTier == MemberTier.member;
      if (!permitted || (!allMembers && delta < 0)) {
        tx.execute('ROLLBACK');
        return false;
      }
      tx.execute(
        'UPDATE users SET attendance_balance = attendance_balance + ?, '
        'manual_last_attended_date = COALESCE(?, manual_last_attended_date), '
        'last_attended_date = NULLIF(MAX('
        'COALESCE(?, manual_last_attended_date, \'\'), '
        'COALESCE((SELECT MAX(substr(s.start_at, 1, 10)) '
        'FROM attendance a JOIN sessions s ON s.id = a.session_id '
        'WHERE a.user_id = users.id AND a.attended = 1), \'\')), \'\') '
        'WHERE id = ?',
        [delta, lastAttendedDate, lastAttendedDate, targetId],
      );
      tx.execute('COMMIT');
      return true;
    } catch (_) {
      tx.execute('ROLLBACK');
      rethrow;
    }
  }

  List<Attendance> attendanceForSession(int sessionId) {
    final rows = raw.select('SELECT * FROM attendance WHERE session_id = ?', [
      sessionId,
    ]);
    return rows
        .map(
          (r) => Attendance(
            userId: r['user_id'] as int,
            sessionId: sessionId,
            attended: (r['attended'] as int) == 1,
            confirmedAt: DateTime.parse(r['confirmed_at'] as String),
          ),
        )
        .toList();
  }

  // ---------------------------------------------------------------- holidays

  void addHoliday(DateTime weekMonday, HolidayKind kind) {
    raw.execute(
      'INSERT OR REPLACE INTO holidays (week_start, kind) VALUES (?, ?)',
      [_fmt(weekMonday), kind.name],
    );
  }

  void removeHoliday(DateTime weekMonday) {
    raw.execute('DELETE FROM holidays WHERE week_start = ?', [
      _fmt(weekMonday),
    ]);
  }

  List<Holiday> allHolidays() => raw
      .select('SELECT * FROM holidays ORDER BY week_start')
      .map(Holiday.fromRow)
      .toList();

  /// Returns the contiguous holiday period containing [target].
  List<Holiday> holidayPeriod(Holiday target) {
    final sameKind =
        allHolidays().where((holiday) => holiday.kind == target.kind).toList()
          ..sort((a, b) => a.weekStart.compareTo(b.weekStart));
    final index = sameKind.indexWhere(
      (holiday) => holiday.weekStart == target.weekStart,
    );
    if (index < 0) return [target];
    var first = index;
    var last = index;
    while (first > 0 &&
        sameKind[first].weekStart.difference(sameKind[first - 1].weekStart) ==
            const Duration(days: 7)) {
      first--;
    }
    while (last + 1 < sameKind.length &&
        sameKind[last + 1].weekStart.difference(sameKind[last].weekStart) ==
            const Duration(days: 7)) {
      last++;
    }
    return sameKind.sublist(first, last + 1);
  }

  /// Returns the holiday covering the given date, if any.
  Holiday? holidayOn(DateTime date) {
    final monday = WeekMath.mondayOf(date);
    final rows = raw.select('SELECT * FROM holidays WHERE week_start = ?', [
      _fmt(monday),
    ]);
    return rows.isEmpty ? null : Holiday.fromRow(rows.first);
  }

  // -------------------------------------------------------- holiday optouts

  /// Marks [user] as "don't bother me this holiday" for the week starting
  /// [weekMonday].
  void setHolidayOptout(int userId, DateTime weekMonday) {
    raw.execute(
      'INSERT OR REPLACE INTO holiday_optouts (user_id, week_start) '
      'VALUES (?, ?)',
      [userId, _fmt(weekMonday)],
    );
  }

  bool hasHolidayOptout(int userId, DateTime weekMonday) {
    final rows = raw.select(
      'SELECT 1 FROM holiday_optouts WHERE user_id = ? AND week_start = ?',
      [userId, _fmt(weekMonday)],
    );
    return rows.isNotEmpty;
  }

  // ------------------------------------------------------------- attendance

  /// Total positive attendance of [userId], split by location key.
  ({int total, Map<String, int> byLocation}) attendanceStats(int userId) {
    final rows = raw.select(
      '''
SELECT COUNT(*) AS n, s.location AS location
FROM attendance a
JOIN sessions s ON s.id = a.session_id
WHERE a.user_id = ? AND a.attended = 1
GROUP BY s.location
''',
      [userId],
    );
    var total = 0;
    final byLocation = <String, int>{};
    for (final r in rows) {
      final n = (r['n'] as int?) ?? 0;
      total += n;
      byLocation[r['location'] as String] = n;
    }
    return (total: total, byLocation: byLocation);
  }

  // ------------------------------------------------------------ calendar

  /// Stores the raw calendar YAML for [academicYear]. The parsed weeks drive
  /// the derived holidays below; the YAML is kept so a re-sync is idempotent.
  void saveCalendarYaml(String academicYear, String yaml) {
    raw.execute(
      '''
INSERT INTO calendar_years (academic_year, yaml, updated_at)
VALUES (?, ?, ?)
ON CONFLICT(academic_year) DO UPDATE SET
  yaml = excluded.yaml,
  updated_at = excluded.updated_at
''',
      [academicYear, yaml, _fmt(Config.nowUtc())],
    );
    _calendarCacheLoaded = false;
  }

  /// Deletes all holiday rows derived from calendars (week_start >= [from]).
  void clearDerivedHolidays(DateTime from) {
    raw.execute('DELETE FROM holidays WHERE week_start >= ?', [_fmt(from)]);
  }

  /// The most recently synced calendar year, parsed; null when none is stored
  /// or the stored YAML fails to parse.
  CalendarYear? latestCalendarYear() {
    final rows = raw.select(
      'SELECT yaml FROM calendar_years ORDER BY updated_at DESC LIMIT 1',
    );
    if (rows.isEmpty) return null;
    try {
      return CalendarYear.fromYaml(rows.first['yaml'] as String);
    } catch (_) {
      return null;
    }
  }

  /// [latestCalendarYear] parsed once and reused by the absence loop; cleared
  /// whenever [saveCalendarYaml] stores a new calendar.
  CalendarYear? _cachedCalendar() {
    if (!_calendarCacheLoaded) {
      _calendarCache = latestCalendarYear();
      _calendarCacheLoaded = true;
    }
    return _calendarCache;
  }

  /// True when [date] falls inside a calendar week typed `exam`.
  bool examWeekOn(DateTime date) {
    final year = _cachedCalendar();
    if (year == null) return false;
    final day = DateTime(date.year, date.month, date.day);
    for (final semester in year.semesters) {
      for (final week in semester.weeks) {
        if (week.type == 'exam' &&
            !day.isBefore(week.start) &&
            !day.isAfter(week.end)) {
          return true;
        }
      }
    }
    return false;
  }
}
