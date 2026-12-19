import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/router.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/favorites_repository.dart';
import 'data/repositories/history_repository.dart';
import 'data/repositories/identify_repository.dart';
import 'data/repositories/preferences_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/submissions_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/offline_cache.dart';
import 'data/services/push_service.dart';
import 'data/services/token_storage.dart';
import 'data/ui/auth/auth_viewmodel.dart';
import 'ui/scan/scan_viewmodel.dart';
import 'core/theme.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProductScannerApp());
}

class ProductScannerApp extends StatelessWidget {
  const ProductScannerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TokenStorage>(create: (_) => TokenStorage()),
        Provider<OfflineCache>(create: (_) => OfflineCache()),
        Provider<ApiClient>(
            create: (ctx) => ApiClient(storage: ctx.read<TokenStorage>())),
        ProxyProvider<ApiClient, PushService>(
          update: (_, api, __) => PushService(api),
        ),
        ProxyProvider<ApiClient, AuthRepository>(
          update: (ctx, api, previous) =>
              AuthRepository(api, ctx.read<TokenStorage>()),
        ),
        ProxyProvider<ApiClient, SubmissionsRepository>(
          update: (_, api, __) => SubmissionsRepository(api),
           ),
        ProxyProvider<ApiClient, ProductRepository>(
          update: (ctx, api, __) =>
              ProductRepository(api, ctx.read<OfflineCache>()),
        ),
        ProxyProvider<ApiClient, FavoritesRepository>(
          update: (ctx, api, __) =>
              FavoritesRepository(api, ctx.read<OfflineCache>()),
        ),
        ProxyProvider<ApiClient, HistoryRepository>(
          update: (_, api, __) => HistoryRepository(api),
        ),
        ProxyProvider<ApiClient, PreferencesRepository>(
          update: (_, api, __) => PreferencesRepository(api),
        ),
        ProxyProvider<ApiClient, SubmissionsRepository>(
          update: (_, api, __) => SubmissionsRepository(api),
        ),
        Provider<OfflineCache>(create: (_) => OfflineCache()),
        ProxyProvider2<ApiClient, OfflineCache, ProductRepository>(
        update: (_, api, cache, __) => ProductRepository(api, cache),
        ),
        ProxyProvider2<ApiClient, OfflineCache, FavoritesRepository>(
        update: (_, api, cache, __) => FavoritesRepository(api, cache),
        ),
        Provider<IdentifyRepository>(
          create: (ctx) =>
              IdentifyRepository(storage: ctx.read<TokenStorage>()),
        ),
        ChangeNotifierProvider<ScanViewModel>(
          create: (ctx) => ScanViewModel(ctx.read<ProductRepository>()),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (ctx) => AuthViewModel(
            ctx.read<AuthRepository>(),
            ctx.read<PushService>(),
          ),
        ),
      ],
      child: PushBootstrap(
        child: Builder(
          builder: (ctx) => MaterialApp.router(
            title: 'Product Scanner',
            theme: AppTheme.light(),
            routerConfig: buildRouter(ctx.read<AuthRepository>()),
          ),
        ),
      ),
    );
  }
}

class PushBootstrap extends StatefulWidget {
  const PushBootstrap({super.key, required this.child});

  final Widget child;

  @override
  State<PushBootstrap> createState() => _PushBootstrapState();
}

class _PushBootstrapState extends State<PushBootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pushService = context.read<PushService>();
      await pushService.init();
      await pushService.register();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
