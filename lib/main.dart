import 'package:flutter/material.dart';
import 'package:zogo_realtor/core/constants/api_constants.dart';
import 'package:zogo_realtor/core/localization/locale_controller.dart';
import 'package:zogo_realtor/core/network/api_client.dart';
import 'package:zogo_realtor/core/network/connectivity_service.dart';
import 'package:zogo_realtor/core/storage/secure_storage_service.dart';
import 'package:zogo_realtor/core/widgets/connectivity_banner_wrapper.dart';
import 'package:zogo_realtor/data/repositories/auth_repository.dart';
import 'package:zogo_realtor/data/services/auth_api_service.dart';
import 'package:zogo_realtor/features/auth/presentation/screens/login_screen.dart';
import 'package:zogo_realtor/features/auth/presentation/screens/register_screen.dart';
import 'package:zogo_realtor/features/auth/presentation/screens/splash_screen.dart';
import 'package:zogo_realtor/features/auth/presentation/viewmodels/register_view_model.dart';
import 'package:zogo_realtor/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConstants.init();
  await LocaleController.instance.loadSavedLocale();
  ConnectivityService.instance.startMonitoring();
  runApp(const ZoGoApp());
}

class ZoGoApp extends StatelessWidget {
  const ZoGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ZoGo Realtor',
          locale: LocaleController.instance.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00C6D4),
            ),
          ),
          builder: (context, child) => ConnectivityBannerWrapper(
            child: child ?? const SizedBox.shrink(),
          ),
          home: const SplashScreen(),
          routes: {
            '/login': (_) => const LoginScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/register') {
              final apiClient = ApiClient();
              final authApiService = AuthApiService(apiClient);
              final authRepository = AuthRepository(authApiService);
              final secureStorage = SecureStorageService();
              final registerViewModel = RegisterViewModel(authRepository, secureStorage);
              return MaterialPageRoute(
                builder: (_) => RegisterScreen(viewModel: registerViewModel),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
