enum AppLocale { pl, en }

/// Simple, synchronous PL / EN localization helper (Polish default).
class AppStrings {
  AppStrings(this.locale);

  final AppLocale locale;

  bool get isPl => locale == AppLocale.pl;

  // Auth
  String get email => isPl ? 'E-mail' : 'Email';
  String get password => isPl ? 'Hasło' : 'Password';
  String get confirmPassword => isPl ? 'Powtórz hasło' : 'Confirm password';
  String get university => isPl ? 'Uczelnia' : 'University';
  String get loginTitle => isPl ? 'Zaloguj się do Chronon' : 'Sign in to Chronon';
  String get signIn => isPl ? 'Zaloguj się' : 'Sign in';
  String get tryDemo => isPl ? 'Wypróbuj demo' : 'Try demo';
  String get forgotPassword => isPl ? 'Zapomniałeś hasła?' : 'Forgot password?';
  String get noAccountRegister =>
      isPl ? 'Nie masz konta? Zarejestruj się' : "Don't have an account? Sign up";
  String get registerTitle => isPl ? 'Utwórz konto' : 'Create account';
  String get signUp => isPl ? 'Zarejestruj się' : 'Sign up';
  String get backToLogin => isPl ? 'Wróć do logowania' : 'Back to sign in';
  String get resetPasswordTitle =>
      isPl ? 'Resetowanie hasła' : 'Reset password';
  String get sendResetLink =>
      isPl ? 'Wyślij link resetujący' : 'Send reset link';

  // Navigation
  String get navPlan => isPl ? 'Plan' : 'Timetable';
  String get navGroups => isPl ? 'Grupy' : 'Groups';
  String get navAlerts => isPl ? 'Alerty' : 'Alerts';
  String get navSettings => isPl ? 'Ustawienia' : 'Settings';
  String get signOut => isPl ? 'Wyloguj się' : 'Sign out';

  // Timetable
  String get today => isPl ? 'Dziś' : 'Today';
  String get dayView => isPl ? 'Dzień' : 'Day';
  String get weekView => isPl ? 'Tydzień' : 'Week';
  String get allSubgroups => isPl ? 'Wszystkie' : 'All';
  String get addClass => isPl ? 'Dodaj zajęcia' : 'Add class';
  String get roomChanged => isPl ? 'Zmiana sali' : 'Room changed';
  String get cancelled => isPl ? 'Odwołane' : 'Cancelled';
  String get edit => isPl ? 'Edytuj' : 'Edit';
  String get changeRoom => isPl ? 'Zmień salę' : 'Change room';
  String get cancelClass => isPl ? 'Odwołaj zajęcia' : 'Cancel class';
  String get sendPushToggle => isPl
      ? 'Wyślij powiadomienie push/e-mail'
      : 'Send push/email notification';
  String get notes => isPl ? 'Notatki' : 'Notes';
  String get auditLog => isPl ? 'Historia zmian' : 'Change audit log';
  String get noClassesToday =>
      isPl ? 'Brak zajęć w tym dniu' : 'No classes scheduled for this day';

  // Groups
  String get activeGroup => isPl ? 'Aktywna grupa' : 'Active group';
  String get joinViaCode =>
      isPl ? 'Dołącz kodem zaproszenia' : 'Join via invite code';
  String get inviteCodeHint => isPl ? 'np. PP-INF-4' : 'e.g. PP-INF-4';
  String get join => isPl ? 'Dołącz' : 'Join';
  String get defaultSubgroups =>
      isPl ? 'Domyślne filtry podgrup' : 'Default subgroup filters';
  String get membersAndRoles =>
      isPl ? 'Członkowie i role' : 'Members & roles';

  // Alerts
  String get alertsTitle => isPl ? 'Alerty i zmiany' : 'Alerts & updates';
  String get markAllRead =>
      isPl ? 'Oznacz jako przeczytane' : 'Mark all as read';

  // Settings
  String get settingsTitle => isPl ? 'Ustawienia' : 'Settings';
  String get profile => isPl ? 'Profil' : 'Profile';
  String get language => isPl ? 'Język' : 'Language';
  String get theme => isPl ? 'Motyw' : 'Theme';
  String get darkTheme => isPl ? 'Ciemny' : 'Dark';
  String get lightTheme => isPl ? 'Jasny' : 'Light';
  String get notifications => isPl ? 'Powiadomienia' : 'Notifications';
  String get pushNotifications =>
      isPl ? 'Powiadomienia push' : 'Push notifications';
  String get emailNotifications =>
      isPl ? 'Powiadomienia e-mail' : 'Email notifications';
  String get exportIcs => isPl ? 'Eksportuj do .ics' : 'Export to .ics';
}
