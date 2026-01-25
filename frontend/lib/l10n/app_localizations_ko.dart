// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => '홈';

  @override
  String get settings => '설정';

  @override
  String get addInvestorToTrack => '추적할 투자자 추가';

  @override
  String get recommendedInvestors => '추천 투자자';

  @override
  String get shuffle => '섞기';

  @override
  String get featuredInvestor => '주목할 투자자';

  @override
  String get disclaimer => '교육 목적으로만 제공됩니다. 투자 조언이 아닙니다.';

  @override
  String get manageAccountPreferences => '계정 및 환경설정 관리';

  @override
  String get freePlan => '무료 플랜';

  @override
  String get upgradeToPro => 'Pro로 업그레이드';

  @override
  String get upgradeDescription => '최대 10명의 투자자 모니터링, 즉시 알림, 고급 AI 요약';

  @override
  String perMonth(String price) {
    return '$price/월';
  }

  @override
  String perYear(String price) {
    return '$price/년';
  }

  @override
  String get account => '계정';

  @override
  String get profile => '프로필';

  @override
  String get notificationEmails => '알림 이메일';

  @override
  String get changePassword => '비밀번호 변경';

  @override
  String get preferences => '환경설정';

  @override
  String get language => '언어';

  @override
  String get timezone => '시간대';

  @override
  String get support => '지원';

  @override
  String get helpCenter => '도움말 센터';

  @override
  String get sendFeedback => '피드백 보내기';

  @override
  String get termsOfService => '서비스 약관';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get signOut => '로그아웃';

  @override
  String get selectLanguage => '언어 선택';

  @override
  String get selectTimezone => '시간대 선택';

  @override
  String get searchTimezones => '시간대 검색...';

  @override
  String get editProfile => '프로필 편집';

  @override
  String get name => '이름';

  @override
  String get email => '이메일';

  @override
  String get saveChanges => '변경사항 저장';

  @override
  String get currentPassword => '현재 비밀번호';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get confirmNewPassword => '새 비밀번호 확인';

  @override
  String get updatePassword => '비밀번호 업데이트';

  @override
  String get atLeast8Characters => '최소 8자 이상';

  @override
  String get addInvestor => '투자자 추가';

  @override
  String get searchByInvestorName => '투자자 이름으로 검색...';

  @override
  String get searchForInvestors => '투자자 검색';

  @override
  String get trySearching => '\"ARK\", \"Berkshire\", \"Bridgewater\" 검색해보세요';

  @override
  String noInvestorsFound(String query) {
    return '\"$query\"에 대한 투자자를 찾을 수 없습니다';
  }

  @override
  String get somethingWentWrong => '문제가 발생했습니다';

  @override
  String get trackingLimitReached => '추적 한도 도달';

  @override
  String get upgrade => '업그레이드';

  @override
  String get login => '로그인';

  @override
  String get register => '회원가입';

  @override
  String get forgotPassword => '비밀번호 찾기';

  @override
  String get password => '비밀번호';

  @override
  String get dontHaveAccount => '계정이 없으신가요?';

  @override
  String get alreadyHaveAccount => '이미 계정이 있으신가요?';

  @override
  String get etfManager => 'ETF 매니저';

  @override
  String get hedgeFund => '헤지펀드';

  @override
  String get individual => '개인 투자자';

  @override
  String get unknown => '알 수 없음';

  @override
  String get featured => '추천';

  @override
  String get institutional => '기관';

  @override
  String get insider => '내부자';

  @override
  String get dailyEtf => '일일 ETF';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => '높은 투명성';

  @override
  String get transparencyMedium => '중간 투명성';

  @override
  String get transparencyLow => '낮은 투명성';

  @override
  String get unlockAiInsights => 'AI 인사이트 잠금 해제';

  @override
  String get getAiPoweredAnalysis => 'AI 기반 분석 및 알림 받기';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => '탐색';

  @override
  String get liveTracking => '실시간 추적';

  @override
  String get landingHeadline => '최고 투자자들의 투자를 추적하세요';

  @override
  String get landingSubheadline =>
      '기관 보유 현황을 실시간으로 모니터링. ARK ETF, 13F 파일링, AI 기반 인사이트를 받아보세요.';

  @override
  String get startFreeTrial => '무료 체험 시작';

  @override
  String get viewDemo => '데모 보기';

  @override
  String get realTimeUpdates => '실시간 업데이트';

  @override
  String get realTimeUpdatesDesc => '일일 ARK ETF 거래 및 분기별 13F 파일링';

  @override
  String get aiPoweredInsights => 'AI 기반 인사이트';

  @override
  String get aiPoweredInsightsDesc => '최고 투자자들의 투자 이유를 이해하세요';

  @override
  String get smartAlerts => '스마트 알림';

  @override
  String get smartAlertsDesc => '관심 목록에 변동이 있을 때 알림 받기';

  @override
  String get trustedByInvestors => '10,000명 이상의 투자자가 신뢰';

  @override
  String get bankGradeSecurity => '은행급 보안';

  @override
  String get realTimeData => '실시간 데이터';

  @override
  String get notFinancialAdvice => '금융 조언이 아닙니다. 정보 제공 목적으로만 데이터가 제공됩니다.';

  @override
  String get signIn => '로그인';
}
