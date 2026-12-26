import '../models/parcel.dart';
import '../models/parcel_status.dart';
 
List<Parcel> filterParcels(
  List<Parcel> parcels, {
  String query = '',
  ParcelStatus? status,
}) {
  final text = query.trim().toUpperCase(); // трак код том үсгээр хадгалагддаг
  return parcels.where((parcel) {
    final matchesStatus = status == null || parcel.status == status;
    final matchesQuery =
        parcel.trackingCode.contains(text) || parcel.ownerPhone.contains(text);
    return matchesStatus && matchesQuery;
  }).toList();
}
 
int countByStatus(List<Parcel> parcels, ParcelStatus status) =>
    parcels.where((parcel) => parcel.status == status).length;
