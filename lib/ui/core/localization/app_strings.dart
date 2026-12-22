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

  // Cadastro de Fornecedor
  String get becomeProviderTitle => _t(
    esMx: 'Quiero ser proveedor',
    ptBr: 'Quero ser fornecedor',
    enUs: 'Become a provider',
  );

  String get becomeProviderSubtitle => _t(
    esMx: 'Registra tu perfil profesional para ofrecer servicios a mascotas.',
    ptBr: 'Cadastre seu perfil profissional para oferecer serviços para pets.',
    enUs: 'Register your professional profile to offer pet services.',
  );

  String get providerRegisterTitle => _t(
    esMx: 'Registro de proveedor',
    ptBr: 'Cadastro de fornecedor',
    enUs: 'Provider registration',
  );

  String get providerRegisterHeadline => _t(
    esMx: 'Empieza a ofrecer tus servicios',
    ptBr: 'Comece a oferecer seus serviços',
    enUs: 'Start offering your services',
  );

  String get providerRegisterSubtitle => _t(
    esMx: 'Completa los datos básicos de tu negocio. Tu perfil entrará en revisión y ya podrás configurar tu agenda y servicios.',
    ptBr: 'Preencha os dados básicos do seu negócio. Seu cadastro entrará em análise e você já poderá configurar agenda e serviços.',
    enUs: 'Fill in your basic business details. Your profile will enter review and you can already set up your schedule and services.',
  );

  String get providerTypeLabel => _t(
    esMx: 'Tipo de cuenta',
    ptBr: 'Tipo de cadastro',
    enUs: 'Account type',
  );

  String get providerTypeIndividual => _t(
    esMx: 'Independiente',
    ptBr: 'Autônomo',
    enUs: 'Individual',
  );

  String get providerTypeOrganization => _t(
    esMx: 'Empresa / Clínica',
    ptBr: 'Empresa / Clínica',
    enUs: 'Business / Clinic',
  );

  String get providerBusinessNameIndividualLabel => _t(
    esMx: 'Nombre profesional',
    ptBr: 'Nome profissional',
    enUs: 'Professional name',
  );

  String get providerBusinessNameOrganizationLabel => _t(
    esMx: 'Nombre comercial o clínica',
    ptBr: 'Nome fantasia / clínica',
    enUs: 'Business or clinic name',
  );

  String get providerBusinessNameIndividualHint => _t(
    esMx: 'Ej.: Dra. Ana López — Veterinaria',
    ptBr: 'Ex.: Dra. Ana Silva — Veterinária',
    enUs: 'e.g. Dr. Jane Doe — Mobile Vet',
  );

  String get providerBusinessNameOrganizationHint => _t(
    esMx: 'Ej.: Clínica Veterinaria Patitas',
    ptBr: 'Ex.: Clínica Veterinária Patinhas',
    enUs: 'e.g. Happy Paws Pet Clinic',
  );

  String get providerBusinessNameRequired => _t(
    esMx: 'Ingresa el nombre de tu actividad o negocio.',
    ptBr: 'Informe o nome profissional ou do negócio.',
    enUs: 'Enter your professional or business name.',
  );

  String get providerDocumentIndividualLabel => _t(
    esMx: 'Documento fiscal o identificación',
    ptBr: 'CPF ou documento profissional',
    enUs: 'Tax ID or national ID',
  );

  String get providerDocumentOrganizationLabel => _t(
    esMx: 'RFC / Registro fiscal de la empresa',
    ptBr: 'CNPJ / Documento da empresa',
    enUs: 'Business tax ID / registration',
  );

  String get providerDocumentHint => _t(
    esMx: 'Ej.: XAXX010101000',
    ptBr: 'Ex.: 00.000.000/0001-00',
    enUs: 'e.g. 12-3456789',
  );

  String get providerDocumentRequired => _t(
    esMx: 'Ingresa el documento de identificación o fiscal.',
    ptBr: 'Informe o documento de identificação ou fiscal.',
    enUs: 'Enter your identification or tax document.',
  );

  String get providerDescriptionLabel => _t(
    esMx: 'Descripción (opcional)',
    ptBr: 'Descrição (opcional)',
    enUs: 'Description (optional)',
  );

  String get providerDescriptionHint => _t(
    esMx: 'Cuéntales a los tutores tu experiencia, especialidades y cuidados...',
    ptBr: 'Conte aos tutores sua experiência, especialidades e diferenciais...',
    enUs: 'Tell pet owners about your experience, specialties, and care...',
  );

  String get providerRegisterSubmitButton => _t(
    esMx: 'Registrarme como proveedor',
    ptBr: 'Cadastrar como fornecedor',
    enUs: 'Register as provider',
  );

  String get providerRegisterSubmittingButton => _t(
    esMx: 'Registrando...',
    ptBr: 'Cadastrando...',
    enUs: 'Registering...',
  );

  String get providerRegisterSuccess => _t(
    esMx: 'Registro de proveedor creado. ¡Bienvenido al modo Proveedor!',
    ptBr: 'Cadastro de fornecedor criado! Modo Fornecedor liberado.',
    enUs: 'Provider profile created! Provider mode is now unlocked.',
  );

  String providerStepIndicator(int current, int total) => _t(
    esMx: 'Paso $current de $total',
    ptBr: 'Etapa $current de $total',
    enUs: 'Step $current of $total',
  );

  String get providerStepBusinessTitle => _t(
    esMx: 'Datos del negocio',
    ptBr: 'Dados do negócio',
    enUs: 'Business details',
  );

  String get providerStepServicesTitle => _t(
    esMx: 'Servicios ofrecidos',
    ptBr: 'Serviços oferecidos',
    enUs: 'Services offered',
  );

  String get providerStepServicesSubtitle => _t(
    esMx: 'Selecciona los servicios que puedes prestar y elige la modalidad de atención para cada uno.',
    ptBr: 'Selecione os serviços que você pode oferecer e escolha a modalidade de atendimento de cada um.',
    enUs: 'Select the services you can offer and choose the service modality for each one.',
  );

  String get providerStepDocumentsTitle => _t(
    esMx: 'Documentos requeridos',
    ptBr: 'Documentos exigidos',
    enUs: 'Required documents',
  );

  String get providerStepDocumentsSubtitle => _t(
    esMx: 'Sube los documentos solicitados según los servicios que seleccionaste para validar tu perfil.',
    ptBr: 'Envie os documentos solicitados conforme os serviços selecionados para validar seu cadastro.',
    enUs: 'Upload the documents requested for your selected services to verify your profile.',
  );

  String get providerServicesSearchHint => _t(
    esMx: 'Buscar servicio...',
    ptBr: 'Buscar serviço...',
    enUs: 'Search service...',
  );

  String get providerServicesEmpty => _t(
    esMx: 'No hay servicios disponibles en este momento.',
    ptBr: 'Nenhum serviço disponível no momento.',
    enUs: 'No services available right now.',
  );

  String get providerServicesSearchEmpty => _t(
    esMx: 'No se encontraron servicios para esta búsqueda.',
    ptBr: 'Nenhum serviço encontrado para esta busca.',
    enUs: 'No services match your search.',
  );

  String get providerServicesRequiredError => _t(
    esMx: 'Selecciona al menos un servicio para continuar.',
    ptBr: 'Selecione pelo menos um serviço para continuar.',
    enUs: 'Select at least one service to continue.',
  );

  String providerServicesSelectedCount(int count) => _t(
    esMx: count == 1 ? '1 servicio seleccionado' : '$count servicios seleccionados',
    ptBr: count == 1 ? '1 serviço selecionado' : '$count serviços selecionados',
    enUs: count == 1 ? '1 service selected' : '$count services selected',
  );

  String get providerServicesLoadError => _t(
    esMx: 'No se pudieron cargar los servicios del catálogo.',
    ptBr: 'Não foi possível carregar os serviços do catálogo.',
    enUs: 'Could not load catalog services.',
  );

  String get providerServiceModalityLabel => _t(
    esMx: 'Modalidad',
    ptBr: 'Modalidade',
    enUs: 'Modality',
  );

  String get providerModalityAtHome => _t(
    esMx: 'A domicilio',
    ptBr: 'Em domicílio',
    enUs: 'At home',
  );

  String get providerModalityOnSite => _t(
    esMx: 'En local',
    ptBr: 'No local',
    enUs: 'On site',
  );

  String get providerModalityRemote => _t(
    esMx: 'Remoto',
    ptBr: 'Remoto',
    enUs: 'Remote',
  );

  String providerServiceDocsRequiredCount(int count) => _t(
    esMx: count == 1 ? '1 doc obligatorio' : '$count docs obligatorios',
    ptBr: count == 1 ? '1 doc obrigatório' : '$count docs obrigatórios',
    enUs: count == 1 ? '1 required doc' : '$count required docs',
  );

  String get providerDocumentRequiredBadge => _t(
    esMx: 'Obligatorio',
    ptBr: 'Obrigatório',
    enUs: 'Required',
  );

  String get providerDocumentOptionalBadge => _t(
    esMx: 'Opcional',
    ptBr: 'Opcional',
    enUs: 'Optional',
  );

  String get providerDocumentUploadAction => _t(
    esMx: 'Subir archivo',
    ptBr: 'Enviar arquivo',
    enUs: 'Upload file',
  );

  String get providerDocumentChangeAction => _t(
    esMx: 'Cambiar archivo',
    ptBr: 'Alterar arquivo',
    enUs: 'Change file',
  );

  String get providerDocumentRemoveAction => _t(
    esMx: 'Quitar archivo',
    ptBr: 'Remover arquivo',
    enUs: 'Remove file',
  );

  String get providerDocumentTooLarge => _t(
    esMx: 'El archivo supera el límite de 10 MB.',
    ptBr: 'O arquivo ultrapassa o limite de 10 MB.',
    enUs: 'File exceeds the 10 MB limit.',
  );

  String get providerDocumentPickError => _t(
    esMx: 'No se pudo seleccionar el archivo.',
    ptBr: 'Não foi possível selecionar o arquivo.',
    enUs: 'Could not pick the file.',
  );

  String get providerDocumentsRequiredMissing => _t(
    esMx: 'Adjunta todos los documentos obligatorios antes de finalizar.',
    ptBr: 'Anexe todos os documentos obrigatórios antes de finalizar.',
    enUs: 'Attach all required documents before submitting.',
  );

  String get providerDocumentsNoneRequiredTitle => _t(
    esMx: 'Sin documentos obligatorios',
    ptBr: 'Nenhum documento exigido',
    enUs: 'No documents required',
  );

  String get providerDocumentsNoneRequiredSubtitle => _t(
    esMx: 'Los servicios seleccionados no requieren envío de documentos adicionales. Puedes finalizar tu registro.',
    ptBr: 'Os serviços selecionados não exigem o envio de documentos adicionais. Você já pode concluir seu cadastro.',
    enUs: 'Your selected services do not require additional documents. You can finish your registration now.',
  );

  String get providerRegisterPartialWarning => _t(
    esMx: 'Registro creado, pero algunos servicios o documentos no pudieron enviarse. Podrás completarlos en tu panel.',
    ptBr: 'Cadastro criado, mas alguns serviços ou documentos não puderam ser enviados. Você poderá completá-los no painel.',
    enUs: 'Profile created, but some services or documents could not be uploaded. You can complete them in your dashboard.',
  );

  // Gestão do Fornecedor (Perfil, Serviços e Documentos)
  String get providerManageTitle => _t(
    esMx: 'Configuración de proveedor',
    ptBr: 'Configurações do fornecedor',
    enUs: 'Provider settings',
  );

  String get menuProviderManageSubtitle => _t(
    esMx: 'Perfil comercial, servicios ofrecidos y documentos',
    ptBr: 'Perfil comercial, serviços oferecidos e documentos',
    enUs: 'Business profile, offered services, and documents',
  );

  String get providerManageTabProfile => _t(
    esMx: 'Perfil',
    ptBr: 'Cadastro',
    enUs: 'Profile',
  );

  String get providerManageTabServices => _t(
    esMx: 'Servicios',
    ptBr: 'Serviços',
    enUs: 'Services',
  );

  String get providerManageTabDocuments => _t(
    esMx: 'Documentos',
    ptBr: 'Documentos',
    enUs: 'Documents',
  );

  String get providerStatusIncomplete => _t(
    esMx: 'Incompleto',
    ptBr: 'Incompleto',
    enUs: 'Incomplete',
  );

  String get providerStatusUnderReview => _t(
    esMx: 'En revisión',
    ptBr: 'Em análise',
    enUs: 'Under review',
  );

  String get providerStatusActive => _t(
    esMx: 'Aprobado / Activo',
    ptBr: 'Aprovado / Ativo',
    enUs: 'Approved / Active',
  );

  String get providerStatusRefused => _t(
    esMx: 'Rechazado',
    ptBr: 'Recusado',
    enUs: 'Refused',
  );

  String get providerStatusSuspended => _t(
    esMx: 'Suspendido',
    ptBr: 'Suspenso',
    enUs: 'Suspended',
  );

  String get providerStatusBlocked => _t(
    esMx: 'Bloqueado',
    ptBr: 'Bloqueado',
    enUs: 'Blocked',
  );

  String get providerDocStatusPending => _t(
    esMx: 'Pendiente',
    ptBr: 'Pendente',
    enUs: 'Pending',
  );

  String get providerDocStatusApproved => _t(
    esMx: 'Aprobado',
    ptBr: 'Aprovado',
    enUs: 'Approved',
  );

  String get providerDocStatusRejected => _t(
    esMx: 'Rechazado',
    ptBr: 'Rejeitado',
    enUs: 'Rejected',
  );

  String get providerDocStatusMissing => _t(
    esMx: 'No enviado',
    ptBr: 'Não enviado',
    enUs: 'Not uploaded',
  );

  String get providerManageSaveButton => _t(
    esMx: 'Guardar cambios',
    ptBr: 'Salvar alterações',
    enUs: 'Save changes',
  );

  String get providerManageSavingButton => _t(
    esMx: 'Guardando...',
    ptBr: 'Salvando...',
    enUs: 'Saving...',
  );

  String get providerManageUpdatedSuccess => _t(
    esMx: 'Datos del proveedor actualizados.',
    ptBr: 'Dados do fornecedor atualizados.',
    enUs: 'Provider details updated.',
  );

  String get providerManageAddServiceButton => _t(
    esMx: 'Agregar servicio',
    ptBr: 'Adicionar serviço',
    enUs: 'Add service',
  );

  String get providerManageNoServices => _t(
    esMx: 'Aún no tienes servicios agregados.',
    ptBr: 'Você ainda não adicionou serviços.',
    enUs: 'You have not added any services yet.',
  );

  String get providerManageAllServicesAdded => _t(
    esMx: 'Ya agregaste todos los servicios disponibles del catálogo.',
    ptBr: 'Você já adicionou todos os serviços disponíveis do catálogo.',
    enUs: 'You have already added all available catalog services.',
  );

  String get providerManageServiceAddedSuccess => _t(
    esMx: 'Servicio agregado correctamente.',
    ptBr: 'Serviço adicionado com sucesso.',
    enUs: 'Service added successfully.',
  );

  String get providerManageServiceRemovedSuccess => _t(
    esMx: 'Servicio eliminado correctamente.',
    ptBr: 'Serviço removido com sucesso.',
    enUs: 'Service removed successfully.',
  );

  String get providerManageRemoveServiceTitle => _t(
    esMx: 'Eliminar servicio',
    ptBr: 'Remover serviço',
    enUs: 'Remove service',
  );

  String providerManageRemoveServiceMessage(String name) => _t(
    esMx: '¿Seguro que deseas quitar "$name" de tus servicios ofrecidos?',
    ptBr: 'Tem certeza de que deseja remover "$name" dos seus serviços oferecidos?',
    enUs: 'Are you sure you want to remove "$name" from your offered services?',
  );

  String get providerManageReuploadAction => _t(
    esMx: 'Reenviar archivo',
    ptBr: 'Reenviar arquivo',
    enUs: 'Re-upload file',
  );

  String get providerManageDocumentUploadedSuccess => _t(
    esMx: 'Documento enviado para revisión.',
    ptBr: 'Documento enviado para análise.',
    enUs: 'Document uploaded for review.',
  );

  String get providerManageRejectionReasonLabel => _t(
    esMx: 'Motivo del rechazo:',
    ptBr: 'Motivo da rejeição:',
    enUs: 'Rejection reason:',
  );

  String get providerManageNoDocuments => _t(
    esMx: 'No hay documentos requeridos para tus servicios actuales.',
    ptBr: 'Não há documentos exigidos para os seus serviços atuais.',
    enUs: 'No documents are required for your current services.',
  );

  String get providerManageLoadError => _t(
    esMx: 'No se pudo cargar tu perfil de proveedor.',
    ptBr: 'Não foi possível carregar seu perfil de fornecedor.',
    enUs: 'Could not load your provider profile.',
  );

  String get providerManageViewDocumentAction => _t(
    esMx: 'Ver archivo',
    ptBr: 'Visualizar arquivo',
    enUs: 'View file',
  );

  String get providerManageViewDocumentError => _t(
    esMx: 'No se pudo cargar el archivo del documento.',
    ptBr: 'Não foi possível carregar o arquivo do documento.',
    enUs: 'Could not load the document file.',
  );

  String get providerManagePdfPreviewHint => _t(
    esMx: 'Archivo PDF adjuntado correctamente.',
    ptBr: 'Arquivo PDF anexado corretamente.',
    enUs: 'PDF file attached successfully.',
  );

  // --- Pet Vaccines ---
  String get petVaccinesTooltip => _t(
    esMx: 'Vacunas',
    ptBr: 'Vacinas',
    enUs: 'Vaccines',
  );

  String get confirmButton => _t(
    esMx: 'Confirmar',
    ptBr: 'Confirmar',
    enUs: 'Confirm',
  );

  String get petVaccinesTitle => _t(
    esMx: 'Cartilla de vacunación',
    ptBr: 'Carteira de vacinas',
    enUs: 'Vaccination card',
  );

  String get petVaccinesAddButton => _t(
    esMx: 'Registrar vacuna',
    ptBr: 'Registrar vacina',
    enUs: 'Add vaccine',
  );

  String get petVaccinesEmptyTitle => _t(
    esMx: 'Aún no hay vacunas registradas',
    ptBr: 'Nenhuma vacina registrada ainda',
    enUs: 'No vaccines recorded yet',
  );

  String get petVaccinesEmptySubtitle => _t(
    esMx: 'Lleva el historial de dosis aplicadas y próximos refuerzos de tu mascota.',
    ptBr: 'Acompanhe o histórico de doses aplicadas e próximos reforços do seu pet.',
    enUs: 'Keep track of applied doses and upcoming booster dates for your pet.',
  );

  String get petVaccineSelectLabel => _t(
    esMx: 'Vacuna *',
    ptBr: 'Vacina *',
    enUs: 'Vaccine *',
  );

  String get petVaccineSelectRequired => _t(
    esMx: 'Selecciona una vacuna del catálogo.',
    ptBr: 'Selecione uma vacina do catálogo.',
    enUs: 'Select a vaccine from the catalog.',
  );

  String get petVaccineAppliedDateLabel => _t(
    esMx: 'Fecha de aplicación',
    ptBr: 'Data da aplicação',
    enUs: 'Applied date',
  );

  String get petVaccineNextDoseDateLabel => _t(
    esMx: 'Próxima dosis (opcional)',
    ptBr: 'Próxima dose (opcional)',
    enUs: 'Next dose (optional)',
  );

  String get petVaccineBatchLabel => _t(
    esMx: 'Lote (opcional)',
    ptBr: 'Lote (opcional)',
    enUs: 'Batch number (optional)',
  );

  String get petVaccineAppliedByLabel => _t(
    esMx: 'Veterinario / clínica (opcional)',
    ptBr: 'Veterinário / clínica (opcional)',
    enUs: 'Veterinarian / clinic (optional)',
  );

  String get petVaccineNotesLabel => _t(
    esMx: 'Observaciones (opcional)',
    ptBr: 'Observações (opcional)',
    enUs: 'Notes (optional)',
  );

  String get petVaccineSaveButton => _t(
    esMx: 'Guardar vacuna',
    ptBr: 'Salvar vacina',
    enUs: 'Save vaccine',
  );

  String get petVaccineAddedSuccess => _t(
    esMx: 'Vacuna registrada correctamente.',
    ptBr: 'Vacina registrada com sucesso.',
    enUs: 'Vaccine recorded successfully.',
  );

  String get petVaccineDeletedSuccess => _t(
    esMx: 'Vacuna eliminada.',
    ptBr: 'Vacina removida.',
    enUs: 'Vaccine removed.',
  );

  String get petVaccineDeleteTitle => _t(
    esMx: 'Eliminar vacuna',
    ptBr: 'Remover vacina',
    enUs: 'Remove vaccine',
  );

  String petVaccineDeleteMessage(String name) => _t(
    esMx: '¿Deseas eliminar el registro de "$name"?',
    ptBr: 'Deseja remover o registro de "$name"?',
    enUs: 'Do you want to remove the "$name" record?',
  );

  String get petVaccineNoCatalog => _t(
    esMx: 'No hay vacunas disponibles en el catálogo.',
    ptBr: 'Não há vacinas disponíveis no catálogo.',
    enUs: 'No vaccines available in the catalog.',
  );

  String get petVaccinePickDateHint => _t(
    esMx: 'Seleccionar fecha',
    ptBr: 'Selecionar data',
    enUs: 'Select date',
  );

  String get petVaccineClearDate => _t(
    esMx: 'Limpiar',
    ptBr: 'Limpar',
    enUs: 'Clear',
  );

  String get petVaccinePickerTitle => _t(
    esMx: 'Seleccionar vacuna',
    ptBr: 'Selecionar vacina',
    enUs: 'Select vaccine',
  );

  String get petVaccinePickerPlaceholder => _t(
    esMx: 'Toca para elegir una vacuna',
    ptBr: 'Toque para escolher uma vacina',
    enUs: 'Tap to choose a vaccine',
  );

  String get petVaccineSearchHint => _t(
    esMx: 'Buscar vacuna por nombre o código...',
    ptBr: 'Buscar vacina por nome ou código...',
    enUs: 'Search vaccine by name or code...',
  );

  String get petVaccineSearchEmpty => _t(
    esMx: 'Ninguna vacuna coincide con tu búsqueda.',
    ptBr: 'Nenhuma vacina encontrada para a busca.',
    enUs: 'No vaccines match your search.',
  );

  String get petVaccineMandatoryBadge => _t(
    esMx: 'Recomendada',
    ptBr: 'Obrigatória',
    enUs: 'Mandatory',
  );

  String petVaccineValidityLabel(int days) => _t(
    esMx: 'Validez: $days días',
    ptBr: 'Validade: $days dias',
    enUs: 'Validity: $days days',
  );

  // --- Register / Signup ---
  String get registerTitle => _t(
    esMx: 'Crear cuenta',
    ptBr: 'Criar conta',
    enUs: 'Create account',
  );

  String get registerSubtitle => _t(
    esMx: 'Regístrate para gestionar tus mascotas y encontrar servicios pet.',
    ptBr: 'Cadastre-se para gerenciar seus pets e encontrar serviços pet.',
    enUs: 'Sign up to manage your pets and discover pet services.',
  );

  String get fullNameLabel => _t(
    esMx: 'Nombre completo',
    ptBr: 'Nome completo',
    enUs: 'Full name',
  );

  String get fullNameHint => _t(
    esMx: 'Ej.: Ana García',
    ptBr: 'Ex.: Ana Silva',
    enUs: 'e.g., Jane Doe',
  );

  String get fullNameRequired => _t(
    esMx: 'Ingresa tu nombre.',
    ptBr: 'Informe seu nome.',
    enUs: 'Enter your name.',
  );

  String get confirmPasswordLabel => _t(
    esMx: 'Confirmar contraseña',
    ptBr: 'Confirmar senha',
    enUs: 'Confirm password',
  );

  String get passwordMinLength => _t(
    esMx: 'La contraseña debe tener al menos 8 caracteres.',
    ptBr: 'A senha deve ter pelo menos 8 caracteres.',
    enUs: 'Password must be at least 8 characters.',
  );

  String get passwordMismatch => _t(
    esMx: 'Las contraseñas no coinciden.',
    ptBr: 'As senhas não conferem.',
    enUs: 'Passwords do not match.',
  );

  String get registerButton => _t(
    esMx: 'Crear cuenta',
    ptBr: 'Criar conta',
    enUs: 'Create account',
  );

  String get registering => _t(
    esMx: 'Creando cuenta...',
    ptBr: 'Criando conta...',
    enUs: 'Creating account...',
  );

  String get alreadyHaveAccountPrompt => _t(
    esMx: '¿Ya tienes una cuenta?',
    ptBr: 'Já tem uma conta?',
    enUs: 'Already have an account?',
  );

  String get registerGenericError => _t(
    esMx: 'No se pudo crear la cuenta. Intenta nuevamente.',
    ptBr: 'Não foi possível criar a conta. Tente novamente.',
    enUs: 'Could not create account. Please try again.',
  );

  String get registerPartnerCodeLabel => _t(
    esMx: 'Código del socio (opcional)',
    ptBr: 'Código do parceiro (opcional)',
    enUs: 'Partner code (optional)',
  );

  // --- Email Verification ---
  String get verifyEmailTitle => _t(
    esMx: 'Verifica tu correo',
    ptBr: 'Verifique seu e-mail',
    enUs: 'Verify your email',
  );

  String verifyEmailDescription(String email) => _t(
    esMx:
        'Enviamos un enlace de verificación a $email. Abre el correo y haz clic en el enlace para activar tu cuenta.',
    ptBr:
        'Enviamos um link de verificação para $email. Abra seu e-mail e clique no link para ativar sua conta.',
    enUs:
        'We sent a verification link to $email. Open your email and tap the link to activate your account.',
  );

  String get verifyEmailCheckButton => _t(
    esMx: 'Ya verifiqué mi correo',
    ptBr: 'Já verifiquei meu e-mail',
    enUs: 'I have verified my email',
  );

  String get verifyEmailChecking => _t(
    esMx: 'Verificando...',
    ptBr: 'Verificando...',
    enUs: 'Checking...',
  );

  String get verifyEmailNotVerifiedYet => _t(
    esMx:
        'Tu correo aún no ha sido verificado. Revisa tu bandeja de entrada o spam.',
    ptBr:
        'Seu e-mail ainda não foi verificado. Verifique sua caixa de entrada ou spam.',
    enUs:
        'Your email has not been verified yet. Check your inbox or spam folder.',
  );

  String get verifyEmailResendButton => _t(
    esMx: 'Reenviar correo',
    ptBr: 'Reenviar e-mail',
    enUs: 'Resend email',
  );

  String get verifyEmailResending => _t(
    esMx: 'Reenviando...',
    ptBr: 'Reenviando...',
    enUs: 'Resending...',
  );

  String get verifyEmailResentSuccess => _t(
    esMx: 'Correo de verificación reenviado.',
    ptBr: 'E-mail de verificação reenviado.',
    enUs: 'Verification email resent.',
  );

  String get verifyEmailUseAnotherAccount => _t(
    esMx: 'Salir y usar otra cuenta',
    ptBr: 'Sair e usar outra conta',
    enUs: 'Sign out and use another account',
  );

  // --- Forgot Password ---
  String get forgotPasswordTitle => _t(
    esMx: 'Restablecer contraseña',
    ptBr: 'Redefinir senha',
    enUs: 'Reset password',
  );

  String get forgotPasswordSubtitle => _t(
    esMx:
        'Ingresa tu correo y te enviaremos un enlace para crear una nueva contraseña desde la web.',
    ptBr:
        'Informe seu e-mail e enviaremos um link para você criar uma nova senha pela web.',
    enUs:
        'Enter your email and we will send you a link to create a new password on the web.',
  );

  String get forgotPasswordSendButton => _t(
    esMx: 'Enviar enlace',
    ptBr: 'Enviar link',
    enUs: 'Send reset link',
  );

  String get forgotPasswordSending => _t(
    esMx: 'Enviando...',
    ptBr: 'Enviando...',
    enUs: 'Sending...',
  );

  String get forgotPasswordSentTitle => _t(
    esMx: 'Enlace enviado',
    ptBr: 'Link enviado',
    enUs: 'Reset link sent',
  );

  String forgotPasswordSentDescription(String email) => _t(
    esMx:
        'Enviamos un enlace de recuperación a $email. Abre el correo y haz clic en el enlace para definir tu nueva contraseña.',
    ptBr:
        'Enviamos um link de recuperação para $email. Abra seu e-mail e clique no link para definir sua nova senha.',
    enUs:
        'We sent a recovery link to $email. Open your email and follow the link to set your new password.',
  );

  String get forgotPasswordBackToLogin => _t(
    esMx: 'Volver al inicio de sesión',
    ptBr: 'Voltar ao login',
    enUs: 'Back to sign in',
  );

  String get forgotPasswordResendButton => _t(
    esMx: 'Reenviar enlace',
    ptBr: 'Reenviar link',
    enUs: 'Resend link',
  );

  String get forgotPasswordGenericError => _t(
    esMx: 'No se pudo enviar el enlace. Intenta nuevamente.',
    ptBr: 'Não foi possível enviar o link. Tente novamente.',
    enUs: 'Could not send the reset link. Please try again.',
  );

  // --- Explore Providers ---
  String get exploreSearchHint => _t(
    esMx: 'Buscar por servicio o proveedor...',
    ptBr: 'Buscar por serviço ou fornecedor...',
    enUs: 'Search by service or provider...',
  );

  String get exploreFiltersTitle => _t(
    esMx: 'Filtros',
    ptBr: 'Filtros',
    enUs: 'Filters',
  );

  String get exploreAllFilter => _t(
    esMx: 'Todos',
    ptBr: 'Todos',
    enUs: 'All',
  );

  String get exploreModalityLabel => _t(
    esMx: 'Modalidad',
    ptBr: 'Modalidade',
    enUs: 'Modality',
  );

  String get exploreProviderTypeLabel => _t(
    esMx: 'Tipo de proveedor',
    ptBr: 'Tipo de fornecedor',
    enUs: 'Provider type',
  );

  String get exploreSortLabel => _t(
    esMx: 'Ordenar por',
    ptBr: 'Ordenar por',
    enUs: 'Sort by',
  );

  String get exploreSortRelevance => _t(
    esMx: 'Relevancia',
    ptBr: 'Relevância',
    enUs: 'Relevance',
  );

  String get exploreSortRating => _t(
    esMx: 'Mejor valorados',
    ptBr: 'Melhor avaliados',
    enUs: 'Top rated',
  );

  String get exploreSortDistance => _t(
    esMx: 'Más cercanos',
    ptBr: 'Mais próximos',
    enUs: 'Nearest',
  );

  String get exploreSortName => _t(
    esMx: 'Nombre (A-Z)',
    ptBr: 'Nome (A-Z)',
    enUs: 'Name (A-Z)',
  );

  String get exploreRadiusLabel => _t(
    esMx: 'Radio máximo',
    ptBr: 'Raio máximo',
    enUs: 'Max radius',
  );

  String get exploreClearFilters => _t(
    esMx: 'Limpiar',
    ptBr: 'Limpar',
    enUs: 'Clear',
  );

  String get exploreApplyFilters => _t(
    esMx: 'Aplicar',
    ptBr: 'Aplicar',
    enUs: 'Apply',
  );

  String get exploreUrgentFilter => _t(
    esMx: 'Urgente',
    ptBr: 'Urgente',
    enUs: 'Urgent',
  );

  String get exploreAvailableOnlyFilter => _t(
    esMx: 'Solo disponibles',
    ptBr: 'Somente disponíveis',
    enUs: 'Available only',
  );

  String get exploreMinRatingLabel => _t(
    esMx: 'Calificación mínima',
    ptBr: 'Classificação mínima',
    enUs: 'Minimum rating',
  );

  String get explorePetFilterLabel => _t(
    esMx: 'Filtrar por mascota (opcional)',
    ptBr: 'Filtrar por pet (opcional)',
    enUs: 'Filter by pet (optional)',
  );

  String get explorePetFilterNone => _t(
    esMx: 'Sin filtro',
    ptBr: 'Sem filtro',
    enUs: 'No filter',
  );

  String get exploreRemoteNoLocationHint => _t(
    esMx: 'Los servicios remotos no utilizan ubicación ni distancia.',
    ptBr: 'Serviços remotos não utilizam localização nem distância.',
    enUs: 'Remote services do not use location or distance.',
  );

  String get exploreAvailableNowBadge => _t(
    esMx: 'Disponible ahora',
    ptBr: 'Disponível agora',
    enUs: 'Available now',
  );

  String get providerDetailTeamTitle => _t(
    esMx: 'Profesionales del equipo',
    ptBr: 'Profissionais da equipe',
    enUs: 'Team professionals',
  );

  String get providerDetailPrivacyNote => _t(
    esMx:
        'Teléfono, chat y dirección exacta se muestran después de que el proveedor desbloquee tu solicitud.',
    ptBr:
        'Telefone, chat e endereço exato ficam visíveis após o fornecedor desbloquear sua solicitação.',
    enUs:
        'Phone, chat, and exact address are revealed after the provider unlocks your request.',
  );

  String get providerMemberRoleOwner => _t(
    esMx: 'Responsable',
    ptBr: 'Responsável',
    enUs: 'Owner',
  );

  String get serviceRequestsTitle => _t(
    esMx: 'Solicitudes',
    ptBr: 'Solicitações',
    enUs: 'Requests',
  );

  String get serviceRequestsEmptyTitle => _t(
    esMx: 'Aún no tienes solicitudes',
    ptBr: 'Você ainda não tem solicitações',
    enUs: 'No service requests yet',
  );

  String get serviceRequestsEmptySubtitle => _t(
    esMx:
        'Crea una publicación, solicita una urgencia o elige un proveedor en Explorar.',
    ptBr:
        'Crie uma publicação, peça uma urgência ou escolha um fornecedor em Explorar.',
    enUs:
        'Create a publication, request urgent help, or pick a provider in Explore.',
  );

  String get serviceRequestsNewButton => _t(
    esMx: 'Nueva solicitud',
    ptBr: 'Nova solicitação',
    enUs: 'New request',
  );

  String get serviceRequestCreateTitle => _t(
    esMx: 'Solicitar servicio',
    ptBr: 'Solicitar serviço',
    enUs: 'Request service',
  );

  String get serviceRequestHiringModeLabel => _t(
    esMx: 'Tipo de contratación',
    ptBr: 'Forma de contratação',
    enUs: 'Hiring mode',
  );

  String get serviceRequestModeDirect => _t(
    esMx: 'Búsqueda directa',
    ptBr: 'Busca direta',
    enUs: 'Direct search',
  );

  String get serviceRequestModePublication => _t(
    esMx: 'Publicación',
    ptBr: 'Publicação',
    enUs: 'Publication',
  );

  String get serviceRequestModeUrgent => _t(
    esMx: 'Urgente',
    ptBr: 'Urgente',
    enUs: 'Urgent',
  );

  String get serviceRequestScheduledBadge => _t(
    esMx: 'Programada',
    ptBr: 'Programada',
    enUs: 'Scheduled',
  );

  String get serviceRequestUrgentSwitchTitle => _t(
    esMx: 'Lo necesito para hoy (Urgente)',
    ptBr: 'Preciso para hoje (Urgente)',
    enUs: 'I need it today (Urgent)',
  );

  String get serviceRequestUrgentSwitchSubtitle => _t(
    esMx: 'Se envía de inmediato, sin fecha ni hora programada.',
    ptBr: 'Enviada de imediato, sem agendamento de dia e hora.',
    enUs: 'Sent immediately, without scheduled date or time.',
  );

  String get serviceRequestScheduledSwitchSubtitle => _t(
    esMx: 'Solicitud programada: elige el día y la hora deseados.',
    ptBr: 'Solicitação programada: escolha o dia e a hora desejados.',
    enUs: 'Scheduled request: choose your preferred date and time.',
  );

  String get serviceRequestModalityEither => _t(
    esMx: 'A domicilio o en local',
    ptBr: 'Em domicílio ou no local',
    enUs: 'At home or on site',
  );

  String get serviceRequestPetSection => _t(
    esMx: 'Mascota',
    ptBr: 'Pet',
    enUs: 'Pet',
  );

  String get serviceRequestSinglePetHint => _t(
    esMx:
        'Cada solicitud incluye una sola mascota. Para dos mascotas, crea dos solicitudes.',
    ptBr:
        'Cada solicitação inclui um único pet. Para dois pets, crie duas solicitações.',
    enUs:
        'Each request includes a single pet. For two pets, create two requests.',
  );

  String get serviceRequestNoPetsHint => _t(
    esMx: 'Registra una mascota primero para crear una solicitud.',
    ptBr: 'Cadastre um pet primeiro para criar uma solicitação.',
    enUs: 'Register a pet first to create a request.',
  );

  String get serviceRequestServiceSection => _t(
    esMx: 'Servicio',
    ptBr: 'Serviço',
    enUs: 'Service',
  );

  String get serviceRequestModalitySection => _t(
    esMx: 'Modalidad',
    ptBr: 'Modalidade',
    enUs: 'Modality',
  );

  String get serviceRequestDateTimeSection => _t(
    esMx: 'Día y hora',
    ptBr: 'Dia e hora',
    enUs: 'Date & time',
  );

  String get serviceRequestDateLabel => _t(
    esMx: 'Seleccionar fecha',
    ptBr: 'Selecionar data',
    enUs: 'Select date',
  );

  String get serviceRequestTimeLabel => _t(
    esMx: 'Seleccionar hora',
    ptBr: 'Selecionar hora',
    enUs: 'Select time',
  );

  String get serviceRequestUrgentNoScheduleHint => _t(
    esMx: 'En modo urgencia la atención es inmediata, sin fecha programada.',
    ptBr: 'No modo urgência o atendimento é imediato, sem agendamento de dia e hora.',
    enUs: 'In urgent mode service is immediate, without scheduled date/time.',
  );

  String get serviceRequestAddressSection => _t(
    esMx: 'Dirección de atención',
    ptBr: 'Endereço de atendimento',
    enUs: 'Service address',
  );

  String get serviceRequestAddAddressButton => _t(
    esMx: 'Nueva dirección',
    ptBr: 'Novo endereço',
    enUs: 'New address',
  );

  String get serviceRequestNoAddressesHint => _t(
    esMx: 'Agrega una dirección para servicios a domicilio.',
    ptBr: 'Adicione um endereço para serviços em domicílio.',
    enUs: 'Add an address for at-home services.',
  );

  String get serviceRequestDescriptionSection => _t(
    esMx: 'Describe lo que necesitas',
    ptBr: 'Descreva o que você precisa',
    enUs: 'Describe what you need',
  );

  String get serviceRequestDescriptionHint => _t(
    esMx: 'Detalles del servicio, cuidados especiales o comportamiento de tu mascota...',
    ptBr: 'Detalhes do serviço, cuidados especiais ou comportamento do seu pet...',
    enUs: 'Service details, special care, or pet behavior...',
  );

  String get serviceRequestDescriptionValidation => _t(
    esMx: 'Escribe al menos 5 caracteres describiendo lo que necesitas.',
    ptBr: 'Escreva ao menos 5 caracteres descrevendo o que você precisa.',
    enUs: 'Write at least 5 characters describing what you need.',
  );

  String get serviceRequestSubmitButton => _t(
    esMx: 'Enviar solicitud',
    ptBr: 'Enviar solicitação',
    enUs: 'Send request',
  );

  String get serviceRequestCreatedMessage => _t(
    esMx: '¡Solicitud enviada con éxito!',
    ptBr: 'Solicitação enviada com sucesso!',
    enUs: 'Service request sent successfully!',
  );

  String get serviceRequestCancelButton => _t(
    esMx: 'Cancelar solicitud',
    ptBr: 'Cancelar solicitação',
    enUs: 'Cancel request',
  );

  String get fieldRequired => _t(
    esMx: 'Campo obligatorio.',
    ptBr: 'Campo obrigatório.',
    enUs: 'Required field.',
  );

  String get saveButton => _t(
    esMx: 'Guardar',
    ptBr: 'Salvar',
    enUs: 'Save',
  );

  String get serviceRequestCancelConfirmTitle => _t(
    esMx: '¿Cancelar solicitud?',
    ptBr: 'Cancelar solicitação?',
    enUs: 'Cancel request?',
  );

  String get serviceRequestCancelConfirmBody => _t(
    esMx: 'Esta acción cancelará tu solicitud abierta.',
    ptBr: 'Esta ação cancelará sua solicitação em aberto.',
    enUs: 'This action will cancel your open request.',
  );

  String get serviceRequestCancelledMessage => _t(
    esMx: 'Solicitud cancelada.',
    ptBr: 'Solicitação cancelada.',
    enUs: 'Request cancelled.',
  );

  String get providerDetailRequestServiceButton => _t(
    esMx: 'Solicitar servicio',
    ptBr: 'Solicitar serviço',
    enUs: 'Request service',
  );

  String serviceRequestStatusLabel(String status) => switch (status) {
    'open' => _t(esMx: 'Abierta', ptBr: 'Aberta', enUs: 'Open'),
    'matched' => _t(esMx: 'Aceptada', ptBr: 'Aceita', enUs: 'Matched'),
    'in_progress' => _t(esMx: 'En curso', ptBr: 'Em andamento', enUs: 'In progress'),
    'completed' => _t(esMx: 'Finalizada', ptBr: 'Concluída', enUs: 'Completed'),
    'cancelled' => _t(esMx: 'Cancelada', ptBr: 'Cancelada', enUs: 'Cancelled'),
    'expired' => _t(esMx: 'Expirada', ptBr: 'Expirada', enUs: 'Expired'),
    _ => status,
  };

  String get exploreEmptyTitle => _t(
    esMx: 'No se encontraron proveedores',
    ptBr: 'Nenhum fornecedor encontrado',
    enUs: 'No providers found',
  );

  String get exploreEmptySubtitle => _t(
    esMx: 'Intenta cambiar el término de búsqueda o limpiar los filtros.',
    ptBr: 'Tente alterar o termo da busca ou limpar os filtros.',
    enUs: 'Try changing the search term or clearing your filters.',
  );

  String get exploreSponsoredBadge => _t(
    esMx: 'Destacado',
    ptBr: 'Destaque',
    enUs: 'Featured',
  );

  String get exploreNewBadge => _t(
    esMx: 'Nuevo',
    ptBr: 'Novo',
    enUs: 'New',
  );

  String exploreFromPrice(String price) => _t(
    esMx: 'Desde $price',
    ptBr: 'A partir de $price',
    enUs: 'From $price',
  );

  String exploreReviewsCount(int count) => _t(
    esMx: '($count)',
    ptBr: '($count)',
    enUs: '($count)',
  );

  String exploreResponseRate(int percent) => _t(
    esMx: '$percent% resp.',
    ptBr: '$percent% resp.',
    enUs: '$percent% resp.',
  );

  String get exploreLoadMore => _t(
    esMx: 'Cargar más',
    ptBr: 'Carregar mais',
    enUs: 'Load more',
  );

  String get providerDetailTitle => _t(
    esMx: 'Proveedor',
    ptBr: 'Fornecedor',
    enUs: 'Provider',
  );

  String get providerDetailAbout => _t(
    esMx: 'Acerca de',
    ptBr: 'Sobre',
    enUs: 'About',
  );

  String get providerDetailServices => _t(
    esMx: 'Servicios ofrecidos',
    ptBr: 'Serviços oferecidos',
    enUs: 'Services offered',
  );

  String get providerDetailLocations => _t(
    esMx: 'Ubicaciones de atención',
    ptBr: 'Locais de atendimento',
    enUs: 'Service locations',
  );

  String get providerDetailNoServices => _t(
    esMx: 'Este proveedor aún no tiene servicios activos.',
    ptBr: 'Este fornecedor ainda não possui serviços ativos.',
    enUs: 'This provider has no active services yet.',
  );

  String get providerDetailNoLocations => _t(
    esMx: 'Sin ubicaciones físicas registradas.',
    ptBr: 'Nenhum local físico cadastrado.',
    enUs: 'No physical locations registered.',
  );

  String exploreResultsCount(int count) => _t(
    esMx: count == 1 ? '1 proveedor encontrado' : '$count proveedores encontrados',
    ptBr: count == 1
        ? '1 fornecedor encontrado'
        : '$count fornecedores encontrados',
    enUs: count == 1 ? '1 provider found' : '$count providers found',
  );

  String get exploreFavoritesFilter => _t(
    esMx: 'Favoritos',
    ptBr: 'Favoritos',
    enUs: 'Favorites',
  );

  String get favoriteAddTooltip => _t(
    esMx: 'Agregar a favoritos',
    ptBr: 'Adicionar aos favoritos',
    enUs: 'Add to favorites',
  );

  String get favoriteRemoveTooltip => _t(
    esMx: 'Quitar de favoritos',
    ptBr: 'Remover dos favoritos',
    enUs: 'Remove from favorites',
  );

  // --- Profile Editing ---
  String get profileEditTitle => _t(
    esMx: 'Editar perfil',
    ptBr: 'Editar perfil',
    enUs: 'Edit profile',
  );

  String get profileEditAction => _t(
    esMx: 'Editar datos',
    ptBr: 'Editar dados',
    enUs: 'Edit profile',
  );

  String get profilePhoneLabel => _t(
    esMx: 'Teléfono (E.164, opcional)',
    ptBr: 'Telefone (E.164, opcional)',
    enUs: 'Phone (E.164, optional)',
  );

  String get profilePhoneHint => '+525512345678';

  String get profilePhoneInvalid => _t(
    esMx: 'Usa el formato internacional, ej.: +525512345678.',
    ptBr: 'Use o formato internacional, ex.: +5511999999999.',
    enUs: 'Use international format, e.g.: +14155550199.',
  );

  String get profileChangePhoto => _t(
    esMx: 'Cambiar foto',
    ptBr: 'Alterar foto',
    enUs: 'Change photo',
  );

  String get profileRemovePhoto => _t(
    esMx: 'Quitar foto',
    ptBr: 'Remover foto',
    enUs: 'Remove photo',
  );

  String get profileSaveButton => _t(
    esMx: 'Guardar cambios',
    ptBr: 'Salvar alterações',
    enUs: 'Save changes',
  );

  String get profileSaving => _t(
    esMx: 'Guardando...',
    ptBr: 'Salvando...',
    enUs: 'Saving...',
  );

  String get profileUpdatedSuccess => _t(
    esMx: 'Perfil actualizado correctamente.',
    ptBr: 'Perfil atualizado com sucesso.',
    enUs: 'Profile updated successfully.',
  );

  // --- Provider Locations ---
  String get providerManageTabLocations => _t(
    esMx: 'Ubicaciones',
    ptBr: 'Locais',
    enUs: 'Locations',
  );

  String get providerLocationAddButton => _t(
    esMx: 'Agregar ubicación',
    ptBr: 'Adicionar local',
    enUs: 'Add location',
  );

  String get providerLocationEditTitle => _t(
    esMx: 'Editar ubicación',
    ptBr: 'Editar local',
    enUs: 'Edit location',
  );

  String get providerLocationEmptyTitle => _t(
    esMx: 'Sin ubicaciones registradas',
    ptBr: 'Nenhum local cadastrado',
    enUs: 'No locations registered',
  );

  String get providerLocationEmptySubtitle => _t(
    esMx: 'Agrega las direcciones donde atiendes a tus clientes.',
    ptBr: 'Adicione os endereços onde você atende seus clientes.',
    enUs: 'Add the addresses where you serve your clients.',
  );

  String get providerLocationDefaultBadge => _t(
    esMx: 'Principal',
    ptBr: 'Principal',
    enUs: 'Primary',
  );

  String get providerLocationAllDaysBadge => _t(
    esMx: 'Todos los días',
    ptBr: 'Todos os dias',
    enUs: 'All days',
  );

  String get providerLocationNameLabel => _t(
    esMx: 'Nombre de la ubicación *',
    ptBr: 'Nome do local *',
    enUs: 'Location name *',
  );

  String get providerLocationStreetLabel => _t(
    esMx: 'Calle / Avenida *',
    ptBr: 'Rua / Avenida *',
    enUs: 'Street *',
  );

  String get providerLocationNumberLabel => _t(
    esMx: 'Número',
    ptBr: 'Número',
    enUs: 'Number',
  );

  String get providerLocationComplementLabel => _t(
    esMx: 'Complemento',
    ptBr: 'Complemento',
    enUs: 'Suite / Complement',
  );

  String get providerLocationNeighborhoodLabel => _t(
    esMx: 'Colonia / Barrio',
    ptBr: 'Bairro',
    enUs: 'Neighborhood',
  );

  String get providerLocationCityLabel => _t(
    esMx: 'Ciudad *',
    ptBr: 'Cidade *',
    enUs: 'City *',
  );

  String get providerLocationStateLabel => _t(
    esMx: 'Estado / Provincia *',
    ptBr: 'Estado *',
    enUs: 'State *',
  );

  String get providerLocationPostalCodeLabel => _t(
    esMx: 'Código postal *',
    ptBr: 'CEP / Código postal *',
    enUs: 'Postal code *',
  );

  String get providerLocationCountryLabel => _t(
    esMx: 'País *',
    ptBr: 'País *',
    enUs: 'Country *',
  );

  String get providerLocationIsDefaultLabel => _t(
    esMx: 'Definir como ubicación principal',
    ptBr: 'Definir como local principal',
    enUs: 'Set as primary location',
  );

  String get providerLocationAllDaysLabel => _t(
    esMx: 'Atiende todos los días',
    ptBr: 'Atende todos os dias',
    enUs: 'Open all days',
  );

  String get providerLocationSavedSuccess => _t(
    esMx: 'Ubicación guardada correctamente.',
    ptBr: 'Local salvo com sucesso.',
    enUs: 'Location saved successfully.',
  );

  String get providerLocationDeletedSuccess => _t(
    esMx: 'Ubicación eliminada.',
    ptBr: 'Local removido.',
    enUs: 'Location removed.',
  );

  String get providerLocationDeleteTitle => _t(
    esMx: 'Eliminar ubicación',
    ptBr: 'Remover local',
    enUs: 'Remove location',
  );

  String providerLocationDeleteMessage(String name) => _t(
    esMx: '¿Deseas eliminar la ubicación "$name"?',
    ptBr: 'Deseja remover o local "$name"?',
    enUs: 'Do you want to remove location "$name"?',
  );

  // --- Provider Members (Organization only) ---
  String get providerManageTabMembers => _t(
    esMx: 'Equipo',
    ptBr: 'Equipe',
    enUs: 'Team',
  );

  String get providerMemberInviteButton => _t(
    esMx: 'Invitar miembro',
    ptBr: 'Convidar membro',
    enUs: 'Invite member',
  );

  String get providerMemberInviteTitle => _t(
    esMx: 'Invitar miembro al equipo',
    ptBr: 'Convidar membro para a equipe',
    enUs: 'Invite team member',
  );

  String get providerMemberEditTitle => _t(
    esMx: 'Editar miembro',
    ptBr: 'Editar membro',
    enUs: 'Edit member',
  );

  String get providerMemberRoleLabel => _t(
    esMx: 'Rol',
    ptBr: 'Papel',
    enUs: 'Role',
  );

  String get providerMemberRoleManager => _t(
    esMx: 'Gerente (Manager)',
    ptBr: 'Gerente (Manager)',
    enUs: 'Manager',
  );

  String get providerMemberRoleStaff => _t(
    esMx: 'Staff',
    ptBr: 'Staff',
    enUs: 'Staff',
  );

  String get providerMemberLicenseLabel => _t(
    esMx: 'Licencia profesional (opcional)',
    ptBr: 'Registro profissional (opcional)',
    enUs: 'Professional license (optional)',
  );

  String get providerMemberStatusActive => _t(
    esMx: 'Activo',
    ptBr: 'Ativo',
    enUs: 'Active',
  );

  String get providerMemberStatusInactive => _t(
    esMx: 'Inactivo',
    ptBr: 'Inativo',
    enUs: 'Inactive',
  );

  String get providerMemberActivateAction => _t(
    esMx: 'Activar',
    ptBr: 'Ativar',
    enUs: 'Activate',
  );

  String get providerMemberDeactivateAction => _t(
    esMx: 'Inactivar',
    ptBr: 'Inativar',
    enUs: 'Deactivate',
  );

  String get providerMemberEmptyTitle => _t(
    esMx: 'Aún no hay miembros en el equipo',
    ptBr: 'Nenhum membro na equipe ainda',
    enUs: 'No team members yet',
  );

  String get providerMemberEmptySubtitle => _t(
    esMx: 'Invita cuentas para colaborar como Manager o Staff en tu establecimiento.',
    ptBr: 'Convide contas para colaborar como Manager ou Staff no seu estabelecimento.',
    enUs: 'Invite accounts to collaborate as Manager or Staff in your establishment.',
  );

  String get providerMemberPendingInvitationsTitle => _t(
    esMx: 'Invitaciones pendientes',
    ptBr: 'Convites pendentes',
    enUs: 'Pending invitations',
  );

  String get providerMemberInviteSentSuccess => _t(
    esMx: 'Invitación enviada correctamente.',
    ptBr: 'Convite enviado com sucesso.',
    enUs: 'Invitation sent successfully.',
  );

  String get providerMemberUpdatedSuccess => _t(
    esMx: 'Miembro actualizado correctamente.',
    ptBr: 'Membro atualizado com sucesso.',
    enUs: 'Member updated successfully.',
  );

  String get providerMemberInvitationRevokedSuccess => _t(
    esMx: 'Invitación revocada.',
    ptBr: 'Convite revogado.',
    enUs: 'Invitation revoked.',
  );

  String get providerMemberRevokeInviteAction => _t(
    esMx: 'Revocar',
    ptBr: 'Revogar',
    enUs: 'Revoke',
  );

  String get requiredFieldError => _t(
    esMx: 'Este campo es obligatorio.',
    ptBr: 'Este campo é obrigatório.',
    enUs: 'This field is required.',
  );

  String get navProviderRequests => _t(
    esMx: 'Solicitudes',
    ptBr: 'Pedidos',
    enUs: 'Requests',
  );

  String get providerRequestsTitle => _t(
    esMx: 'Pedidos de servicio',
    ptBr: 'Pedidos de serviço',
    enUs: 'Service requests',
  );

  String get providerRequestsEmptyTitle => _t(
    esMx: 'Aún no hay pedidos',
    ptBr: 'Nenhum pedido por enquanto',
    enUs: 'No requests yet',
  );

  String get providerRequestsEmptySubtitle => _t(
    esMx:
        'Cuando lleguen solicitudes directas o publicaciones compatibles con tus servicios, aparecerán aquí.',
    ptBr:
        'Quando chegarem solicitações diretas ou publicações compatíveis com seus serviços, elas aparecerão aqui.',
    enUs:
        'When direct requests or publications matching your services arrive, they will appear here.',
  );

  String get providerRequestsOwnerLabel => _t(
    esMx: 'Dueño',
    ptBr: 'Tutor',
    enUs: 'Owner',
  );

  String get providerRequestsUrgentNowLabel => _t(
    esMx: 'Para hoy · Inmediato',
    ptBr: 'Para hoje · Imediato',
    enUs: 'For today · Immediate',
  );

  String get providerRequestsPrivacyNotice => _t(
    esMx:
        'Los datos de contacto del dueño y la dirección exacta se mostrarán después de desbloquear la solicitud.',
    ptBr:
        'Os dados de contato do tutor e o endereço exato ficam visíveis após o desbloqueio da solicitação.',
    enUs:
        'Owner contact details and exact address are revealed after unlocking the request.',
  );

  String get providerRequestsDetailTitle => _t(
    esMx: 'Detalle del pedido',
    ptBr: 'Detalhes do pedido',
    enUs: 'Request details',
  );

  String get providerRequestsRegionLabel => _t(
    esMx: 'Zona aproximada',
    ptBr: 'Região aproximada',
    enUs: 'Approximate area',
  );
}
