import 'package:cargo_app/core/parcel_filter.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

Parcel parcel(String code, String phone, ParcelStatus status) => Parcel(
      trackingCode: code,
      ownerId: 'u1',
      ownerPhone: phone,
      description: 'Гутал',
      status: status,
      createdAt: DateTime(2026, 12, 26),
    );

void main() {
  final parcels = [
    parcel('ABCD1234', '99112233', ParcelStatus.registered),
    parcel('XYZW5678', '88112233', ParcelStatus.arrived),
    parcel('QWER9999', '88112233', ParcelStatus.registered),
  ];

  test('трак код (жижиг үсгээр ч) болон утсаар хайна', () {
    expect(filterParcels(parcels, query: 'abcd').length, 1);
    expect(filterParcels(parcels, query: '88112233').length, 2);
    expect(filterParcels(parcels, query: 'байхгүй'), isEmpty);
    expect(filterParcels(parcels).length, 3);
  });

  test('хайлт ба төлвийн шүүлт хамт ажиллана', () {
    final result = filterParcels(
      parcels,
      query: '88112233',
      status: ParcelStatus.registered,
    );
    expect(result.single.trackingCode, 'QWER9999');
  });

  test('төлөв бүрийн тоо', () {
    expect(countByStatus(parcels, ParcelStatus.registered), 2);
    expect(countByStatus(parcels, ParcelStatus.delivered), 0);
  });
}
