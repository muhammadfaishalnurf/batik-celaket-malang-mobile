import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/shell/views/main_shell.dart';
import 'package:batik_celaket/features/auth/views/welcome_screen.dart';
import 'package:batik_celaket/features/catalog/repositories/product_repository.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/auth/repositories/auth_repository.dart';
import 'package:batik_celaket/features/cart/viewmodels/cart_viewmodel.dart';
import 'package:batik_celaket/features/cart/repositories/cart_repository.dart';
import 'package:batik_celaket/features/catalog/viewmodels/catalog_viewmodel.dart';
import 'package:batik_celaket/features/orders/viewmodels/orders_viewmodel.dart';
import 'package:batik_celaket/features/orders/repositories/orders_repository.dart';
import 'package:batik_celaket/features/account/repositories/account_repository.dart';
import 'package:batik_celaket/features/account/viewmodels/account_viewmodel.dart';
import 'package:batik_celaket/features/reviews/repositories/reviews_repository.dart';
import 'package:batik_celaket/features/reviews/viewmodels/reviews_viewmodel.dart';
import 'package:batik_celaket/features/shell/viewmodels/shell_viewmodel.dart';
import 'package:batik_celaket/features/shell/repositories/shell_repository.dart';
import 'package:batik_celaket/features/store_logo/repositories/store_logo_repository.dart';
import 'package:batik_celaket/features/store_logo/viewmodels/store_logo_viewmodel.dart';
import 'package:batik_celaket/widgets/store_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const BatikApp());
}

class BatikApp extends StatelessWidget {
  const BatikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(AuthRepository())..init(),
        ),
        ChangeNotifierProvider(create: (_) => CartViewModel(CartRepository())),
        ChangeNotifierProvider(
            create: (_) => OrdersViewModel(OrdersRepository())),
        ChangeNotifierProvider(
            create: (_) => AccountViewModel(AccountRepository())),
        ChangeNotifierProvider(
            create: (_) => ReviewsViewModel(ReviewsRepository())),
        ChangeNotifierProvider(
            create: (_) => ShellViewModel(ShellRepository())),
        ChangeNotifierProvider(
          create: (_) => StoreLogoViewModel(StoreLogoRepository())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogViewModel(ProductRepository())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Batik Celaket',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark
              .copyWith(statusBarColor: Colors.transparent),
          child: child ?? const SizedBox.shrink(),
        ),
        home: const _Gate(),
      ),
    );
  }
}

/// Menentukan halaman awal: sudah login -> aplikasi, belum -> Welcome.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (!auth.ready) {
      return const Scaffold(
        backgroundColor: BC.splash,
        body: Center(
            child:
                StoreLogo(size: 96, color: BC.goldLight, background: BC.brown)),
      );
    }
    return auth.isLoggedIn ? const MainShell() : const WelcomeScreen();
  }
}
