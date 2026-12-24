import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/parcel_rules.dart';
import 'package:cargo_app/core/pricing.dart';
import 'package:cargo_app/core/validators.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

const admin =
    AppUser(id: 'a1', name: 'Админ', phone: '99000000', role: UserRole.admin);
const owner =
    AppUser(id: 'u1', name: 'Бат', phone: '99112233', role: UserRole.customer);
const stranger =
    AppUser(id: 'u2', name: 'Дорж', phone: '88112233', role: UserRole.customer);

Parcel parcelWith(ParcelStatus status, {int? weightGrams}) => Parcel(
      trackingCode: 'ABCD1234',
      ownerId: owner.id,
      description: 'Гутал',
      status: status,
      weightGrams: weightGrams,
      createdAt: DateTime(2026, 12, 23),
    );

void main() {
  group('Үнэ', () {
    test('даалгаврын жишээ (тариф 2500₮)', () {
      expect(calculatePrice(2500, tariff: 2500), 6250);
      expect(calculatePrice(1234, tariff: 2500), 3085);
      expect(calculatePrice(500, tariff: 2500), 3000);
    });

    test('миний тариф 2800₮', () {
      expect(AppConfig.tarif, 2800);
      expect(calculatePrice(2500), 7000);
      expect(calculatePrice(1234), 3455); // 3455.2 → 3455
      expect(calculatePrice(1000), 3000); // 2800 → доод үнэ
    });

    test('хязгаараас гадуур жинд алдаа шиднэ', () {
      expect(() => calculatePrice(0), throwsArgumentError);
      expect(() => calculatePrice(1000001), throwsArgumentError);
    });
  });

  group('Validator', () {
    test('утас', () {
      expect(validatePhone('99112233'), isNull);
      expect(validatePhone('59112233'), isNotNull);
      expect(validatePhone('9911223'), isNotNull);
    });

    test('нууц үг', () {
      expect(validatePassword('123456'), isNull);
      expect(validatePassword('12345'), isNotNull);
    });

    test('трак код', () {
      expect(validateTrackingCode('abcd1234'), isNull);
      expect(validateTrackingCode('ABC1234'), isNotNull);
      expect(validateTrackingCode('A' * 21), isNotNull);
      expect(validateTrackingCode('АБВГ1234'), isNotNull); // кирилл
      expect(normalizeTrackingCode(' abcd1234 '), 'ABCD1234');
    });

    test('жин', () {
      expect(parseWeightToGrams('2.5'), 2500);
      expect(parseWeightToGrams('1,234'), 1234);
      expect(validateWeight('1000'), isNull);
      expect(validateWeight('1000.001'), isNotNull);
      expect(validateWeight('0'), isNotNull);
      expect(validateWeight('-1'), isNotNull);
    });
  });

  group('Төлөв', () {
    test('нэг алхам урагшилна', () {
      final parcel = parcelWith(ParcelStatus.registered);
      expect(
        ParcelRules.advanceError(admin, parcel, ParcelStatus.atWarehouse),
        isNull,
      );
    });

    test('алгасах, буцаах боломжгүй', () {
      final parcel = parcelWith(ParcelStatus.atWarehouse, weightGrams: 500);
      expect(
        ParcelRules.advanceError(admin, parcel, ParcelStatus.arrived),
        isNotNull,
      );
      expect(
        ParcelRules.advanceError(admin, parcel, ParcelStatus.registered),
        isNotNull,
      );
      expect(ParcelStatus.delivered.next, isNull);
    });

    test('жингүй ачаа тээвэрлэгдэхгүй', () {
      expect(
        ParcelRules.advanceError(
          admin,
          parcelWith(ParcelStatus.atWarehouse),
          ParcelStatus.inTransit,
        ),
        isNotNull,
      );
      expect(
        ParcelRules.advanceError(
          admin,
          parcelWith(ParcelStatus.atWarehouse, weightGrams: 500),
          ParcelStatus.inTransit,
        ),
        isNull,
      );
    });
  });

  group('Эрх', () {
    test('ачааг эзэн ба админ л харна', () {
      final parcel = parcelWith(ParcelStatus.registered);
      expect(ParcelRules.canView(owner, parcel), isTrue);
      expect(ParcelRules.canView(admin, parcel), isTrue);
      expect(ParcelRules.canView(stranger, parcel), isFalse);
    });

    test('засах, устгах нь зөвхөн эзэнд, «Бүртгүүлсэн» төлөвт', () {
      final registered = parcelWith(ParcelStatus.registered);
      final arrived = parcelWith(ParcelStatus.arrived);
      expect(ParcelRules.canEditOrDelete(owner, registered), isTrue);
      expect(ParcelRules.canEditOrDelete(owner, arrived), isFalse);
      expect(ParcelRules.canEditOrDelete(stranger, registered), isFalse);
      expect(ParcelRules.canEditOrDelete(admin, registered), isFalse);
    });

    test('жин, төлөвийг хэрэглэгч өөрчилж чадахгүй', () {
      final parcel = parcelWith(ParcelStatus.atWarehouse, weightGrams: 500);
      expect(ParcelRules.canSetWeight(admin, parcel), isTrue);
      expect(ParcelRules.canSetWeight(owner, parcel), isFalse);
      expect(
        ParcelRules.advanceError(owner, parcel, ParcelStatus.inTransit),
        isNotNull,
      );
    });
  });
}