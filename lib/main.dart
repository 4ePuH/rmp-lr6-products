import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'data/product_api_client.dart';
import 'data/product_repository.dart';
import 'screens/product_list_screen.dart';
import 'state/product_state.dart';

void main() {
  final api = ProductApiClient(http.Client());
  final state = ProductState(ProductRepository(api));
  runApp(ProductsApp(state: state..load()));
}

class ProductsApp extends StatelessWidget {
  final ProductState state;
  const ProductsApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF1C1C1E);
    const panel = Color(0xFF2C2C2E);
    const orange = Color(0xFFFF9F0A);
    return MaterialApp(
      title: 'Справочник продуктов',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: orange,
          onPrimary: Colors.black,
          surface: background,
          onSurfaceVariant: Color(0xFFC7C7CC),
          secondaryContainer: orange,
          onSecondaryContainer: Colors.black,
        ),
        cardTheme: const CardThemeData(
          color: panel,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: panel,
          height: 68,
          indicatorColor: orange,
        ),
      ),
      builder: (context, child) => ColoredBox(
        color: background,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      home: ProductListScreen(state: state),
    );
  }
}
