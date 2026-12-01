import '../../../core/models/course.dart';
import '../../../core/models/notification_item.dart';
import '../../../core/models/schedule_period.dart';
import '../../../state/app_state.dart';
import '../../../state/auth_notifier.dart';

/// Typed view model everything on the dashboard renders from.
///
/// The dashboard never reads `AppState.currentUser`: that mock profile is keyed
/// off a legacy role field and does not match the logged-in IAM user. Every
/// value here resolves through [AuthNotifier] (and, for demo-only domains, an
/// explicit adapter over `AppState`) so a profile refresh or tenant switch
/// updates the screen without rebuilding the provider state.
class DashboardDataProvider {
  const DashboardDataProvider._({
    this.name,
    this.roleLabel,
    this.schoolName,
    this.tenantName,
    this.activeTerm,
    this.roles = const <String>[],
    this.scopes = const <String>[],
    this.courses = const <Course>[],
    this.notifications = const <NotificationItem>[],
    this.unreadNotifs = 0,
    this.unreadMessages = 0,
    this.attendanceRate,
    this.schedule = const <SchedulePeriod>[],
  });

  /// Null when the auth layer has no profile, e.g. before a login resolves.
  final String? name;
  final String? roleLabel;
  final String? schoolName;
  final String? tenantName;
  final String? activeTerm;
  final List<String> roles;
  final List<String> scopes;

  /// Lesson content. Populated by the demo adapter, never by `currentUser`.
  final List<Course> courses;

  /// Activity feed. Populated by the demo adapter.
  final List<NotificationItem> notifications;

  final int unreadNotifs;
  final int unreadMessages;

  /// Attendance card input; only learner-facing cards read this.
  final double? attendanceRate;

  /// Today's periods, from the demo adapter.
  final List<SchedulePeriod> schedule;

  /// Display name with a safe fallback so a widget never renders "null".
  String get displayName =>
      (name == null || name!.isEmpty) ? 'Ilmiya User' : name!;

  String? get firstName {
    final current = name;
    if (current == null || current.isEmpty) return null;
    return current.split(' ').first;
  }

  /// Maps the IAM profile onto the view model. No demo values are invented
  /// here: any field without a source is left null so the card can show a
  /// placeholder rather than a fabricated number.
  static DashboardDataProvider fromAuth(
    AuthNotifier auth, {
    List<Course> courses = const <Course>[],
    List<NotificationItem> notifications = const <NotificationItem>[],
    int unreadNotifs = 0,
    int unreadMessages = 0,
    double? attendanceRate,
    String? activeTerm,
  }) {
    final profile = auth.user;
    final role = auth.roles.isEmpty ? null : auth.roles.first;

    return DashboardDataProvider._(
      name: profile?.fullName,
      roleLabel: role,
      schoolName: auth.schoolName,
      tenantName: auth.tenantName,
      activeTerm: activeTerm,
      roles: List<String>.from(auth.roles),
      scopes: List<String>.from(auth.scopes),
      courses: courses,
      notifications: notifications,
      unreadNotifs: unreadNotifs,
      unreadMessages: unreadMessages,
      attendanceRate: attendanceRate,
      schedule: const <SchedulePeriod>[],
    );
  }

  /// Replaces the schedule list without touching the rest of the view model.
  DashboardDataProvider withSchedule(List<SchedulePeriod> periods) {
    return DashboardDataProvider._(
      name: name,
      roleLabel: roleLabel,
      schoolName: schoolName,
      tenantName: tenantName,
      activeTerm: activeTerm,
      roles: roles,
      scopes: scopes,
      courses: courses,
      notifications: notifications,
      unreadNotifs: unreadNotifs,
      unreadMessages: unreadMessages,
      attendanceRate: attendanceRate,
      schedule: periods,
    );
  }

  /// A demo adapter bound to `AppState`. Used for lesson content, the activity
  /// feed, the schedule, and attendance while those domains have no service
  /// layer. It reads `AppState` lists only — never `currentUser`.
  factory DashboardDataProvider.demo(
    AuthNotifier auth,
    AppState appState, {
    String? activeTerm,
  }) {
    return DashboardDataProvider.fromAuth(
      auth,
      courses: appState.courses,
      notifications: appState.notifications,
      unreadNotifs: appState.unreadNotifsCount,
      unreadMessages: appState.unreadMessagesCount,
      attendanceRate: appState.schedule.isEmpty ? null : 100.0,
      activeTerm: activeTerm,
    ).withSchedule(appState.schedule);
  }

  static const DashboardDataProvider placeholder = DashboardDataProvider._(
    name: 'Ilmiya User',
    roleLabel: 'USER',
    schoolName: 'Ilmiya Academy',
    tenantName: 'Yayasan Pendidikan Ilmiya',
  );
}

/// Shared formatting for card bodies.
class DashboardValueFormatter {
  const DashboardValueFormatter._();

  static String pct(double? value) =>
      value == null ? '—' : '${value.toStringAsFixed(1)}%';

  static String grade(double? value) =>
      value == null ? '—' : value.toStringAsFixed(1);

  static String whole(int value) => '$value';
}

/// Placeholder copy shared by every planned card.
class DashboardPlannedCopy {
  const DashboardPlannedCopy._();

  static const String title = 'Coming soon';
  static const String description =
      'This domain is still being built. No data is shown yet.';
}
