import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/product_controller.dart';
import 'services/cache_service.dart';
import 'services/product_service.dart';
import 'utils/app_theme.dart';
import 'views/splash_view.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          ProductController(ProductService(), CacheService())..load(),
      child: const ProductExplorerApp(),
    ),
  );
}

class ProductExplorerApp extends StatelessWidget {
  const ProductExplorerApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Abel Techsoft Machine Test',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: home ?? const SplashView(),
      );
}
