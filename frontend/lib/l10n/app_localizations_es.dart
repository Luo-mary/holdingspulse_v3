// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => 'Inicio';

  @override
  String get settings => 'Ajustes';

  @override
  String get addInvestorToTrack => 'Agregar un inversor para seguir';

  @override
  String get recommendedInvestors => 'Inversores Recomendados';

  @override
  String get shuffle => 'Mezclar';

  @override
  String get featuredInvestor => 'Inversor Destacado';

  @override
  String get disclaimer =>
      'Solo con fines educativos. No es asesoramiento de inversión.';

  @override
  String get manageAccountPreferences => 'Administra tu cuenta y preferencias';

  @override
  String get freePlan => 'PLAN GRATIS';

  @override
  String get upgradeToPro => 'Actualizar a Pro';

  @override
  String get upgradeDescription =>
      'Monitorea hasta 10 inversores, alertas instantáneas, resúmenes de IA avanzados';

  @override
  String perMonth(String price) {
    return '$price/mes';
  }

  @override
  String perYear(String price) {
    return '$price/año';
  }

  @override
  String get account => 'Cuenta';

  @override
  String get profile => 'Perfil';

  @override
  String get notificationEmails => 'Correos de Notificación';

  @override
  String get changePassword => 'Cambiar Contraseña';

  @override
  String get preferences => 'Preferencias';

  @override
  String get language => 'Idioma';

  @override
  String get timezone => 'Zona Horaria';

  @override
  String get support => 'Soporte';

  @override
  String get helpCenter => 'Centro de Ayuda';

  @override
  String get sendFeedback => 'Enviar Comentarios';

  @override
  String get termsOfService => 'Términos de Servicio';

  @override
  String get privacyPolicy => 'Política de Privacidad';

  @override
  String get signOut => 'Cerrar Sesión';

  @override
  String get selectLanguage => 'Seleccionar Idioma';

  @override
  String get selectTimezone => 'Seleccionar Zona Horaria';

  @override
  String get searchTimezones => 'Buscar zonas horarias...';

  @override
  String get editProfile => 'Editar Perfil';

  @override
  String get name => 'Nombre';

  @override
  String get email => 'Correo';

  @override
  String get saveChanges => 'Guardar Cambios';

  @override
  String get currentPassword => 'Contraseña Actual';

  @override
  String get newPassword => 'Nueva Contraseña';

  @override
  String get confirmNewPassword => 'Confirmar Nueva Contraseña';

  @override
  String get updatePassword => 'Actualizar Contraseña';

  @override
  String get atLeast8Characters => 'Al menos 8 caracteres';

  @override
  String get addInvestor => 'Agregar Inversor';

  @override
  String get searchByInvestorName => 'Buscar por nombre de inversor...';

  @override
  String get searchForInvestors => 'Buscar inversores';

  @override
  String get trySearching => 'Prueba \"ARK\", \"Berkshire\", o \"Bridgewater\"';

  @override
  String noInvestorsFound(String query) {
    return 'No se encontraron inversores para \"$query\"';
  }

  @override
  String get somethingWentWrong => 'Algo salió mal';

  @override
  String get trackingLimitReached => 'Límite de Seguimiento Alcanzado';

  @override
  String get upgrade => 'Actualizar';

  @override
  String get login => 'Iniciar Sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get forgotPassword => 'Olvidé mi Contraseña';

  @override
  String get password => 'Contraseña';

  @override
  String get dontHaveAccount => '¿No tienes cuenta?';

  @override
  String get alreadyHaveAccount => '¿Ya tienes cuenta?';

  @override
  String get etfManager => 'Gestor de ETF';

  @override
  String get hedgeFund => 'Fondo de Cobertura';

  @override
  String get individual => 'Individual';

  @override
  String get unknown => 'Desconocido';

  @override
  String get featured => 'Destacado';

  @override
  String get institutional => 'Institucional';

  @override
  String get insider => 'Insider';

  @override
  String get dailyEtf => 'ETF Diario';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => 'Alta Transparencia';

  @override
  String get transparencyMedium => 'Transparencia Media';

  @override
  String get transparencyLow => 'Baja Transparencia';

  @override
  String get unlockAiInsights => 'Desbloquea análisis de IA';

  @override
  String get getAiPoweredAnalysis => 'Obtén análisis y alertas con IA';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => 'NAVEGACIÓN';

  @override
  String get liveTracking => 'SEGUIMIENTO EN VIVO';

  @override
  String get landingHeadline => 'Rastrea Lo Que Compran Los Mejores Inversores';

  @override
  String get landingSubheadline =>
      'Monitorea las tenencias institucionales en tiempo real. ETFs ARK, archivos 13F e información impulsada por IA en tu bandeja de entrada.';

  @override
  String get startFreeTrial => 'Iniciar Prueba Gratis';

  @override
  String get viewDemo => 'Ver Demo';

  @override
  String get realTimeUpdates => 'Actualizaciones en Tiempo Real';

  @override
  String get realTimeUpdatesDesc =>
      'Operaciones diarias de ETF ARK y archivos 13F trimestrales';

  @override
  String get aiPoweredInsights => 'Información con IA';

  @override
  String get aiPoweredInsightsDesc =>
      'Entiende por qué los mejores inversores toman decisiones';

  @override
  String get smartAlerts => 'Alertas Inteligentes';

  @override
  String get smartAlertsDesc =>
      'Recibe notificaciones cuando tu lista de seguimiento cambie';

  @override
  String get trustedByInvestors => 'Confiado por más de 10,000 inversores';

  @override
  String get bankGradeSecurity => 'Seguridad bancaria';

  @override
  String get realTimeData => 'Datos en tiempo real';

  @override
  String get notFinancialAdvice =>
      'No es asesoramiento financiero. Datos proporcionados solo con fines informativos.';

  @override
  String get signIn => 'Iniciar Sesión';
}
