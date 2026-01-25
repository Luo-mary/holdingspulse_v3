// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => 'ホーム';

  @override
  String get settings => '設定';

  @override
  String get addInvestorToTrack => '追跡する投資家を追加';

  @override
  String get recommendedInvestors => 'おすすめの投資家';

  @override
  String get shuffle => 'シャッフル';

  @override
  String get featuredInvestor => '注目の投資家';

  @override
  String get disclaimer => '教育目的のみ。投資アドバイスではありません。';

  @override
  String get manageAccountPreferences => 'アカウントと設定を管理';

  @override
  String get freePlan => '無料プラン';

  @override
  String get upgradeToPro => 'Proにアップグレード';

  @override
  String get upgradeDescription => '最大10人の投資家を監視、即時アラート、高度なAI要約';

  @override
  String perMonth(String price) {
    return '$price/月';
  }

  @override
  String perYear(String price) {
    return '$price/年';
  }

  @override
  String get account => 'アカウント';

  @override
  String get profile => 'プロフィール';

  @override
  String get notificationEmails => '通知メール';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get preferences => '環境設定';

  @override
  String get language => '言語';

  @override
  String get timezone => 'タイムゾーン';

  @override
  String get support => 'サポート';

  @override
  String get helpCenter => 'ヘルプセンター';

  @override
  String get sendFeedback => 'フィードバックを送信';

  @override
  String get termsOfService => '利用規約';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get signOut => 'ログアウト';

  @override
  String get selectLanguage => '言語を選択';

  @override
  String get selectTimezone => 'タイムゾーンを選択';

  @override
  String get searchTimezones => 'タイムゾーンを検索...';

  @override
  String get editProfile => 'プロフィールを編集';

  @override
  String get name => '名前';

  @override
  String get email => 'メール';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get currentPassword => '現在のパスワード';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get confirmNewPassword => '新しいパスワードを確認';

  @override
  String get updatePassword => 'パスワードを更新';

  @override
  String get atLeast8Characters => '8文字以上';

  @override
  String get addInvestor => '投資家を追加';

  @override
  String get searchByInvestorName => '投資家名で検索...';

  @override
  String get searchForInvestors => '投資家を検索';

  @override
  String get trySearching => '「ARK」「Berkshire」「Bridgewater」で検索';

  @override
  String noInvestorsFound(String query) {
    return '「$query」に一致する投資家が見つかりません';
  }

  @override
  String get somethingWentWrong => 'エラーが発生しました';

  @override
  String get trackingLimitReached => '追跡上限に達しました';

  @override
  String get upgrade => 'アップグレード';

  @override
  String get login => 'ログイン';

  @override
  String get register => '登録';

  @override
  String get forgotPassword => 'パスワードをお忘れですか';

  @override
  String get password => 'パスワード';

  @override
  String get dontHaveAccount => 'アカウントをお持ちでないですか？';

  @override
  String get alreadyHaveAccount => 'すでにアカウントをお持ちですか？';

  @override
  String get etfManager => 'ETFマネージャー';

  @override
  String get hedgeFund => 'ヘッジファンド';

  @override
  String get individual => '個人投資家';

  @override
  String get unknown => '不明';

  @override
  String get featured => '注目';

  @override
  String get institutional => '機関投資家';

  @override
  String get insider => 'インサイダー';

  @override
  String get dailyEtf => 'デイリーETF';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => '高い透明性';

  @override
  String get transparencyMedium => '中程度の透明性';

  @override
  String get transparencyLow => '低い透明性';

  @override
  String get unlockAiInsights => 'AIインサイトを解放';

  @override
  String get getAiPoweredAnalysis => 'AI分析とアラートを取得';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => 'ナビゲーション';

  @override
  String get liveTracking => 'リアルタイム追跡';

  @override
  String get landingHeadline => 'トップ投資家の動向を追跡';

  @override
  String get landingSubheadline =>
      '機関投資家のポートフォリオをリアルタイムで監視。ARK ETF、13Fファイリング、AI分析を受信箱にお届け。';

  @override
  String get startFreeTrial => '無料トライアル開始';

  @override
  String get viewDemo => 'デモを見る';

  @override
  String get realTimeUpdates => 'リアルタイム更新';

  @override
  String get realTimeUpdatesDesc => '毎日のARK ETF取引と四半期13Fファイリング';

  @override
  String get aiPoweredInsights => 'AI分析';

  @override
  String get aiPoweredInsightsDesc => 'トップ投資家の投資理由を理解';

  @override
  String get smartAlerts => 'スマートアラート';

  @override
  String get smartAlertsDesc => 'ウォッチリストに変動があった際に通知';

  @override
  String get trustedByInvestors => '10,000人以上の投資家に信頼されています';

  @override
  String get bankGradeSecurity => '銀行レベルのセキュリティ';

  @override
  String get realTimeData => 'リアルタイムデータ';

  @override
  String get notFinancialAdvice => '投資アドバイスではありません。情報提供のみを目的としています。';

  @override
  String get signIn => 'ログイン';
}
