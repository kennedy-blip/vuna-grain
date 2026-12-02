import 'dart:math' as math;
enum GrainType { maize, beans, sorghum, millet, greenGrams }
enum DryingMethod { sun, shade, solar, mechanical }
enum StorageRisk { safe, caution, high }
class DryingResult {const DryingResult(this.dryWeightKg,this.shrinkageKg,this.shrinkagePercent,this.days,this.risk,this.notes);final double dryWeightKg,shrinkageKg,shrinkagePercent,days;final StorageRisk risk;final List<String> notes;}
class GrainEngine {
 static const targets={GrainType.maize:13.0,GrainType.beans:13.0,GrainType.sorghum:12.5,GrainType.millet:12.0,GrainType.greenGrams:12.0};
 static DryingResult calculate({required GrainType grain,required double wetWeightKg,required double wetMoisture,double? targetMoisture,required double temperatureC,required double relativeHumidity,required DryingMethod method}) {
 if(!wetWeightKg.isFinite||wetWeightKg<=0)throw ArgumentError('Weight must be greater than zero.');
 if(!wetMoisture.isFinite||wetMoisture<=0||wetMoisture>=100)throw ArgumentError('Moisture must be between 0 and 100%.');
 final target=targetMoisture??targets[grain]!;
 if(!target.isFinite||target<=0||target>=wetMoisture)throw ArgumentError('Target must be lower than current moisture.');
 if(temperatureC < -10||temperatureC>60||relativeHumidity<0||relativeHumidity>100)throw ArgumentError('Check temperature and humidity ranges.');
 final dry=wetWeightKg*(100-wetMoisture)/(100-target),loss=math.max(0.0,wetWeightKg-dry);
 final base=switch(method){DryingMethod.sun=>2.2,DryingMethod.shade=>.8,DryingMethod.solar=>1.7,DryingMethod.mechanical=>4.0};
 final rate=base*(.55+(temperatureC-15)/35).clamp(.35,1.45)*(1.35-relativeHumidity/100).clamp(.35,1.15);
 final risk=target<=targets[grain]!?StorageRisk.safe:target<=targets[grain]!+1.5?StorageRisk.caution:StorageRisk.high;
 return DryingResult(dry,loss,loss/wetWeightKg*100,(wetMoisture-target)/rate,risk,['Indicative duration only: verify with calibrated meter and representative samples.',if(relativeHumidity>75)'High humidity can slow drying and cause re-wetting.',if(method==DryingMethod.sun)'Turn grain and protect from rain and ground moisture.',if(target>targets[grain]!)'Target exceeds the planning threshold; verify local standards.']);
 }
 static StorageRisk assess({required double moisture,required GrainType grain,required bool mold,required bool pests})=>mold||pests||moisture>targets[grain]!+2?StorageRisk.high:moisture>targets[grain]!?StorageRisk.caution:StorageRisk.safe;
}