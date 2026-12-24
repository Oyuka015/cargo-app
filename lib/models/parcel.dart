import 'parcel_status.dart';

class Parcel {
  const Parcel({
    required this.trackingCode,
    required this.ownerId,
    required this.description,
    required this.status,
    required this.createdAt,
    this.weightGrams,
    this.price,
  });

  factory Parcel.fromMap(Map<String, Object?> map) => Parcel(
    trackingCode: map['tracking_code'] as String,
    ownerId: map['owner_id'] as String,
    description: map['description'] as String,
    status: ParcelStatus.values.byName(map['status'] as String),
    weightGrams: map['weight_grams'] as int?,
    price: map['price'] as int?,
    createdAt:
        DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
  );

  final String trackingCode;
  final String ownerId;
  final String description;
  final ParcelStatus status;
  final DateTime createdAt;
 
  final int? weightGrams;
  final int? price;

  Map<String, Object?> toMap() => {
    'tracking_code': trackingCode,
    'owner_id': ownerId,
    'description': description,
    'status': status.name,
    'weight_grams': weightGrams,
    'price': price,
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}
 
class StatusHistory {
  const StatusHistory({
    required this.trackingCode,
    required this.status,
    required this.changedAt,
  });

  factory StatusHistory.fromMap(Map<String, Object?> map) => StatusHistory(
    trackingCode: map['tracking_code'] as String,
    status: ParcelStatus.values.byName(map['status'] as String),
    changedAt:
        DateTime.fromMillisecondsSinceEpoch(map['changed_at'] as int),
  );

  final String trackingCode;
  final ParcelStatus status;
  final DateTime changedAt;

  Map<String, Object?> toMap() => {
    'tracking_code': trackingCode,
    'status': status.name,
    'changed_at': changedAt.millisecondsSinceEpoch,
  };
}
