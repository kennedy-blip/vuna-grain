import 'package:flutter_test/flutter_test.dart';
import 'package:vuna_grain/postharvest/grain_engine.dart';

void main() {
  test('dry matter is conserved during moisture reduction', () {
    final result = GrainEngine.calculate(
      grain: GrainType.maize,
      wetWeightKg: 1000,
      wetMoisture: 20,
      targetMoisture: 13,
      temperatureC: 30,
      relativeHumidity: 50,
      method: DryingMethod.sun,
    );

    // 1,000 kg at 20% moisture contains 800 kg dry matter.
    // At 13% final moisture, total mass is 800 / 0.87.
    expect(result.dryWeightKg, closeTo(800 / 0.87, 0.001));
    expect(result.shrinkageKg, greaterThan(0));
  });

  test('rejects target above current moisture', () {
    expect(
      () => GrainEngine.calculate(
        grain: GrainType.maize,
        wetWeightKg: 100,
        wetMoisture: 12,
        targetMoisture: 13,
        temperatureC: 25,
        relativeHumidity: 50,
        method: DryingMethod.sun,
      ),
      throwsArgumentError,
    );
  });
}
