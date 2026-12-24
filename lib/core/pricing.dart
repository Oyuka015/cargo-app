import 'app_config.dart';
 
int calculatePrice(int weightGrams, {int tariff = AppConfig.tarif}) {
  if (weightGrams <= 0 || weightGrams > AppConfig.maxWeightGrams) {
    throw ArgumentError.value(weightGrams, 'weightGrams', 'Жин буруу байна');
  }
  final price = (weightGrams * tariff + 500) ~/ 1000;
  return price < AppConfig.minPrice ? AppConfig.minPrice : price;
}
