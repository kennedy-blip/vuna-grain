import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:vuna_grain/postharvest/grain_engine.dart';
import 'package:vuna_grain/storage/local_store.dart';

class DispatchesScreen extends StatefulWidget {
  const DispatchesScreen({super.key, required this.store});
  final LocalStore store;
  @override
  State<DispatchesScreen> createState() => _DispatchesScreenState();
}

class _DispatchesScreenState extends State<DispatchesScreen> {
  Future<void> _addDispatch() async {
    final formKey = GlobalKey<FormState>();
    final buyer = TextEditingController();
    final kg = TextEditingController(text: '100');
    final moisture = TextEditingController(text: '13');
    final deduction = TextEditingController(text: '0');
    String grain = GrainType.maize.name;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New dispatch'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: buyer, decoration: const InputDecoration(labelText: 'Buyer'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
            DropdownButtonFormField<String>(
              initialValue: grain,
              decoration: const InputDecoration(labelText: 'Grain'),
              items: GrainType.values.map((g) => DropdownMenuItem(value: g.name, child: Text(g.name))).toList(),
              onChanged: (v) { if (v != null) grain = v; },
            ),
            for (final entry in [(kg, 'Quantity (kg)'), (moisture, 'Moisture (%)'), (deduction, 'Deduction (KES)')])
              TextFormField(controller: entry.$1, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: entry.$2), validator: (v) => double.tryParse(v ?? '') == null ? 'Enter a valid number' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              widget.store.addDispatch({
                'id': const Uuid().v4(), 'buyer': buyer.text.trim(), 'grain': grain,
                'kg': double.parse(kg.text), 'moisture': double.parse(moisture.text),
                'deduction': double.parse(deduction.text), 'status': 'Pending',
                'createdAt': DateTime.now().toIso8601String(),
              });
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    buyer.dispose(); kg.dispose(); moisture.dispose(); deduction.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        Row(children: [
          const Expanded(child: Text('Dispatch ledger', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold))),
          FilledButton.icon(onPressed: _addDispatch, icon: const Icon(Icons.add), label: const Text('New dispatch')),
        ]),
        const SizedBox(height: 12),
        Expanded(child: widget.store.dispatches.isEmpty
          ? const Center(child: Text('No dispatches recorded.'))
          : ListView(children: widget.store.dispatches.map((record) => Card(
              child: ListTile(
                title: Text(record['buyer']?.toString() ?? 'Unknown buyer'),
                subtitle: Text('${record['grain']} · ${record['kg']} kg · ${record['moisture']}% · KES ${record['deduction']} deduction'),
                trailing: widget.store.isAdmin
                  ? PopupMenuButton<String>(
                      onSelected: (value) { record['status'] = value; widget.store.settle(record); },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'Pending', child: Text('Pending')),
                        PopupMenuItem(value: 'Settled', child: Text('Settled')),
                      ],
                      child: Chip(label: Text(record['status']?.toString() ?? 'Pending')),
                    )
                  : Chip(label: Text(record['status']?.toString() ?? 'Pending')),
              ),
            )).toList()),
        ),
      ]),
    ),
  );
}
