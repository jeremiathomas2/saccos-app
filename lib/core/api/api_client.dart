import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Base URL for the Laravel API. Override at build/run time:
///   flutter run --dart-define=API_BASE_URL=https://your-domain.com
/// The default targets this dev machine's LAN IP so physical devices on the
/// same Wi-Fi can reach `php artisan serve --host=0.0.0.0`. For the Android
/// emulator use: flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.118.126:8000',
);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: '$kApiBaseUrl/api/v1',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json'},
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      final token = ref.read(authTokenProvider);
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    },
    onError: (error, handler) {
      // 401 handling is performed by the session layer via refreshSession().
      return handler.next(error);
    },
  ));

  return dio;
});

/// Holds the raw bearer token; persisted by the session notifier.
final authTokenProvider = StateProvider<String?>((ref) => null);
