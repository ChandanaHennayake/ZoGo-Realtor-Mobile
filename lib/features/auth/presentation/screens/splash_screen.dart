import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:zogo_realtor/core/constants/api_constants.dart';
import 'package:zogo_realtor/core/storage/secure_storage_service.dart';
import 'package:zogo_realtor/features/auth/presentation/screens/get_started_screen.dart';
import 'package:zogo_realtor/features/home/presentation/screens/home_screen.dart';
import 'package:zogo_realtor/features/agent/presentation/screens/agent_home_screen.dart';
import 'package:zogo_realtor/features/seller/data/services/seller_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SecureStorageService _secureStorage = SecureStorageService();

  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    try {
      final isLoggedIn = await _secureStorage.isLoggedIn();
      if (isLoggedIn && mounted) {
        final roles = await _secureStorage.getUserRoles();
        if (!mounted) return;
        final isAgent = roles.any((r) => r.trim().toUpperCase() == 'AGT');

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => isAgent
                ? AgentHomeScreen(roles: roles)
                : HomeScreen(
                    roles: roles,
                    onActivateSeller: _activateSeller,
                  ),
          ),
          (route) => false,
        );
        return;
      }
    } catch (_) {
      // In case of storage reading error, fallback to GetStarted
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const GetStartedScreen(),
      ),
      (route) => false,
    );
  }

  Future<bool> _activateSeller() async {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );

    try {
      final sellerService = SellerService(
        dio,
        _secureStorage,
      );

      final success = await sellerService.activateSeller();
      if (success) {
        final currentRoles = await _secureStorage.getUserRoles();
        if (!currentRoles.contains('SEL')) {
          await _secureStorage.saveUserRoles([...currentRoles, 'SEL']);
        }
      }
      return success;
    } finally {
      dio.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Center Logo and Brand Typography
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: 0.92 + (0.08 * value),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/zogo_logo.png',
                      width: 220,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Find. Buy. Live.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Premium Real Estate Platform',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Loading indicator & version
            Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF00C6D4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'ZoGo Realtor • v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}