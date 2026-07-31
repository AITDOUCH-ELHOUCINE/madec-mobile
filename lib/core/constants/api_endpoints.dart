class ApiEndpoints {
  // Auth
  static const login = '/auth/login';
  static const refresh = '/auth/refresh';
  static const logout = '/auth/logout';
  static const resetPasswordRequest = '/auth/reset-password/request';
  static const resetPasswordConfirm = '/auth/reset-password/confirm';
  static const changePassword = '/auth/change-password';

  // Users
  static const usersMe = '/users/me';
  static const usersMePlafond = '/users/me/plafond';
  static const usersMeFcmToken = '/users/me/fcm-token';

  // Dashboard
  static const dashboard = '/dashboard';

  // Products / Catalogue
  static const products = '/products';
  static const productsMobile = '/products/mobile';
  static const productsSearch = '/products/search';
  static const productsGammes = '/products/gammes';
  static const productsFamilles = '/products/familles';
  static const productsSousFamilles = '/products/sous-familles';
  static const productsSocietes = '/products/societes';

  // Catalog (mobile categories tree, societes/marques)
  static const catalogCategoriesTree = '/catalog/categories/tree';
  static const catalogSocietes = '/catalog/societes';

  // Orders
  static const orders = '/orders';
  static const ordersMe = '/orders/me';

  // Payment
  static const paymentMethods = '/payment-methods';
  static const cards = '/cards';

  // Settings (admin-editable business rules)
  static const settingsCashFeeRate = '/settings/cash-fee-rate';

  // Banners
  static const banners = '/banners';

  // Notifications
  static const notifications = '/notifications';
  static const notificationsUnreadCount = '/notifications/unread-count';
  static const notificationsReadAll = '/notifications/read-all';

  // Annuaire
  static const annuaire = '/annuaire';
}
