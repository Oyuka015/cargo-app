import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'app_config.dart';
 
int calculatePrice(int weightGrams, {int tariff = AppConfig.tarif}) {
  if (weightGrams <= 0 || weightGrams > AppConfig.maxWeightGrams) {
    throw ArgumentError.value(weightGrams, 'weightGrams', 'Жин буруу байна');
  }
  final price = (weightGrams * tariff + 500) ~/ 1000;
  return price < AppConfig.minPrice ? AppConfig.minPrice : price;
}

int unpaidTotal(List<Parcel> parcels) {
  var total = 0;
  for (final parcel in parcels) {
    if (parcel.status != ParcelStatus.delivered) total += parcel.price ?? 0;
  }
  return total;
}