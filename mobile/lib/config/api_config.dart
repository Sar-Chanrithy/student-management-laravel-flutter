/// Central API configuration for the Student Management System.
///
/// For Android Emulator, use:
///   http://10.0.2.2:8000/api
///
/// For a physical Android phone on the same Wi-Fi, replace with your computer's
/// local IPv4 address (check with `ipconfig` on Windows):
///   http://192.168.1.X:8000/api
///
/// You can also override this at run time without editing code:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.25:8000/api
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const Duration timeout = Duration(seconds: 15);
}
