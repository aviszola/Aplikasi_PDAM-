// lib/services/api_config.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String baseUrl = 'https://learn.smktelkom-mlg.sch.id/pdam';

  // ⚠️ GANTI DENGAN owner_token ANDA YANG VALID (dari Postman Register App Owners)
  static const String appKey = '995d47b5f6081c680819a62f38e10ffda2455816';

  // Global navigator key for 401 redirect
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Handle 401: clear token + redirect to login
  static void _handleUnauthorized() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return; // already logged out, prevent loop

    await prefs.remove('token');
    await prefs.remove('role');
    debugPrint('🚫 Token expired — logged out, redirecting to login');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentContext;
      if (context != null) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const _LoginRedirect()),
          (route) => false,
        );
      }
    });
  }

  static Dio getDio() {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!options.path.contains('/app-owners')) {
            options.headers['app-key'] = appKey;
          }

          final prefs = await SharedPreferences.getInstance();
          final String? token = prefs.getString('token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          debugPrint('REQUEST[${options.method}] ${options.path}');
          debugPrint('Headers: ${options.headers}');
          if (options.data != null) debugPrint('Body: ${options.data}');

          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint(
            'RESPONSE[${response.statusCode}] ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint(
            'ERROR[${e.response?.statusCode}] ${e.requestOptions.path}',
          );
          debugPrint('Message: ${e.message}');
          if (e.response?.data != null) {
            debugPrint('Data error: ${e.response?.data}');
          }

          // AUTO-LOGOUT ON 401 UNAUTHORIZED
          if (e.response?.statusCode == 401) {
            _handleUnauthorized();
          }

          // AUTO-LOGOUT ON 404 FOR PROFILE ENDPOINTS (admin/customer deleted)
          if (e.response?.statusCode == 404) {
            final path = e.requestOptions.path;
            if (path.endsWith('/admins/me') || path.endsWith('/customers/me')) {
              _handleUnauthorized();
            }
          }

          return handler.next(e);
        },
      ),
    );

    return dio;
  }
}

/// Minimal login redirect screen shown after 401
class _LoginRedirect extends StatelessWidget {
  const _LoginRedirect();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi berakhir. Silakan login kembali.'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
    return const _LoginScreenRedirect();
  }
}

/// Redirect to login screen after 401
class _LoginScreenRedirect extends StatelessWidget {
  const _LoginScreenRedirect();

  @override
  Widget build(BuildContext context) {
    // Use a named route or directly rebuild MaterialApp's home
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) {
            // Dynamically import the login screen — avoids circular import
            return _buildLoginScreen();
          },
        ),
        (route) => false,
      );
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }

  /// Build the actual login screen using dynamic class loading pattern
  Widget _buildLoginScreen() {
    // This class is registered in main.dart and will be replaced
    // at build-time. This avoids any circular import issue.
    return LoginScreenRedirectProxy.create();
  }
}

/// Proxy class — registered in main.dart to redirect to actual LoginScreen
class LoginScreenRedirectProxy {
  static Widget Function()? _factory;

  static void register(Widget Function() factory) {
    _factory = factory;
  }

  static Widget create() {
    if (_factory != null) return _factory!();
    // Fallback: show retry button if LoginScreen is not registered
    return const _FallbackScreen();
  }
}

class _FallbackScreen extends StatelessWidget {
  const _FallbackScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 48,
              color: Color(0xFF007DF1),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sesi berakhir',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan login kembali untuk melanjutkan.',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => LoginScreenRedirectProxy.create(),
                ),
                (route) => false,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007DF1),
              ),
              child: const Text(
                'Ke Halaman Login',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
