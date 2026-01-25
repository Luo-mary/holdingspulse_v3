// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => 'Startseite';

  @override
  String get settings => 'Einstellungen';

  @override
  String get addInvestorToTrack => 'Investor zum Verfolgen hinzufügen';

  @override
  String get recommendedInvestors => 'Empfohlene Investoren';

  @override
  String get shuffle => 'Mischen';

  @override
  String get featuredInvestor => 'Vorgestellter Investor';

  @override
  String get disclaimer => 'Nur zu Bildungszwecken. Keine Anlageberatung.';

  @override
  String get manageAccountPreferences => 'Konto und Einstellungen verwalten';

  @override
  String get freePlan => 'KOSTENLOS';

  @override
  String get upgradeToPro => 'Auf Pro upgraden';

  @override
  String get upgradeDescription =>
      'Bis zu 10 Investoren überwachen, sofortige Benachrichtigungen, erweiterte KI-Zusammenfassungen';

  @override
  String perMonth(String price) {
    return '$price/Monat';
  }

  @override
  String perYear(String price) {
    return '$price/Jahr';
  }

  @override
  String get account => 'Konto';

  @override
  String get profile => 'Profil';

  @override
  String get notificationEmails => 'Benachrichtigungs-E-Mails';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get preferences => 'Einstellungen';

  @override
  String get language => 'Sprache';

  @override
  String get timezone => 'Zeitzone';

  @override
  String get support => 'Support';

  @override
  String get helpCenter => 'Hilfecenter';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String get signOut => 'Abmelden';

  @override
  String get selectLanguage => 'Sprache auswählen';

  @override
  String get selectTimezone => 'Zeitzone auswählen';

  @override
  String get searchTimezones => 'Zeitzonen suchen...';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get name => 'Name';

  @override
  String get email => 'E-Mail';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get currentPassword => 'Aktuelles Passwort';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get confirmNewPassword => 'Neues Passwort bestätigen';

  @override
  String get updatePassword => 'Passwort aktualisieren';

  @override
  String get atLeast8Characters => 'Mindestens 8 Zeichen';

  @override
  String get addInvestor => 'Investor hinzufügen';

  @override
  String get searchByInvestorName => 'Nach Investorname suchen...';

  @override
  String get searchForInvestors => 'Investoren suchen';

  @override
  String get trySearching =>
      'Versuchen Sie \"ARK\", \"Berkshire\" oder \"Bridgewater\"';

  @override
  String noInvestorsFound(String query) {
    return 'Keine Investoren für \"$query\" gefunden';
  }

  @override
  String get somethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String get trackingLimitReached => 'Verfolgungslimit erreicht';

  @override
  String get upgrade => 'Upgraden';

  @override
  String get login => 'Anmelden';

  @override
  String get register => 'Registrieren';

  @override
  String get forgotPassword => 'Passwort vergessen';

  @override
  String get password => 'Passwort';

  @override
  String get dontHaveAccount => 'Noch kein Konto?';

  @override
  String get alreadyHaveAccount => 'Bereits ein Konto?';

  @override
  String get etfManager => 'ETF-Manager';

  @override
  String get hedgeFund => 'Hedgefonds';

  @override
  String get individual => 'Privatanleger';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get featured => 'Vorgestellt';

  @override
  String get institutional => 'Institutionell';

  @override
  String get insider => 'Insider';

  @override
  String get dailyEtf => 'Täglicher ETF';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => 'Hohe Transparenz';

  @override
  String get transparencyMedium => 'Mittlere Transparenz';

  @override
  String get transparencyLow => 'Niedrige Transparenz';

  @override
  String get unlockAiInsights => 'KI-Einblicke freischalten';

  @override
  String get getAiPoweredAnalysis =>
      'KI-gestützte Analysen und Benachrichtigungen erhalten';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => 'NAVIGATION';

  @override
  String get liveTracking => 'LIVE-TRACKING';

  @override
  String get landingHeadline => 'Verfolgen Sie, was Top-Investoren kaufen';

  @override
  String get landingSubheadline =>
      'Überwachen Sie institutionelle Bestände in Echtzeit. ARK ETFs, 13F-Einreichungen und KI-gestützte Einblicke direkt in Ihren Posteingang.';

  @override
  String get startFreeTrial => 'Kostenlos testen';

  @override
  String get viewDemo => 'Demo ansehen';

  @override
  String get realTimeUpdates => 'Echtzeit-Updates';

  @override
  String get realTimeUpdatesDesc =>
      'Tägliche ARK ETF-Trades und vierteljährliche 13F-Einreichungen';

  @override
  String get aiPoweredInsights => 'KI-gestützte Einblicke';

  @override
  String get aiPoweredInsightsDesc =>
      'Verstehen Sie, warum Top-Investoren Entscheidungen treffen';

  @override
  String get smartAlerts => 'Intelligente Benachrichtigungen';

  @override
  String get smartAlertsDesc =>
      'Werden Sie benachrichtigt, wenn sich Ihre Watchlist ändert';

  @override
  String get trustedByInvestors => 'Vertraut von über 10.000 Investoren';

  @override
  String get bankGradeSecurity => 'Banksicherheit';

  @override
  String get realTimeData => 'Echtzeit-Daten';

  @override
  String get notFinancialAdvice =>
      'Keine Finanzberatung. Daten dienen nur zu Informationszwecken.';

  @override
  String get signIn => 'Anmelden';
}
