class StorageKeys {
  static const recentSearches = 'search_recent_terms';
  static const accessToken = 'access_token';
  static const refreshToken = 'refresh_token';
  static const authUser = 'auth_user';
  static const savedLoginMatricule = 'saved_login_matricule';
  /// Legacy key — purged on load/save after email → matricule migration.
  static const savedLoginEmail = 'saved_login_email';
  static const savedLoginPassword = 'saved_login_password';
}

