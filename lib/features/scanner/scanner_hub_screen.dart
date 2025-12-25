import 'package:flutter/material.dart';
import 'package:macromate/core/router.dart';

class ScannerHubScreen extends StatelessWidget {
  const ScannerHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Food'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.qr_code),
                title: const Text('Scan Barcode'),
                subtitle: const Text('Packaged foods → exact nutrition'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pushNamed(context, Routes.scannerBarcode);
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Scan Meal Photo (AI)'),
                subtitle: const Text('Home/restaurant meals → smart guess'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pushNamed(context, Routes.scannerPhoto);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
