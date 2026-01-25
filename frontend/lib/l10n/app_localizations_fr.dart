// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => 'Accueil';

  @override
  String get settings => 'Paramètres';

  @override
  String get addInvestorToTrack => 'Ajouter un investisseur à suivre';

  @override
  String get recommendedInvestors => 'Investisseurs Recommandés';

  @override
  String get shuffle => 'Mélanger';

  @override
  String get featuredInvestor => 'Investisseur en Vedette';

  @override
  String get disclaimer =>
      'À des fins éducatives uniquement. Pas de conseil en investissement.';

  @override
  String get manageAccountPreferences =>
      'Gérer votre compte et vos préférences';

  @override
  String get freePlan => 'GRATUIT';

  @override
  String get upgradeToPro => 'Passer à Pro';

  @override
  String get upgradeDescription =>
      'Surveillez jusqu\'à 10 investisseurs, alertes instantanées, résumés IA avancés';

  @override
  String perMonth(String price) {
    return '$price/mois';
  }

  @override
  String perYear(String price) {
    return '$price/an';
  }

  @override
  String get account => 'Compte';

  @override
  String get profile => 'Profil';

  @override
  String get notificationEmails => 'E-mails de Notification';

  @override
  String get changePassword => 'Changer le Mot de Passe';

  @override
  String get preferences => 'Préférences';

  @override
  String get language => 'Langue';

  @override
  String get timezone => 'Fuseau Horaire';

  @override
  String get support => 'Support';

  @override
  String get helpCenter => 'Centre d\'Aide';

  @override
  String get sendFeedback => 'Envoyer un Commentaire';

  @override
  String get termsOfService => 'Conditions d\'Utilisation';

  @override
  String get privacyPolicy => 'Politique de Confidentialité';

  @override
  String get signOut => 'Se Déconnecter';

  @override
  String get selectLanguage => 'Sélectionner la Langue';

  @override
  String get selectTimezone => 'Sélectionner le Fuseau Horaire';

  @override
  String get searchTimezones => 'Rechercher des fuseaux horaires...';

  @override
  String get editProfile => 'Modifier le Profil';

  @override
  String get name => 'Nom';

  @override
  String get email => 'E-mail';

  @override
  String get saveChanges => 'Enregistrer les Modifications';

  @override
  String get currentPassword => 'Mot de Passe Actuel';

  @override
  String get newPassword => 'Nouveau Mot de Passe';

  @override
  String get confirmNewPassword => 'Confirmer le Nouveau Mot de Passe';

  @override
  String get updatePassword => 'Mettre à Jour le Mot de Passe';

  @override
  String get atLeast8Characters => 'Au moins 8 caractères';

  @override
  String get addInvestor => 'Ajouter un Investisseur';

  @override
  String get searchByInvestorName => 'Rechercher par nom d\'investisseur...';

  @override
  String get searchForInvestors => 'Rechercher des investisseurs';

  @override
  String get trySearching =>
      'Essayez \"ARK\", \"Berkshire\" ou \"Bridgewater\"';

  @override
  String noInvestorsFound(String query) {
    return 'Aucun investisseur trouvé pour \"$query\"';
  }

  @override
  String get somethingWentWrong => 'Une erreur s\'est produite';

  @override
  String get trackingLimitReached => 'Limite de Suivi Atteinte';

  @override
  String get upgrade => 'Mettre à Niveau';

  @override
  String get login => 'Connexion';

  @override
  String get register => 'S\'inscrire';

  @override
  String get forgotPassword => 'Mot de Passe Oublié';

  @override
  String get password => 'Mot de Passe';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ?';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get etfManager => 'Gestionnaire ETF';

  @override
  String get hedgeFund => 'Fonds Spéculatif';

  @override
  String get individual => 'Investisseur Individuel';

  @override
  String get unknown => 'Inconnu';

  @override
  String get featured => 'En Vedette';

  @override
  String get institutional => 'Institutionnel';

  @override
  String get insider => 'Initié';

  @override
  String get dailyEtf => 'ETF Quotidien';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => 'Haute Transparence';

  @override
  String get transparencyMedium => 'Transparence Moyenne';

  @override
  String get transparencyLow => 'Faible Transparence';

  @override
  String get unlockAiInsights => 'Débloquer les analyses IA';

  @override
  String get getAiPoweredAnalysis =>
      'Obtenez des analyses et alertes alimentées par l\'IA';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => 'NAVIGATION';

  @override
  String get liveTracking => 'SUIVI EN DIRECT';

  @override
  String get landingHeadline =>
      'Suivez Ce Qu\'achètent Les Meilleurs Investisseurs';

  @override
  String get landingSubheadline =>
      'Surveillez les avoirs institutionnels en temps réel. ETFs ARK, documents 13F et analyses IA livrés dans votre boîte de réception.';

  @override
  String get startFreeTrial => 'Essai Gratuit';

  @override
  String get viewDemo => 'Voir la Démo';

  @override
  String get realTimeUpdates => 'Mises à Jour en Temps Réel';

  @override
  String get realTimeUpdatesDesc =>
      'Transactions quotidiennes ARK ETF et documents 13F trimestriels';

  @override
  String get aiPoweredInsights => 'Analyses IA';

  @override
  String get aiPoweredInsightsDesc =>
      'Comprenez pourquoi les meilleurs investisseurs prennent des décisions';

  @override
  String get smartAlerts => 'Alertes Intelligentes';

  @override
  String get smartAlertsDesc =>
      'Soyez notifié lorsque votre liste de suivi évolue';

  @override
  String get trustedByInvestors => 'Approuvé par plus de 10 000 investisseurs';

  @override
  String get bankGradeSecurity => 'Sécurité bancaire';

  @override
  String get realTimeData => 'Données en temps réel';

  @override
  String get notFinancialAdvice =>
      'Pas de conseil financier. Données fournies à titre informatif uniquement.';

  @override
  String get signIn => 'Se Connecter';
}
