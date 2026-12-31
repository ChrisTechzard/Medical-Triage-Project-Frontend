/// Backend endpoint map (to be confirmed against real OpenAPI).
/// The frontend is currently mock-backed because backend source is unavailable.
/// When backend is ready, wire repository methods to these endpoints.
class ApiEndpoints {
  const ApiEndpoints._();

  // Auth (UNKNOWN in repo - confirm with backend)
  static const String login = '/api/auth/login';
  static const String refresh = '/api/auth/refresh';
  static const String me = '/api/auth/me';

  // Consultations (UNKNOWN - confirm)
  static const String consultations = '/api/consultations';
  static String consultation(String id) => '/api/consultations/$id';

  // Prescriptions (UNKNOWN - confirm)
  static const String prescriptions = '/api/prescriptions';
  static String prescription(String id) => '/api/prescriptions/$id';
  static const String verifyPrescriptionToken = '/api/pharmacy/verify-token';
  static String dispensePrescription(String id) => '/api/prescriptions/$id/dispense';

  // Deliveries (UNKNOWN - confirm)
  static const String deliveries = '/api/deliveries';
  static String delivery(String id) => '/api/deliveries/$id';
}
