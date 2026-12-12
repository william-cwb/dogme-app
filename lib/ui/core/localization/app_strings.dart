import 'package:material_ui/material_ui.dart';

/// Textos localizados do Dogme App com fallback padrão em `es_MX`.
class AppStrings {
  const AppStrings._(this.localeCode);

  final String localeCode;

  static AppStrings of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return fromLocale(locale);
  }

  static AppStrings fromLocale(Locale? locale) {
    final code = switch (locale?.languageCode) {
      'pt' => 'pt_BR',
      'en' => 'en_US',
      _ => 'es_MX',
    };
    return AppStrings._(code);
  }

  static AppStrings fromCode(String? code) {
    return switch (code) {
      'pt_BR' => const AppStrings._('pt_BR'),
      'en_US' => const AppStrings._('en_US'),
      _ => const AppStrings._('es_MX'),
    };
  }

  String _t({
    required String esMx,
    required String ptBr,
    required String enUs,
  }) {
    return switch (localeCode) {
      'pt_BR' => ptBr,
      'en_US' => enUs,
      _ => esMx,
    };
  }

  String get appName => 'Dogme';

  String get loginTitle => _t(
    esMx: 'Bienvenido de nuevo',
    ptBr: 'Bem-vindo de volta',
    enUs: 'Welcome back',
  );

  String get loginSubtitle => _t(
    esMx: 'Inicia sesión para cuidar a tu mascota con los mejores especialistas.',
    ptBr: 'Entre para cuidar do seu pet com os melhores especialistas.',
    enUs: 'Sign in to care for your pet with trusted specialists.',
  );

  String get emailLabel => _t(
    esMx: 'Correo electrónico',
    ptBr: 'E-mail',
    enUs: 'Email',
  );

  String get emailHint => 'nombre@ejemplo.com';

  String get emailRequired => _t(
    esMx: 'Ingresa tu correo electrónico.',
    ptBr: 'Informe seu e-mail.',
    enUs: 'Enter your email address.',
  );

  String get emailInvalid => _t(
    esMx: 'Ingresa un correo electrónico válido.',
    ptBr: 'Informe um e-mail válido.',
    enUs: 'Enter a valid email address.',
  );

  String get passwordLabel => _t(
    esMx: 'Contraseña',
    ptBr: 'Senha',
    enUs: 'Password',
  );

  String get passwordHint => '••••••••';

  String get passwordRequired => _t(
    esMx: 'Ingresa tu contraseña.',
    ptBr: 'Informe sua senha.',
    enUs: 'Enter your password.',
  );

  String get forgotPassword => _t(
    esMx: '¿Olvidaste tu contraseña?',
    ptBr: 'Esqueceu sua senha?',
    enUs: 'Forgot password?',
  );

  String get forgotPasswordSoon => _t(
    esMx: 'Recuperación de contraseña próximamente.',
    ptBr: 'Recuperação de senha em breve.',
    enUs: 'Password recovery coming soon.',
  );

  String get loginButton => _t(
    esMx: 'Iniciar sesión',
    ptBr: 'Entrar',
    enUs: 'Sign in',
  );

  String get loggingIn => _t(
    esMx: 'Iniciando sesión...',
    ptBr: 'Entrando...',
    enUs: 'Signing in...',
  );

  String get loginGenericError => _t(
    esMx: 'No se pudo iniciar sesión. Intenta nuevamente.',
    ptBr: 'Não foi possível entrar. Tente novamente.',
    enUs: 'Could not sign in. Please try again.',
  );

  String get showPasswordTooltip => _t(
    esMx: 'Mostrar contraseña',
    ptBr: 'Mostrar senha',
    enUs: 'Show password',
  );

  String get hidePasswordTooltip => _t(
    esMx: 'Ocultar contraseña',
    ptBr: 'Ocultar senha',
    enUs: 'Hide password',
  );

  String get noAccountPrompt => _t(
    esMx: '¿Aún no tienes cuenta?',
    ptBr: 'Ainda não tem conta?',
    enUs: "Don't have an account?",
  );

  String get createAccount => _t(
    esMx: 'Crear cuenta',
    ptBr: 'Criar conta',
    enUs: 'Sign up',
  );

  String get createAccountSoon => _t(
    esMx: 'Registro de cuenta próximamente.',
    ptBr: 'Cadastro de conta em breve.',
    enUs: 'Account registration coming soon.',
  );

  String get homeGreeting => _t(
    esMx: 'Hola,',
    ptBr: 'Olá,',
    enUs: 'Hello,',
  );

  String get activeBrandLabel => _t(
    esMx: 'Socio activo',
    ptBr: 'Parceiro ativo',
    enUs: 'Active partner',
  );

  String get logoutButton => _t(
    esMx: 'Cerrar sesión',
    ptBr: 'Sair',
    enUs: 'Sign out',
  );

  // Modo de atuação (Proprietário de Pet vs Fornecedor)
  String get roleModeSectionTitle => _t(
    esMx: 'Modo de uso',
    ptBr: 'Modo de uso',
    enUs: 'App mode',
  );

  String get roleModeSectionSubtitle => _t(
    esMx: 'Cambia entre propietario de mascota y proveedor cuando quieras.',
    ptBr: 'Alterne entre proprietário de pet e fornecedor quando quiser.',
    enUs: 'Switch between pet owner and service provider anytime.',
  );

  String get rolePetOwnerLabel => _t(
    esMx: 'Propietario',
    ptBr: 'Tutor de pet',
    enUs: 'Pet owner',
  );

  String get roleProviderLabel => _t(
    esMx: 'Proveedor',
    ptBr: 'Fornecedor',
    enUs: 'Provider',
  );

  String get roleSwitchTooltip => _t(
    esMx: 'Cambiar modo de perfil',
    ptBr: 'Trocar modo de perfil',
    enUs: 'Switch profile mode',
  );

  // Abas — Proprietário de Pet
  String get navExplore => _t(
    esMx: 'Explorar',
    ptBr: 'Explorar',
    enUs: 'Explore',
  );

  String get navPets => _t(
    esMx: 'Mascotas',
    ptBr: 'Meus Pets',
    enUs: 'My Pets',
  );

  String get navBookings => _t(
    esMx: 'Citas',
    ptBr: 'Reservas',
    enUs: 'Bookings',
  );

  String get navProfile => _t(
    esMx: 'Perfil',
    ptBr: 'Perfil',
    enUs: 'Profile',
  );

  String get navMenu => _t(
    esMx: 'Menú',
    ptBr: 'Menu',
    enUs: 'Menu',
  );

  String get menuProfileSubtitle => _t(
    esMx: 'Socio, modo de uso, idioma y cuenta',
    ptBr: 'Parceiro, modo de uso, idioma e conta',
    enUs: 'Partner, app mode, language, and account',
  );

  String get menuNotificationsSubtitle => _t(
    esMx: 'Avisos y actualizaciones recientes',
    ptBr: 'Avisos e atualizações recentes',
    enUs: 'Alerts and recent updates',
  );

  // Abas — Fornecedor
  String get navProviderDashboard => _t(
    esMx: 'Panel',
    ptBr: 'Painel',
    enUs: 'Dashboard',
  );

  String get navProviderSchedule => _t(
    esMx: 'Agenda',
    ptBr: 'Agenda',
    enUs: 'Schedule',
  );

  String get navProviderServices => _t(
    esMx: 'Servicios',
    ptBr: 'Serviços',
    enUs: 'Services',
  );

  // Descrições das telas iniciais
  String get petsScreenDescription => _t(
    esMx: 'Administra el perfil, vacunas y documentos de tus mascotas.',
    ptBr: 'Gerencie o perfil, vacinas e documentos dos seus pets.',
    enUs: 'Manage your pets profiles, vaccines, and documents.',
  );

  String get bookingsScreenDescription => _t(
    esMx: 'Consulta tus próximas citas y el historial de servicios.',
    ptBr: 'Acompanhe seus próximos agendamentos e histórico de serviços.',
    enUs: 'Track your upcoming bookings and service history.',
  );

  String get providerDashboardDescription => _t(
    esMx: 'Resumen de solicitudes, calificaciones y rendimiento de tu negocio.',
    ptBr: 'Resumo de solicitações, avaliações e desempenho do seu negócio.',
    enUs: 'Overview of booking requests, ratings, and business metrics.',
  );

  String get providerScheduleDescription => _t(
    esMx: 'Organiza tu disponibilidad y atiende tus citas confirmadas.',
    ptBr: 'Organize sua disponibilidade e acompanhe seus atendimentos.',
    enUs: 'Manage your availability and confirmed appointments.',
  );

  String get providerServicesDescription => _t(
    esMx: 'Configura los servicios, precios y zonas de atención que ofreces.',
    ptBr: 'Configure os serviços, preços e áreas de atendimento que você oferece.',
    enUs: 'Configure the services, pricing, and coverage areas you offer.',
  );

  // Idioma no Perfil
  String get languageSectionTitle => _t(
    esMx: 'Idioma',
    ptBr: 'Idioma',
    enUs: 'Language',
  );

  String get languageSectionSubtitle => _t(
    esMx: 'Elige el idioma de la aplicación y de las respuestas.',
    ptBr: 'Escolha o idioma do aplicativo e das respostas.',
    enUs: 'Choose the language for the app and responses.',
  );

  // Parceiro (Tenant) no Perfil
  String get partnerSectionTitle => _t(
    esMx: 'Socio',
    ptBr: 'Parceiro',
    enUs: 'Partner',
  );

  String get partnerSelectTitle => _t(
    esMx: 'Seleccionar socio',
    ptBr: 'Selecionar parceiro',
    enUs: 'Select partner',
  );

  String get partnerSectionSubtitle => _t(
    esMx: 'Elige el socio con el que deseas usar la aplicación.',
    ptBr: 'Escolha o parceiro com o qual deseja usar o aplicativo.',
    enUs: 'Choose the partner you want to use in the app.',
  );

  String get partnerEmpty => _t(
    esMx: 'No hay socios disponibles.',
    ptBr: 'Nenhum parceiro disponível.',
    enUs: 'No partners available.',
  );

  String get partnerJoinTitle => _t(
    esMx: 'Unirse con código',
    ptBr: 'Entrar com código',
    enUs: 'Join with code',
  );

  String get partnerJoinSubtitle => _t(
    esMx: 'Ingresa el código de un socio para vincular tu cuenta.',
    ptBr: 'Informe o código de um parceiro para vincular sua conta.',
    enUs: 'Enter a partner code to link your account.',
  );

  String get partnerCodeLabel => _t(
    esMx: 'Código del socio',
    ptBr: 'Código do parceiro',
    enUs: 'Partner code',
  );

  String get partnerCodeHint => _t(
    esMx: 'Ej.: 123456',
    ptBr: 'Ex.: 123456',
    enUs: 'e.g. 123456',
  );

  String get partnerCodeRequired => _t(
    esMx: 'Ingresa el código del socio.',
    ptBr: 'Informe o código do parceiro.',
    enUs: 'Enter the partner code.',
  );

  String get partnerJoinButton => _t(
    esMx: 'Unirme al socio',
    ptBr: 'Entrar no parceiro',
    enUs: 'Join partner',
  );

  String get partnerJoiningButton => _t(
    esMx: 'Vinculando...',
    ptBr: 'Vinculando...',
    enUs: 'Joining...',
  );

  // Notificações
  String get notificationsTitle => _t(
    esMx: 'Notificaciones',
    ptBr: 'Notificações',
    enUs: 'Notifications',
  );

  String get notificationsMarkAllRead => _t(
    esMx: 'Marcar todas',
    ptBr: 'Marcar todas',
    enUs: 'Mark all',
  );

  String get notificationsMarkAsRead => _t(
    esMx: 'Marcar como leída',
    ptBr: 'Marcar como lida',
    enUs: 'Mark as read',
  );

  String get notificationsFilterAll => _t(
    esMx: 'Todas',
    ptBr: 'Todas',
    enUs: 'All',
  );

  String get notificationsFilterUnread => _t(
    esMx: 'No leídas',
    ptBr: 'Não lidas',
    enUs: 'Unread',
  );

  String get notificationsFilterRead => _t(
    esMx: 'Leídas',
    ptBr: 'Lidas',
    enUs: 'Read',
  );

  String get notificationsEmptyTitle => _t(
    esMx: 'Sin notificaciones',
    ptBr: 'Nenhuma notificação',
    enUs: 'No notifications',
  );

  String get notificationsEmptySubtitle => _t(
    esMx: 'Cuando haya novedades sobre tus mascotas o citas aparecerán aquí.',
    ptBr: 'Quando houver novidades sobre seus pets ou agendamentos, elas aparecerão aqui.',
    enUs: 'Updates about your pets and bookings will show up here.',
  );

  String get notificationsLoadMore => _t(
    esMx: 'Cargar más',
    ptBr: 'Carregar mais',
    enUs: 'Load more',
  );

  String get retryButton => _t(
    esMx: 'Reintentar',
    ptBr: 'Tentar novamente',
    enUs: 'Try again',
  );

  String get closeButton => _t(
    esMx: 'Cerrar',
    ptBr: 'Fechar',
    enUs: 'Close',
  );

  String get timeJustNow => _t(
    esMx: 'Ahora',
    ptBr: 'Agora',
    enUs: 'Now',
  );
}
