import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh')
  ];

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'HoldingsPulse'**
  String get appName;

  /// Home navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Settings navigation label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// CTA button label on home page
  ///
  /// In en, this message translates to:
  /// **'Add an investor to track'**
  String get addInvestorToTrack;

  /// Section title for recommended investors
  ///
  /// In en, this message translates to:
  /// **'Recommended Investors'**
  String get recommendedInvestors;

  /// Shuffle button label
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// Featured investor section title
  ///
  /// In en, this message translates to:
  /// **'Featured Investor'**
  String get featuredInvestor;

  /// Footer disclaimer text
  ///
  /// In en, this message translates to:
  /// **'For educational purposes only. Not investment advice.'**
  String get disclaimer;

  /// Settings page subtitle
  ///
  /// In en, this message translates to:
  /// **'Manage your account and preferences'**
  String get manageAccountPreferences;

  /// Free plan badge
  ///
  /// In en, this message translates to:
  /// **'FREE PLAN'**
  String get freePlan;

  /// Upgrade to pro title
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get upgradeToPro;

  /// Upgrade benefits description
  ///
  /// In en, this message translates to:
  /// **'Monitor up to 10 investors, instant alerts, advanced AI summaries'**
  String get upgradeDescription;

  /// Price per month
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String perMonth(String price);

  /// Price per year
  ///
  /// In en, this message translates to:
  /// **'{price}/year'**
  String perYear(String price);

  /// Account section title
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Profile menu item
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Notification emails menu item
  ///
  /// In en, this message translates to:
  /// **'Notification Emails'**
  String get notificationEmails;

  /// Change password menu item
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Preferences section title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// Language menu item
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Timezone menu item
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// Support section title
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// Help center menu item
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// Send feedback menu item
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// Terms of service menu item
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// Privacy policy menu item
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// Language selector title
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// Timezone selector title
  ///
  /// In en, this message translates to:
  /// **'Select Timezone'**
  String get selectTimezone;

  /// Timezone search placeholder
  ///
  /// In en, this message translates to:
  /// **'Search timezones...'**
  String get searchTimezones;

  /// Edit profile sheet title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Save changes button
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Current password field label
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// Confirm password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// Update password button
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// Password hint
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get atLeast8Characters;

  /// Add investor modal title
  ///
  /// In en, this message translates to:
  /// **'Add Investor'**
  String get addInvestor;

  /// Investor search placeholder
  ///
  /// In en, this message translates to:
  /// **'Search by investor name...'**
  String get searchByInvestorName;

  /// Empty search state message
  ///
  /// In en, this message translates to:
  /// **'Search for investors'**
  String get searchForInvestors;

  /// Search suggestion hint
  ///
  /// In en, this message translates to:
  /// **'Try \"ARK\", \"Berkshire\", or \"Bridgewater\"'**
  String get trySearching;

  /// No results message
  ///
  /// In en, this message translates to:
  /// **'No investors found for \"{query}\"'**
  String noInvestorsFound(String query);

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// Limit reached dialog title
  ///
  /// In en, this message translates to:
  /// **'Tracking Limit Reached'**
  String get trackingLimitReached;

  /// Upgrade button
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// Login button/title
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Register button/title
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// Forgot password link
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Register prompt
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// Login prompt
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// ETF manager investor type
  ///
  /// In en, this message translates to:
  /// **'ETF Manager'**
  String get etfManager;

  /// Hedge fund investor type
  ///
  /// In en, this message translates to:
  /// **'Hedge Fund'**
  String get hedgeFund;

  /// Individual investor type
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// Unknown type
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @institutional.
  ///
  /// In en, this message translates to:
  /// **'Institutional'**
  String get institutional;

  /// No description provided for @insider.
  ///
  /// In en, this message translates to:
  /// **'Insider'**
  String get insider;

  /// No description provided for @dailyEtf.
  ///
  /// In en, this message translates to:
  /// **'Daily ETF'**
  String get dailyEtf;

  /// No description provided for @sec13f.
  ///
  /// In en, this message translates to:
  /// **'SEC 13F'**
  String get sec13f;

  /// No description provided for @nPort.
  ///
  /// In en, this message translates to:
  /// **'N-PORT'**
  String get nPort;

  /// No description provided for @form4.
  ///
  /// In en, this message translates to:
  /// **'Form 4'**
  String get form4;

  /// High transparency label
  ///
  /// In en, this message translates to:
  /// **'High Transparency'**
  String get transparencyHigh;

  /// Medium transparency label
  ///
  /// In en, this message translates to:
  /// **'Medium Transparency'**
  String get transparencyMedium;

  /// Low transparency label
  ///
  /// In en, this message translates to:
  /// **'Low Transparency'**
  String get transparencyLow;

  /// Pro upgrade card title
  ///
  /// In en, this message translates to:
  /// **'Unlock AI insights'**
  String get unlockAiInsights;

  /// Pro upgrade card description
  ///
  /// In en, this message translates to:
  /// **'Get AI-powered analysis and alerts'**
  String get getAiPoweredAnalysis;

  /// Pro badge
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get pro;

  /// Navigation section header
  ///
  /// In en, this message translates to:
  /// **'NAVIGATION'**
  String get navigation;

  /// No description provided for @liveTracking.
  ///
  /// In en, this message translates to:
  /// **'LIVE TRACKING'**
  String get liveTracking;

  /// No description provided for @landingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Track What Top Investors Are Buying'**
  String get landingHeadline;

  /// No description provided for @landingSubheadline.
  ///
  /// In en, this message translates to:
  /// **'Monitor institutional holdings in real-time. ARK ETFs, 13F filings, and AI-powered insights delivered to your inbox.'**
  String get landingSubheadline;

  /// No description provided for @startFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Start Free Trial'**
  String get startFreeTrial;

  /// No description provided for @viewDemo.
  ///
  /// In en, this message translates to:
  /// **'View Demo'**
  String get viewDemo;

  /// No description provided for @realTimeUpdates.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Updates'**
  String get realTimeUpdates;

  /// No description provided for @realTimeUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily ARK ETF trades and quarterly 13F filings'**
  String get realTimeUpdatesDesc;

  /// No description provided for @aiPoweredInsights.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Insights'**
  String get aiPoweredInsights;

  /// No description provided for @aiPoweredInsightsDesc.
  ///
  /// In en, this message translates to:
  /// **'Understand why top investors are making moves'**
  String get aiPoweredInsightsDesc;

  /// No description provided for @smartAlerts.
  ///
  /// In en, this message translates to:
  /// **'Smart Alerts'**
  String get smartAlerts;

  /// No description provided for @smartAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Get notified when your watchlist moves'**
  String get smartAlertsDesc;

  /// No description provided for @trustedByInvestors.
  ///
  /// In en, this message translates to:
  /// **'Trusted by 10,000+ investors'**
  String get trustedByInvestors;

  /// No description provided for @bankGradeSecurity.
  ///
  /// In en, this message translates to:
  /// **'Bank-grade security'**
  String get bankGradeSecurity;

  /// No description provided for @realTimeData.
  ///
  /// In en, this message translates to:
  /// **'Real-time data'**
  String get realTimeData;

  /// No description provided for @notFinancialAdvice.
  ///
  /// In en, this message translates to:
  /// **'Not financial advice. Data provided for informational purposes only.'**
  String get notFinancialAdvice;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'ja',
        'ko',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
