import 'package:flutter/material.dart';
import 'screens/splashscreen.dart';
import 'screens/loginscreen.dart'; // for 401 redirect
import 'services/api.dart'; // for navigatorKey

void main() {
  // Register the login screen factory for 401 redirect
  LoginScreenRedirectProxy.register(() => const LoginScreen());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDAM Smart Management',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      navigatorKey: ApiConfig.navigatorKey,
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
