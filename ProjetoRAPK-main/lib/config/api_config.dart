class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: '',
  );

  static const String authType = String.fromEnvironment(
    'API_AUTH_TYPE',
    defaultValue: 'none',
  );

  static const int requestTimeout = int.fromEnvironment(
    'API_REQUEST_TIMEOUT',
    defaultValue: 30,
  );

  static const bool debugMode = bool.fromEnvironment(
    'API_DEBUG_MODE',
    defaultValue: true,
  );

  static const String endpointCreateCert = '/api/certificates';
  static const String endpointSearch = '/api/certificates/search';
  static const String endpointByCompany = '/api/certificates/company';
  static const String endpointGetCert = '/api/certificates';
  static const String endpointCompanies = '/api/companies';
  static const String endpointHealth = '/health';
}
