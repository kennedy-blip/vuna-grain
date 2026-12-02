import 'package:flutter/material.dart';
import 'package:vuna_grain/postharvest/grain_engine.dart';
import 'package:vuna_grain/storage/local_store.dart';

class DryingCalcScreen extends StatefulWidget {
  const DryingCalcScreen({super.key, required this.store});
  final LocalStore store;
  @override
  State<DryingCalcScreen> createState() => _DryingCalcScreenState();
}

class _DryingCalcScreenState extends State<DryingCalcScreen> {
  final weight = TextEditingController(text: '1000');
  final moisture = TextEditingController(text: '18');
  final target = TextEditingController(text: '13');
  final temperature = TextEditingController(text: '29');
  final humidity = TextEditingController(text: '55');
  GrainType grain = GrainType.maize;
  DryingMethod method = DryingMethod.sun;
  DryingResult? result;
  String? error;

  @override
  void dispose() {
    weight.dispose(); moisture.dispose(); target.dispose(); temperature.dispose(); humidity.dispose();
    super.dispose();
  }

  void _calculate() {
    try {
      final calculated = GrainEngine.calculate(
        grain: grain,
        wetWeightKg: double.parse(weight.text),
        wetMoisture: double.parse(moisture.text),
        targetMoisture: double.parse(target.text),
        temperatureC: double.parse(temperature.text),
        relativeHumidity: double.parse(humidity.text),
        method: method,
      );
      setState(() { result = calculated; error = null; });
    } catch (exception) {
      setState(() { error = exception.toString(); result = null; });
    }
  }

  Widget _field(TextEditingController controller, String label, String suffix) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, suffixText: suffix),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Drying intelligence', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const Text('Moisture equilibrium · shrinkage · drying outlook'),
          const SizedBox(height: 20),
          Wrap(spacing: 18, runSpacing: 18, children: [
            SizedBox(width: constraints.maxWidth > 700 ? 440 : constraints.maxWidth, child: Card(
              child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
                DropdownButtonFormField<GrainType>(
                  initialValue: grain,
                  decoration: const InputDecoration(labelText: 'Grain type'),
                  items: GrainType.values.map((g) => DropdownMenuItem(value: g, child: Text(g.name))).toList(),
                  onChanged: (v) { if (v != null) setState(() => grain = v); },
                ),
                const SizedBox(height: 12),
                _field(weight, 'Wet weight', 'kg'),
                const SizedBox(height: 12),
                Row(children: [Expanded(child: _field(moisture, 'Current moisture', '%')), const SizedBox(width: 10), Expanded(child: _field(target, 'Target moisture', '%'))]),
                const SizedBox(height: 12),
                Row(children: [Expanded(child: _field(temperature, 'Temperature', '°C')), const SizedBox(width: 10), Expanded(child: _field(humidity, 'Humidity', '%'))]),
                const SizedBox(height: 12),
                DropdownButtonFormField<DryingMethod>(
                  initialValue: method,
                  decoration: const InputDecoration(labelText: 'Drying method'),
                  items: DryingMethod.values.map((m) => DropdownMenuItem(value: m, child: Text(m.name))).toList(),
                  onChanged: (v) { if (v != null) setState(() => method = v); },
                ),
                const SizedBox(height: 18),
                SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _calculate, icon: const Icon(Icons.calculate), label: const Text('Calculate batch'))),
                if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
              ])),
            )),
            SizedBox(width: constraints.maxWidth > 700 ? 330 : constraints.maxWidth, child: Card(
              child: Padding(padding: const EdgeInsets.all(18), child: result == null
                ? const Text('Batch outlook\n\nEnter conditions to calculate dry weight, shrinkage and duration.')
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('BATCH OUTLOOK', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('Dry weight  ${result!.dryWeightKg.toStringAsFixed(1)} kg'),
                    Text('Shrinkage  ${result!.shrinkageKg.toStringAsFixed(1)} kg'),
                    Text('Weight loss  ${result!.shrinkagePercent.toStringAsFixed(1)}%'),
                    Text('Drying time  ${result!.days.toStringAsFixed(1)} days'),
                    Chip(label: Text(result!.risk.name.toUpperCase())),
                    ...result!.notes.map((note) => Text('• $note', style: const TextStyle(fontSize: 12))),
                  ]),
              ),
            )),
          ]),
          const SizedBox(height: 18),
          const Text('Planning estimate only. Confirm with calibrated moisture-meter readings and representative samples before bagging. Moisture readings do not prove aflatoxin safety.', style: TextStyle(fontSize: 12)),
        ]),
      )),
    ),
  );
}
