// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get addInvestorToTrack => 'Add an investor to track';

  @override
  String get recommendedInvestors => 'Recommended Investors';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get featuredInvestor => 'Featured Investor';

  @override
  String get disclaimer =>
      'For educational purposes only. Not investment advice.';

  @override
  String get manageAccountPreferences => 'Manage your account and preferences';

  @override
  String get freePlan => 'FREE PLAN';

  @override
  String get upgradeToPro => 'Upgrade to Pro';

  @override
  String get upgradeDescription =>
      'Monitor up to 10 investors, instant alerts, advanced AI summaries';

  @override
  String perMonth(String price) {
    return '$price/month';
  }

  @override
  String perYear(String price) {
    return '$price/year';
  }

  @override
  String get account => 'Account';

  @override
  String get profile => 'Profile';

  @override
  String get notificationEmails => 'Notification Emails';

  @override
  String get changePassword => 'Change Password';

  @override
  String get preferences => 'Preferences';

  @override
  String get language => 'Language';

  @override
  String get timezone => 'Timezone';

  @override
  String get support => 'Support';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get signOut => 'Sign Out';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get selectTimezone => 'Select Timezone';

  @override
  String get searchTimezones => 'Search timezones...';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get atLeast8Characters => 'At least 8 characters';

  @override
  String get addInvestor => 'Add Investor';

  @override
  String get searchByInvestorName => 'Search by investor name...';

  @override
  String get searchForInvestors => 'Search for investors';

  @override
  String get trySearching => 'Try \"ARK\", \"Berkshire\", or \"Bridgewater\"';

  @override
  String noInvestorsFound(String query) {
    return 'No investors found for \"$query\"';
  }

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get trackingLimitReached => 'Tracking Limit Reached';

  @override
  String get upgrade => 'Upgrade';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get password => 'Password';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get etfManager => 'ETF Manager';

  @override
  String get hedgeFund => 'Hedge Fund';

  @override
  String get individual => 'Individual';

  @override
  String get unknown => 'Unknown';

  @override
  String get featured => 'Featured';

  @override
  String get institutional => 'Institutional';

  @override
  String get insider => 'Insider';

  @override
  String get dailyEtf => 'Daily ETF';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => 'High Transparency';

  @override
  String get transparencyMedium => 'Medium Transparency';

  @override
  String get transparencyLow => 'Low Transparency';

  @override
  String get unlockAiInsights => 'Unlock AI insights';

  @override
  String get getAiPoweredAnalysis => 'Get AI-powered analysis and alerts';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => 'NAVIGATION';

  @override
  String get liveTracking => 'LIVE TRACKING';

  @override
  String get landingHeadline => 'Track What Top Investors Are Buying';

  @override
  String get landingSubheadline =>
      'Monitor institutional holdings in real-time. ARK ETFs, 13F filings, and AI-powered insights delivered to your inbox.';

  @override
  String get startFreeTrial => 'Start Free Trial';

  @override
  String get viewDemo => 'View Demo';

  @override
  String get realTimeUpdates => 'Real-Time Updates';

  @override
  String get realTimeUpdatesDesc =>
      'Daily ARK ETF trades and quarterly 13F filings';

  @override
  String get aiPoweredInsights => 'AI-Powered Insights';

  @override
  String get aiPoweredInsightsDesc =>
      'Understand why top investors are making moves';

  @override
  String get smartAlerts => 'Smart Alerts';

  @override
  String get smartAlertsDesc => 'Get notified when your watchlist moves';

  @override
  String get trustedByInvestors => 'Trusted by 10,000+ investors';

  @override
  String get bankGradeSecurity => 'Bank-grade security';

  @override
  String get realTimeData => 'Real-time data';

  @override
  String get notFinancialAdvice =>
      'Not financial advice. Data provided for informational purposes only.';

  @override
  String get signIn => 'Sign In';
}
