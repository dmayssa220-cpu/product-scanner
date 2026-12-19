import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/locale_controller.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'data/repositories/admin_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/token_storage.dart';
import 'features/auth/auth_viewmodel.dart';
import 'features/dashboard/dashboard_viewmodel.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = TokenStorage();
  final api = ApiClient(storage: storage);
  final authRepository = AuthRepository(api, storage);
  final auth = AuthViewModel(authRepository);
  await auth.initialize();
  final localeController = await LocaleController.load();

  runApp(
    ProductScannerAdminApp(
      api: api,
      authRepository: authRepository,
      auth: auth,
      localeController: localeController,
    ),
  );
}

class ProductScannerAdminApp extends StatelessWidget {
  const ProductScannerAdminApp({
    super.key,
    required this.api,
    required this.authRepository,
    required this.auth,
    required this.localeController,
  });

  final ApiClient api;
  final AuthRepository authRepository;
  final AuthViewModel auth;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        Provider<AuthRepository>.value(value: authRepository),
        ChangeNotifierProvider<AuthViewModel>.value(value: auth),
        ChangeNotifierProvider<LocaleController>.value(
          value: localeController,
        ),
        ProxyProvider<ApiClient, AdminRepository>(
          update: (_, apiClient, __) => AdminRepository(apiClient),
        ),
        ProxyProvider<ApiClient, DashboardRepository>(
          update: (_, apiClient, __) => DashboardRepository(apiClient),
        ),
        ChangeNotifierProxyProvider<DashboardRepository, DashboardViewModel>(
          create: (context) => DashboardViewModel(
            context.read<DashboardRepository>(),
          ),
          update: (_, repository, previous) =>
              previous ?? DashboardViewModel(repository),
        ),
      ],
      child: Builder(
        builder: (context) {
          final locale = context.watch<LocaleController>().locale;
          return MaterialApp.router(
            title: 'Product Scanner Admin',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: buildRouter(context.read<AuthViewModel>()),
          );
        },
      ),
    );
  }
}
