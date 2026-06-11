class RouteNames {
  RouteNames._();

  // Auth
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String roleSelection = '/role-selection';

  // Main shell
  static const String home = '/home';
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String bookings = '/bookings';
  static const String profile = '/profile';

  // Properties
  static const String propertyList = '/properties';
  static const String propertyDetail = '/properties/:id';
  static const String propertyFilter = '/properties/filter';
  static const String addProperty = '/properties/add';
  static const String editProperty = '/properties/:id/edit';

  // Bookings
  static const String bookingCreate = '/bookings/create/:propertyId';
  static const String bookingDetail = '/bookings/:id';

  // Profile
  static const String editProfile = '/profile/edit';

  // Agent
  static const String agentDashboard = '/agent/dashboard';
  static const String myProperties = '/agent/properties';
  static const String agentAnalytics = '/agent/analytics';
}
