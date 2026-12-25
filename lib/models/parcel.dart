import 'parcel_status.dart';

class Parcel {
  const Parcel({
    required this.trackingCode,
    required this.ownerId,
    required this.description,
    required this.status,
    required this.createdAt,
    this.ownerName = '',
    this.ownerPhone = '',
    this.weightGrams,
    this.price,
    this.history = const [],
  });

  factory Parcel.fromMap(
    Map<String, Object?> map, {
    List<StatusHistory> history = const [],
  }) =>
      Parcel(
        trackingCode: map['tracking_code'] as String,
        ownerId: map['owner_id'] as String,
        ownerName: map['owner_name'] as String? ?? '',
        ownerPhone: map['owner_phone'] as String? ?? '',
        description: map['description'] as String,
        status: ParcelStatus.values.byName(map['status'] as String),
        weightGrams: map['weight_grams'] as int?,
        price: map['price'] as int?,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        history: history,
      );

  factory Parcel.fromFirestore(String code, Map<String, dynamic> data) {
    final history = data['history'] as Map<String, dynamic>;
    return Parcel(
      trackingCode: code,
      ownerId: data['ownerId'] as String,
      ownerName: data['ownerName'] as String,
      ownerPhone: data['ownerPhone'] as String,
      description: data['description'] as String,
      status: ParcelStatus.values.byName(data['status'] as String),
      weightGrams: data['weightGrams'] as int?,
      price: data['price'] as int?,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int),
      history: [
        for (final status in ParcelStatus.values)
          if (history[status.name] != null)
            StatusHistory(
              trackingCode: code,
              status: status,
              changedAt: DateTime.fromMillisecondsSinceEpoch(
                history[status.name] as int,
              ),
            ),
      ],
    );
  }

  final String trackingCode;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String description;
  final ParcelStatus status;
  final DateTime createdAt;

  final int? weightGrams;
  final int? price;

  final List<StatusHistory> history;

  DateTime? enteredAt(ParcelStatus status) {
    for (final item in history) {
      if (item.status == status) return item.changedAt;
    }
    return null;
  }
 
  Map<String, Object?> toMap() => {
        'tracking_code': trackingCode,
        'owner_id': ownerId,
        'description': description,
        'status': status.name,
        'weight_grams': weightGrams,
        'price': price,
        'created_at': createdAt.millisecondsSinceEpoch,
      };
 
  Map<String, dynamic> toFirestore() => {
        'ownerId': ownerId,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'description': description,
        'status': status.name,
        'weightGrams': weightGrams,
        'price': price,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'history': {
          for (final item in history)
            item.status.name: item.changedAt.millisecondsSinceEpoch,
        },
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
