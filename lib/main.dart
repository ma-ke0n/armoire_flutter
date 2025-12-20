import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/clothing_provider.dart';
import 'providers/outfit_provider.dart';
import 'utils/router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ClothingProvider()..loadClothing()),
        ChangeNotifierProvider(create: (_) => OutfitProvider()..loadOutfits()),
      ],
      child: MaterialApp.router(
        title: 'Armoire',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
