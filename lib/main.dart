import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/home_screen.dart';
import 'users/login_page.dart';
import 'models/product.dart';
import 'providers/product_list_provider.dart';
import 'providers/category_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
        ChangeNotifierProvider(create: (context) => ProductListProvider()),
        ChangeNotifierProvider(create: (context) => CategoryProvider()),
        ProxyProvider<ProductListProvider, List<Product>>(
          update: (_, productListProvider, __) => productListProvider.products,
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return MaterialApp(
          title: 'Feedtrack',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          home: auth.isLoggedin
              ? ProductDataLoader(child: const HomeScreen())
              : const LoginPage(),
        );
      },
    );
  }
}

class ProductDataLoader extends StatelessWidget {
  final Widget child;
  const ProductDataLoader({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final productListProvider = context.watch<ProductListProvider>();
    if (productListProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (productListProvider.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Data Error')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Failed to load products: ${productListProvider.errorMessage}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      );
    }
    return child;
  }
}
