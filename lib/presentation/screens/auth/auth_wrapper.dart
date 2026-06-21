import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import '../main_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    if (authState.status == AuthStatus.authenticated) {
      return const MainScreen();
    } else if (authState.status == AuthStatus.unauthenticated ||
        authState.status == AuthStatus.signedUp ||
        authState.status == AuthStatus.error) {
      return const LoginScreen();
    } else {
      // initial / loading
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
  }
}
