/// Definição centralizada de rotas do Dogme App (padrão Compass App).
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';

  // Rotas de Proprietário de Pet
  static const home = '/';
  static String exploreProvider(String providerId) =>
      '/explore/providers/$providerId';
  static String exploreProviderRequest(String providerId) =>
      '/explore/providers/$providerId/request';
  static const pets = '/pets';
  static const petCreate = '/pets/new';
  static String petEdit(String petId) => '/pets/$petId/edit';
  static String petInvite(String petId) => '/pets/$petId/invite';
  static String petVaccines(String petId) => '/pets/$petId/vaccines';
  static const bookings = '/bookings';
  static const bookingCreate = '/bookings/new';

  // Rotas de Fornecedor / Prestador
  static const providerRegister = '/provider/register';
  static const providerDashboard = '/provider/dashboard';
  static const providerRequests = '/provider/requests';
  static const providerSchedule = '/provider/schedule';
  static const providerServices = '/provider/services';

  // Rotas compartilhadas entre os dois modos
  static const menu = '/menu';
  static const profile = '/menu/profile';
  static const profilePartners = '/menu/profile/partners';
  static const notifications = '/notifications';

  static bool isPetOwnerOnlyRoute(String location) {
    return location == home ||
        location.startsWith('/explore/') ||
        location == pets ||
        location.startsWith('$pets/') ||
        location == bookings ||
        location.startsWith('$bookings/');
  }

  static bool isProviderOnlyRoute(String location) {
    if (location == providerRegister) return false;
    return location.startsWith('/provider');
  }
}
