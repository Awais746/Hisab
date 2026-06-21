import 'package:expense_tracker/presentation/screens/main_screen.dart'
    show MainScreen;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'auth/auth_wrapper.dart';
import '../../core/utils/responsive_utils.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    // Ensure navigation happens after the first frame to avoid provider conflicts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateToNextScreen();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateToNextScreen() async {
    debugPrint('[Splash] Starting auth status check...');
    try {
      // Give auth check a timeout to prevent staying stuck
      await Future.wait([
        ref
            .read(authNotifierProvider.notifier)
            .checkAuthStatus()
            .timeout(
              const Duration(seconds: 5),
              onTimeout: () =>
                  debugPrint('[Splash] Auth check timed out after 5s'),
            ),
        Future.delayed(const Duration(seconds: 3)),
      ]);
    } catch (e, stack) {
      debugPrint('[Splash] Critical error during auth check: $e');
      debugPrint(stack.toString());
    }

    if (!mounted) return;

    final authState = ref.read(authNotifierProvider);
    debugPrint('[Splash] Auth check completed. Status: ${authState.status}');

    if (authState.status == AuthStatus.authenticated) {
      debugPrint('[Splash] Navigating to MainScreen');
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
    } else {
      debugPrint('[Splash] Navigating to AuthWrapper');
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const AuthWrapper()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/logo.png', width: 150.w, height: 150.w),
                SizedBox(height: 20.h),
                Text(
                  'Expense Tracker',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
