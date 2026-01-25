// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => '首页';

  @override
  String get settings => '设置';

  @override
  String get addInvestorToTrack => '添加投资者进行跟踪';

  @override
  String get recommendedInvestors => '推荐投资者';

  @override
  String get shuffle => '换一批';

  @override
  String get featuredInvestor => '精选投资者';

  @override
  String get disclaimer => '仅供教育目的。不构成投资建议。';

  @override
  String get manageAccountPreferences => '管理您的账户和偏好设置';

  @override
  String get freePlan => '免费版';

  @override
  String get upgradeToPro => '升级到专业版';

  @override
  String get upgradeDescription => '监控多达10位投资者，即时提醒，高级AI摘要';

  @override
  String perMonth(String price) {
    return '$price/月';
  }

  @override
  String perYear(String price) {
    return '$price/年';
  }

  @override
  String get account => '账户';

  @override
  String get profile => '个人资料';

  @override
  String get notificationEmails => '通知邮件';

  @override
  String get changePassword => '修改密码';

  @override
  String get preferences => '偏好设置';

  @override
  String get language => '语言';

  @override
  String get timezone => '时区';

  @override
  String get support => '支持';

  @override
  String get helpCenter => '帮助中心';

  @override
  String get sendFeedback => '发送反馈';

  @override
  String get termsOfService => '服务条款';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get signOut => '退出登录';

  @override
  String get selectLanguage => '选择语言';

  @override
  String get selectTimezone => '选择时区';

  @override
  String get searchTimezones => '搜索时区...';

  @override
  String get editProfile => '编辑资料';

  @override
  String get name => '姓名';

  @override
  String get email => '邮箱';

  @override
  String get saveChanges => '保存更改';

  @override
  String get currentPassword => '当前密码';

  @override
  String get newPassword => '新密码';

  @override
  String get confirmNewPassword => '确认新密码';

  @override
  String get updatePassword => '更新密码';

  @override
  String get atLeast8Characters => '至少8个字符';

  @override
  String get addInvestor => '添加投资者';

  @override
  String get searchByInvestorName => '按投资者名称搜索...';

  @override
  String get searchForInvestors => '搜索投资者';

  @override
  String get trySearching => '试试 \"ARK\"、\"Berkshire\" 或 \"Bridgewater\"';

  @override
  String noInvestorsFound(String query) {
    return '未找到 \"$query\" 相关的投资者';
  }

  @override
  String get somethingWentWrong => '出错了';

  @override
  String get trackingLimitReached => '已达跟踪上限';

  @override
  String get upgrade => '升级';

  @override
  String get login => '登录';

  @override
  String get register => '注册';

  @override
  String get forgotPassword => '忘记密码';

  @override
  String get password => '密码';

  @override
  String get dontHaveAccount => '没有账户？';

  @override
  String get alreadyHaveAccount => '已有账户？';

  @override
  String get etfManager => 'ETF管理人';

  @override
  String get hedgeFund => '对冲基金';

  @override
  String get individual => '个人投资者';

  @override
  String get unknown => '未知';

  @override
  String get featured => '精选';

  @override
  String get institutional => '机构投资者';

  @override
  String get insider => '内部人士';

  @override
  String get dailyEtf => '每日ETF';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => '高透明度';

  @override
  String get transparencyMedium => '中等透明度';

  @override
  String get transparencyLow => '低透明度';

  @override
  String get unlockAiInsights => '解锁AI洞察';

  @override
  String get getAiPoweredAnalysis => '获取AI驱动的分析和提醒';

  @override
  String get pro => '专业版';

  @override
  String get navigation => '导航';

  @override
  String get liveTracking => '实时追踪';

  @override
  String get landingHeadline => '追踪顶级投资者的投资动向';

  @override
  String get landingSubheadline => '实时监控机构持仓。ARK ETF、13F文件和AI驱动的洞察直达您的收件箱。';

  @override
  String get startFreeTrial => '开始免费试用';

  @override
  String get viewDemo => '查看演示';

  @override
  String get realTimeUpdates => '实时更新';

  @override
  String get realTimeUpdatesDesc => '每日ARK ETF交易和季度13F文件';

  @override
  String get aiPoweredInsights => 'AI驱动洞察';

  @override
  String get aiPoweredInsightsDesc => '了解顶级投资者的投资动机';

  @override
  String get smartAlerts => '智能提醒';

  @override
  String get smartAlertsDesc => '关注列表有变动时及时通知您';

  @override
  String get trustedByInvestors => '受到10,000+投资者信赖';

  @override
  String get bankGradeSecurity => '银行级安全';

  @override
  String get realTimeData => '实时数据';

  @override
  String get notFinancialAdvice => '非投资建议。数据仅供参考。';

  @override
  String get signIn => '登录';
}
