import 'package:flutter/material.dart';
import 'package:macromate/features/diary/diary_screen.dart';
import 'package:macromate/features/scanner/scanner_hub_screen.dart';
import 'package:macromate/features/scanner/barcode/barcode_scan_screen.dart';
import 'package:macromate/features/profile/profile_screen.dart';
import 'package:macromate/features/scanner/photo/photo_scan_screen.dart';
import 'package:macromate/features/scanner/shared/scan_result_screen.dart';

class Routes {
  static const String diary = '/';
  static const String scanner = '/scanner';
  static const String scannerBarcode = '/scanner/barcode';
  static const String scannerPhoto = '/scanner/photo';
  static const String scannerResult = '/scanner/result';
  static const String profile = '/profile';
}

class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.diary:
        return MaterialPageRoute(
          builder: (_) => const DiaryScreen(),
          settings: settings,
        );
      case Routes.scanner:
        return MaterialPageRoute(
          builder: (_) => const ScannerHubScreen(),
          settings: settings,
        );
      case Routes.scannerBarcode:
        return MaterialPageRoute(
          builder: (_) => const BarcodeScanScreen(),
          settings: settings,
        );
      case Routes.scannerPhoto:
        return MaterialPageRoute(
          builder: (_) => const PhotoScanScreen(),
          settings: settings,
        );
      case Routes.scannerResult:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => ScanResultScreen(
            arguments: args,
          ),
          settings: settings,
        );
      case Routes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route not found'),
            ),
          ),
        );
    }
  }
}
