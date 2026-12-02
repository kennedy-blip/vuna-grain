import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:vuna_grain/postharvest/grain_engine.dart';
import 'package:vuna_grain/storage/local_store.dart';

class GrainLotsScreen extends StatefulWidget {
  const GrainLotsScreen({super.key, required this.store});
  final LocalStore store;
  @override
  State<GrainLotsScreen> createState() => _GrainLotsScreenState();
}

class _GrainLotsScreenState extends State<GrainLotsScreen> {
  Future<void> _addLot() async {
    final formKey = GlobalKey<FormState>();
    final kg = TextEditingController(text: '500');
    final moisture = TextEditingController(text: '14');
    final location = TextEditingController(text: 'Store A');
    String grain = GrainType.maize.name;
    String status = 'Drying';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Register grain lot'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: grain,
              decoration: const InputDecoration(labelText: 'Grain type'),
              items: GrainType.values.map((g) => DropdownMenuItem(value: g.name, child: Text(g.name))).toList(),
              onChanged: (v) { if (v != null) grain = v; },
            ),
            TextFormField(controller: kg, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Quantity (kg)'), validator: (v) => double.tryParse(v ?? '') == null ? 'Enter quantity' : null),
            TextFormField(controller: moisture, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Moisture (%)'), validator: (v) => double.tryParse(v ?? '') == null ? 'Enter moisture' : null),
            TextFormField(controller: location, decoration: const InputDecoration(labelText: 'Storage location')),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Initial status'),
              items: const ['Drying', 'Safe Sealed', 'Moisture Alert'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) { if (v != null) status = v; },
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              widget.store.addLot({
                'id': const Uuid().v4(), 'grain': grain, 'kg': double.parse(kg.text),
                'moisture': double.parse(moisture.text), 'location': location.text.trim(),
                'status': status, 'createdAt': DateTime.now().toIso8601String(),
                'mold': false, 'pests': false,
              });
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    kg.dispose(); moisture.dispose(); location.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        Row(children: [
          const Expanded(child: Text('Grain lots', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold))),
          FilledButton.icon(onPressed: _addLot, icon: const Icon(Icons.add), label: const Text('New lot')),
        ]),
        const SizedBox(height: 12),
        Expanded(child: widget.store.lots.isEmpty
          ? const Center(child: Text('No grain lots registered.'))
          : ListView(children: widget.store.lots.map((record) {
              final grain = GrainType.values.byName(record['grain'] as String);
              final risk = GrainEngine.assess(
                moisture: (record['moisture'] as num).toDouble(),
                grain: grain, mold: record['mold'] == true, pests: record['pests'] == true,
              );
              return Card(child: ListTile(
                title: Text('${record['grain']} · ${record['kg']} kg'),
                subtitle: Text('${record['location']} · ${record['moisture']}% · ${record['status']}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') widget.store.deleteLot(record['id']);
                    if (value == 'flag') {
                      record['mold'] = true;
                      record['status'] = 'Moisture Alert';
                      widget.store.updateLot(record);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'flag', child: Text('Flag for inspection')),
                    if (widget.store.isAdmin) const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                  child: Chip(label: Text(risk.name.toUpperCase())),
                ),
              ));
            }).toList()),
        ),
      ]),
    ),
  );
}
