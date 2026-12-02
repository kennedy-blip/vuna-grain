import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vuna_grain/storage/local_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});
  final LocalStore store;

  Future<void> _export() async {
    final rows = <String>['type,id,grain,quantity_kg,moisture,location_or_buyer,status'];
    for (final lot in store.lots) {
      rows.add('lot,${lot['id']},${lot['grain']},${lot['kg']},${lot['moisture']},${lot['location']},${lot['status']}');
    }
    for (final dispatch in store.dispatches) {
      rows.add('dispatch,${dispatch['id']},${dispatch['grain']},${dispatch['kg']},${dispatch['moisture']},${dispatch['buyer']},${dispatch['status']}');
    }
    await Share.share(rows.join('\n'), subject: 'VunaGrain audit export');
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Settings & APK center', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
        const Text('USER ROLE'),
        DropdownButtonFormField<String>(
          initialValue: store.role,
          items: const [
            DropdownMenuItem(value: 'Warehouse Manager', child: Text('Warehouse Manager / Quality Lead')),
            DropdownMenuItem(value: 'Yard Clerk', child: Text('Yard Clerk / Moisture Tester')),
          ],
          onChanged: (value) { if (value != null) store.setRole(value); },
        ),
      ]))),
      Card(child: Column(children: [
        const ListTile(title: Text('Display theme')),
        for (final theme in ['Granary Obsidian', 'Daylight Yard', 'High-Contrast Sun'])
          RadioListTile<String>(
            title: Text(theme),
            value: theme,
            groupValue: store.themeName,
            onChanged: (value) { if (value != null) store.setTheme(value); },
          ),
      ])),
      Card(child: ListTile(
        leading: const Icon(Icons.storage),
        title: const Text('Offline local storage'),
        subtitle: Text('${store.lots.length} lots · ${store.dispatches.length} dispatches · stored on this device'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.download),
        title: const Text('Download Android APK'),
        subtitle: const Text('Open latest GitHub release APK'),
        onTap: () async {
          await launchUrl(
            Uri.parse('https://github.com/kennedy-blip/vuna-grain/releases/latest/download/app-release.apk'),
            mode: LaunchMode.externalApplication,
          );
        },
      )),
      if (store.isAdmin) Card(child: ListTile(
        leading: const Icon(Icons.ios_share),
        title: const Text('Export audit report'),
        onTap: _export,
      )),
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Moisture readings cannot establish aflatoxin absence. Use calibrated meters, representative samples and qualified lab testing where required.', style: TextStyle(fontSize: 12)),
      ),
    ]),
  );
}
