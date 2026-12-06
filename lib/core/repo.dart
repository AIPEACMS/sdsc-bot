import 'dart:convert';

import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'calendar.dart';
import 'config.dart';
import 'db.dart';
import 'models.dart';
import 'week.dart';

part 'persistence/repo/users.dart';
part 'persistence/repo/settings.dart';
part 'persistence/repo/locations.dart';
part 'persistence/repo/sessions.dart';
part 'persistence/repo/availability.dart';
part 'persistence/repo/attendance.dart';
part 'persistence/repo/attendance_corrections.dart';
part 'persistence/repo/holidays.dart';
part 'persistence/repo/groups.dart';
part 'persistence/repo/console_keys.dart';
part 'persistence/repo/pending_users.dart';
part 'persistence/repo/session_reminders.dart';

/// A registered Ed25519 public key that the desktop console app uses to sign
/// admin API requests. The value is the base64 of the raw 32-byte key.
class ConsoleKey {
  final String pubkey;
  final String name;
  final String createdAt;
  final int? actorUserId;
  const ConsoleKey({
    required this.pubkey,
    required this.name,
    required this.createdAt,
    this.actorUserId,
  });
}

class PendingUser {
  final String username;
  final PendingRole role;

  const PendingUser({required this.username, required this.role});
}

enum AttendanceCorrectionApplyResult { applied, stale, expired, forbidden }

enum GlobalAdminResult { success, noSuchUser, alreadyExists, outMember }

enum UserRemovalFailure { none, notFound, protectedAdmin }

/// The result of an all-or-nothing handle removal operation.
class UserRemovalResult {
  final UserRemovalFailure failure;
  final String? failedHandle;
  final List<String> removedHandles;

  const UserRemovalResult.success(this.removedHandles)
    : failure = UserRemovalFailure.none,
      failedHandle = null;

  const UserRemovalResult.failure(this.failure, this.failedHandle)
    : removedHandles = const [];

  bool get succeeded => failure == UserRemovalFailure.none;
}

/// Data access layer over SQLite. All dates are stored as ISO-8601 strings in
/// the bot's local timezone (UTC+8).

class _RepoBase {
  _RepoBase(this._db);

  final Database _db;
}

class Repo extends _RepoBase {
  static const activeOutreachRouteKeys = defaultActiveOutreachRouteKeys;
  final Set<void Function()> _sessionReminderWorkListeners = {};

  /// Parsed latest calendar, cached so the absence loop does not reparse YAML.
  CalendarYear? _calendarCache;
  bool _calendarCacheLoaded = false;

  Repo(super.db);

  void addSessionReminderWorkListener(void Function() listener) =>
      _sessionReminderWorkListeners.add(listener);

  void removeSessionReminderWorkListener(void Function() listener) =>
      _sessionReminderWorkListeners.remove(listener);

  void notifySessionReminderWorkChanged() {
    for (final listener in List<void Function()>.of(
      _sessionReminderWorkListeners,
    )) {
      listener();
    }
  }
}
