import 'package:flutter/material.dart';

import '../../../../core/localization/locale_controller.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/auth_api_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../viewmodels/register_view_model.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  static const Color primaryCyan = Color(0xFF00C6D4);
  static const Color accentPink = Color(0xFFFF2D7A);

  void _openRegister(BuildContext context) {
    final apiClient = ApiClient();

    final authApiService = AuthApiService(
      apiClient,
    );

    final authRepository = AuthRepository(
      authApiService,
    );

    final secureStorage = SecureStorageService();

    final registerViewModel = RegisterViewModel(
      authRepository,
      secureStorage,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          viewModel: registerViewModel,
        ),
      ),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // Language selector (English / සිංහල / தமிழ்)
              Align(
                alignment: Alignment.centerRight,
                child: ListenableBuilder(
                  listenable: LocaleController.instance,
                  builder: (context, _) {
                    final activeCode = LocaleController.instance.currentCode;
                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F7FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: LocaleController.supportedOptions.map((option) {
                          final isSelected = option.code == activeCode;
                          return GestureDetector(
                            onTap: () {
                              LocaleController.instance.setLocale(
                                Locale(option.code),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? primaryCyan : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                option.nativeLabel,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),

              const Spacer(),

              // ZoGo Logo
              Image.asset(
                'assets/images/zogo_logo.png',
                width: 180,
              ),

              const SizedBox(height: 35),

              // Heading
              Text(
                l10n.findYourPerfectPlace,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF172033),
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 12),

              // Description
              Text(
                l10n.getStartedDescription,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF687386),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              // Get Started → Register
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    _openRegister(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryCyan,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    l10n.getStarted,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Already have an account → Login
              TextButton(
                onPressed: () {
                  _openLogin(context);
                },
                child: Text(
                  l10n.alreadyHaveAccountSignIn,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: accentPink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}