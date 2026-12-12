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

  String get cancelButton => _t(
    esMx: 'Cancelar',
    ptBr: 'Cancelar',
    enUs: 'Cancel',
  );

  String get doneButton => _t(
    esMx: 'Listo',
    ptBr: 'Concluir',
    enUs: 'Done',
  );

  String get timeJustNow => _t(
    esMx: 'Ahora',
    ptBr: 'Agora',
    enUs: 'Now',
  );

  // Pets & Cadastro de Pet
  String get petsAddButton => _t(
    esMx: 'Agregar mascota',
    ptBr: 'Adicionar pet',
    enUs: 'Add pet',
  );

  String get petsEmptyTitle => _t(
    esMx: 'Aún no tienes mascotas registradas',
    ptBr: 'Você ainda não tem pets cadastrados',
    enUs: 'No pets registered yet',
  );

  String get petsEmptySubtitle => _t(
    esMx: 'Registra a tu primera mascota para reservar servicios y llevar el control de sus vacunas.',
    ptBr: 'Cadastre seu primeiro pet para agendar serviços e acompanhar vacinas e cuidados.',
    enUs: 'Add your first pet to book services and keep track of vaccines and care.',
  );

  String get petCreateTitle => _t(
    esMx: 'Nueva mascota',
    ptBr: 'Novo pet',
    enUs: 'New pet',
  );

  String get petCreateStepBasicTitle => _t(
    esMx: 'Datos básicos',
    ptBr: 'Dados básicos',
    enUs: 'Basic details',
  );

  String get petCreateStepBasicSubtitle => _t(
    esMx: 'Cuéntanos quién es tu mascota para personalizar la atención.',
    ptBr: 'Conte quem é seu pet para personalizarmos o atendimento.',
    enUs: 'Tell us about your pet to personalize their care.',
  );

  String get petCreateStepHealthTitle => _t(
    esMx: 'Salud y cuidados',
    ptBr: 'Saúde e cuidados',
    enUs: 'Health & care',
  );

  String get petCreateStepHealthSubtitle => _t(
    esMx: 'Estos datos son opcionales y ayudan a los proveedores a cuidar mejor a tu mascota.',
    ptBr: 'Esses dados são opcionais e ajudam os fornecedores a cuidar melhor do seu pet.',
    enUs: 'These details are optional and help providers take better care of your pet.',
  );

  String petCreateStepIndicator(int current, int total) => _t(
    esMx: 'Paso $current de $total',
    ptBr: 'Etapa $current de $total',
    enUs: 'Step $current of $total',
  );

  String get petNameLabel => _t(
    esMx: 'Nombre de la mascota',
    ptBr: 'Nome do pet',
    enUs: 'Pet name',
  );

  String get petNameHint => _t(
    esMx: 'Ej.: Luna, Max, Thor',
    ptBr: 'Ex.: Luna, Max, Thor',
    enUs: 'e.g. Luna, Max, Thor',
  );

  String get petNameRequired => _t(
    esMx: 'Ingresa el nombre de tu mascota.',
    ptBr: 'Informe o nome do seu pet.',
    enUs: 'Enter your pet name.',
  );

  String get petSpeciesLabel => _t(
    esMx: 'Especie',
    ptBr: 'Espécie',
    enUs: 'Species',
  );

  String get petSpeciesRequired => _t(
    esMx: 'Selecciona una especie.',
    ptBr: 'Selecione uma espécie.',
    enUs: 'Select a species.',
  );

  String get petSpeciesEmpty => _t(
    esMx: 'No hay especies disponibles.',
    ptBr: 'Nenhuma espécie disponível.',
    enUs: 'No species available.',
  );

  String get petBreedLabel => _t(
    esMx: 'Raza',
    ptBr: 'Raça',
    enUs: 'Breed',
  );

  String get petBreedHint => _t(
    esMx: 'Selecciona una raza',
    ptBr: 'Selecione uma raça',
    enUs: 'Select a breed',
  );

  String get petBreedSelectSpeciesFirst => _t(
    esMx: 'Selecciona primero una especie',
    ptBr: 'Selecione primeiro uma espécie',
    enUs: 'Select a species first',
  );

  String get petBreedRequired => _t(
    esMx: 'Selecciona una raza.',
    ptBr: 'Selecione uma raça.',
    enUs: 'Select a breed.',
  );

  String get petBreedSearchHint => _t(
    esMx: 'Buscar raza...',
    ptBr: 'Buscar raça...',
    enUs: 'Search breed...',
  );

  String get petBreedEmpty => _t(
    esMx: 'No se encontraron razas.',
    ptBr: 'Nenhuma raça encontrada.',
    enUs: 'No breeds found.',
  );

  String get petSexLabel => _t(
    esMx: 'Sexo',
    ptBr: 'Sexo',
    enUs: 'Sex',
  );

  String get petSexRequired => _t(
    esMx: 'Selecciona el sexo.',
    ptBr: 'Selecione o sexo.',
    enUs: 'Select the sex.',
  );

  String get petSexMale => _t(
    esMx: 'Macho',
    ptBr: 'Macho',
    enUs: 'Male',
  );

  String get petSexFemale => _t(
    esMx: 'Hembra',
    ptBr: 'Fêmea',
    enUs: 'Female',
  );

  String get petSizeLabel => _t(
    esMx: 'Tamaño',
    ptBr: 'Porte',
    enUs: 'Size',
  );

  String get petSizeRequired => _t(
    esMx: 'Selecciona el tamaño.',
    ptBr: 'Selecione o porte.',
    enUs: 'Select the size.',
  );

  String get petSizeVerySmall => _t(
    esMx: 'Muy pequeño',
    ptBr: 'Mini',
    enUs: 'Extra small',
  );

  String get petSizeSmall => _t(
    esMx: 'Pequeño',
    ptBr: 'Pequeno',
    enUs: 'Small',
  );

  String get petSizeMedium => _t(
    esMx: 'Mediano',
    ptBr: 'Médio',
    enUs: 'Medium',
  );

  String get petSizeLarge => _t(
    esMx: 'Grande',
    ptBr: 'Grande',
    enUs: 'Large',
  );

  String get petSizeVeryLarge => _t(
    esMx: 'Muy grande',
    ptBr: 'Gigante',
    enUs: 'Extra large',
  );

  String get petBirthDateLabel => _t(
    esMx: 'Fecha de nacimiento',
    ptBr: 'Data de nascimento',
    enUs: 'Birth date',
  );

  String get petBirthDateHint => _t(
    esMx: 'Seleccionar fecha (opcional)',
    ptBr: 'Selecionar data (opcional)',
    enUs: 'Select date (optional)',
  );

  String get petNeuteredLabel => _t(
    esMx: 'Castrado / esterilizado',
    ptBr: 'Castrado',
    enUs: 'Neutered / spayed',
  );

  String get petNeuteredSubtitle => _t(
    esMx: 'Indica si tu mascota ya fue esterilizada.',
    ptBr: 'Informe se o seu pet já é castrado.',
    enUs: 'Let providers know if your pet is spayed or neutered.',
  );

  String get petWeightLabel => _t(
    esMx: 'Peso (kg)',
    ptBr: 'Peso (kg)',
    enUs: 'Weight (kg)',
  );

  String get petWeightHint => _t(
    esMx: 'Ej.: 8.5',
    ptBr: 'Ex.: 8.5',
    enUs: 'e.g. 8.5',
  );

  String get petWeightInvalid => _t(
    esMx: 'Ingresa un peso válido (ej.: 8.5).',
    ptBr: 'Informe um peso válido (ex.: 8.5).',
    enUs: 'Enter a valid weight (e.g. 8.5).',
  );

  String get petAllergiesLabel => _t(
    esMx: 'Alergias',
    ptBr: 'Alergias',
    enUs: 'Allergies',
  );

  String get petAllergiesHint => _t(
    esMx: 'Ej.: Pollo, perfumes fuertes...',
    ptBr: 'Ex.: Frango, perfumes fortes...',
    enUs: 'e.g. Chicken, strong fragrances...',
  );

  String get petMedicalConditionsLabel => _t(
    esMx: 'Condiciones médicas',
    ptBr: 'Condições médicas',
    enUs: 'Medical conditions',
  );

  String get petMedicalConditionsHint => _t(
    esMx: 'Ej.: Medicación diaria, sensibilidad articular...',
    ptBr: 'Ex.: Medicação diária, sensibilidade articular...',
    enUs: 'e.g. Daily medication, joint sensitivity...',
  );

  String get petNotesLabel => _t(
    esMx: 'Observaciones',
    ptBr: 'Observações',
    enUs: 'Notes',
  );

  String get petNotesHint => _t(
    esMx: 'Comportamiento, rutinas o preferencias especiales...',
    ptBr: 'Comportamento, rotinas ou preferências especiais...',
    enUs: 'Behavior, routines, or special preferences...',
  );

  String get continueButton => _t(
    esMx: 'Continuar',
    ptBr: 'Continuar',
    enUs: 'Continue',
  );

  String get backButton => _t(
    esMx: 'Volver',
    ptBr: 'Voltar',
    enUs: 'Back',
  );

  String get petSaveButton => _t(
    esMx: 'Registrar mascota',
    ptBr: 'Cadastrar pet',
    enUs: 'Register pet',
  );

  String get petSavingButton => _t(
    esMx: 'Registrando...',
    ptBr: 'Cadastrando...',
    enUs: 'Registering...',
  );

  String get petCreatedSuccess => _t(
    esMx: 'Mascota registrada correctamente.',
    ptBr: 'Pet cadastrado com sucesso.',
    enUs: 'Pet registered successfully.',
  );

  String get petEditTitle => _t(
    esMx: 'Editar mascota',
    ptBr: 'Editar pet',
    enUs: 'Edit pet',
  );

  String get petUpdateButton => _t(
    esMx: 'Guardar cambios',
    ptBr: 'Salvar alterações',
    enUs: 'Save changes',
  );

  String get petUpdatingButton => _t(
    esMx: 'Guardando...',
    ptBr: 'Salvando...',
    enUs: 'Saving...',
  );

  String get petUpdatedSuccess => _t(
    esMx: 'Mascota actualizada correctamente.',
    ptBr: 'Pet atualizado com sucesso.',
    enUs: 'Pet updated successfully.',
  );

  String get petPhotoLabel => _t(
    esMx: 'Foto de la mascota',
    ptBr: 'Foto do pet',
    enUs: 'Pet photo',
  );

  String get petPhotoAddAction => _t(
    esMx: 'Agregar foto',
    ptBr: 'Adicionar foto',
    enUs: 'Add photo',
  );

  String get petPhotoChangeAction => _t(
    esMx: 'Cambiar foto',
    ptBr: 'Alterar foto',
    enUs: 'Change photo',
  );

  String get petPhotoFromGallery => _t(
    esMx: 'Elegir de la galería',
    ptBr: 'Escolher da galeria',
    enUs: 'Choose from gallery',
  );

  String get petPhotoFromCamera => _t(
    esMx: 'Tomar foto',
    ptBr: 'Tirar foto',
    enUs: 'Take photo',
  );

  String get petPhotoClearSelection => _t(
    esMx: 'Descartar selección',
    ptBr: 'Descartar seleção',
    enUs: 'Discard selection',
  );

  String get petPhotoTooLarge => _t(
    esMx: 'La imagen supera el límite de 5 MB.',
    ptBr: 'A imagem ultrapassa o limite de 5 MB.',
    enUs: 'Image exceeds the 5 MB limit.',
  );

  String get petPhotoPickError => _t(
    esMx: 'No se pudo seleccionar la imagen.',
    ptBr: 'Não foi possível selecionar a imagem.',
    enUs: 'Could not pick the image.',
  );

  String get petPhotoUploadPartialWarning => _t(
    esMx: 'Mascota guardada, pero hubo un error al subir la foto.',
    ptBr: 'Pet salvo, mas houve um erro ao enviar a foto.',
    enUs: 'Pet saved, but uploading the photo failed.',
  );

  String get petEditTooltip => _t(
    esMx: 'Editar mascota',
    ptBr: 'Editar pet',
    enUs: 'Edit pet',
  );

  // Convite para compartilhar pet
  String get petInviteTooltip => _t(
    esMx: 'Invitar a cuidar',
    ptBr: 'Convidar pessoa',
    enUs: 'Invite someone',
  );

  String get petInviteTitle => _t(
    esMx: 'Invitar a la mascota',
    ptBr: 'Convidar para o pet',
    enUs: 'Invite to pet',
  );

  String get petInviteSubtitle => _t(
    esMx: 'Envía una invitación por correo para que otra persona tenga acceso como invitada a esta mascota.',
    ptBr: 'Envie um convite por e-mail para que outra conta tenha acesso como convidada a este pet.',
    enUs: 'Send an email invitation so another account can access this pet as a guest.',
  );

  String get petInviteEmailLabel => _t(
    esMx: 'Correo de la persona invitada',
    ptBr: 'E-mail da conta convidada',
    enUs: 'Invitee email',
  );

  String get petInviteEmailHint => 'persona@ejemplo.com';

  String get petInviteSendButton => _t(
    esMx: 'Enviar invitación',
    ptBr: 'Enviar convite',
    enUs: 'Send invitation',
  );

  String get petInviteSendingButton => _t(
    esMx: 'Enviando...',
    ptBr: 'Enviando...',
    enUs: 'Sending...',
  );

  String get petInviteSentSuccess => _t(
    esMx: 'Invitación enviada correctamente.',
    ptBr: 'Convite enviado com sucesso.',
    enUs: 'Invitation sent successfully.',
  );

  String get petInviteSentListTitle => _t(
    esMx: 'Invitaciones enviadas',
    ptBr: 'Convites enviados',
    enUs: 'Sent invitations',
  );

  String get petInviteStatusPending => _t(
    esMx: 'Pendiente',
    ptBr: 'Pendente',
    enUs: 'Pending',
  );

  String petInviteExpiresOn(String date) => _t(
    esMx: 'Vence el $date',
    ptBr: 'Expira em $date',
    enUs: 'Expires on $date',
  );

  String get petGuestBadge => _t(
    esMx: 'Invitado',
    ptBr: 'Convidado',
    enUs: 'Guest',
  );

  String get petGuestsSectionTitle => _t(
    esMx: 'Cuentas con acceso',
    ptBr: 'Contas com acesso',
    enUs: 'Accounts with access',
  );

  String get petGuestsEmpty => _t(
    esMx: 'Ninguna cuenta invitada todavía.',
    ptBr: 'Nenhuma conta convidada ainda.',
    enUs: 'No guest accounts yet.',
  );

  String get petGuestRemoveTooltip => _t(
    esMx: 'Quitar acceso',
    ptBr: 'Remover acesso',
    enUs: 'Remove access',
  );

  String get petGuestRemoveDialogTitle => _t(
    esMx: 'Quitar cuenta invitada',
    ptBr: 'Remover conta convidada',
    enUs: 'Remove guest account',
  );

  String petGuestRemoveDialogMessage(String nameOrEmail) => _t(
    esMx: '¿Seguro que deseas quitar el acceso de $nameOrEmail a esta mascota?',
    ptBr: 'Tem certeza de que deseja remover o acesso de $nameOrEmail a este pet?',
    enUs: 'Are you sure you want to remove $nameOrEmail from this pet?',
  );

  String get petGuestRemoveConfirmButton => _t(
    esMx: 'Quitar',
    ptBr: 'Remover',
    enUs: 'Remove',
  );

  String get petGuestRemovedSuccess => _t(
    esMx: 'Cuenta invitada removida correctamente.',
    ptBr: 'Conta convidada removida com sucesso.',
    enUs: 'Guest account removed successfully.',
  );
}
