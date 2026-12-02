import 'package:flutter_test/flutter_test.dart';
import 'package:vuna_grain/postharvest/grain_engine.dart';
void main(){
 test('dry matter is conserved during moisture reduction',(){final r=GrainEngine.calculate(grain:GrainType.maize,wetWeightKg:1000,wetMoisture:20,targetMoisture:13,temperatureC:30,relativeHumidity:50,method:DryingMethod.sun);expect(r.dryWeightKg,closeTo(920/0.87,.001));expect(r.shrinkageKg,greaterThan(0));});
 test('rejects target above current moisture',(){expect(()=>GrainEngine.calculate(grain:GrainType.maize,wetWeightKg:100,wetMoisture:12,targetMoisture:13,temperatureC:25,relativeHumidity:50,method:DryingMethod.sun),throwsArgumentError);});
}