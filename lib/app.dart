import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router.dart';

class MacroMateApp extends StatelessWidget {
  const MacroMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: MaterialApp(
        title: 'MacroMate',
        debugShowCheckedModeBanner: false,
        initialRoute: Routes.diary,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}



