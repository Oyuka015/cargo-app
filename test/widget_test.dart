import 'package:cargo_app/app.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:cargo_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const customer =
    AppUser(id: 'u1', name: 'Бат', phone: '99112233', role: UserRole.customer);
const admin =
    AppUser(id: 'a1', name: 'Админ', phone: '99000000', role: UserRole.admin);
 
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.savedUser);

  final AppUser? savedUser;

  @override
  Future<AppUser?> restore() async => savedUser;

  @override
  Future<AppUser> login(String phone, String password) async => customer;

  @override
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async =>
      customer;

  @override
  Future<void> logout() async {}
}

class FakeParcelRepository implements ParcelRepository {
  @override
  Future<ParcelResult> fetchParcels(AppUser viewer) async => (
        parcels: [
          Parcel(
            trackingCode: 'ABCD1234',
            ownerId: customer.id,
            ownerName: customer.name,
            ownerPhone: customer.phone,
            description: 'Гутал', 
            status: viewer.isAdmin
                ? ParcelStatus.atWarehouse
                : ParcelStatus.arrived,
            weightGrams: viewer.isAdmin ? null : 2500,
            price: viewer.isAdmin ? null : 7000,
            createdAt: DateTime(2026, 12, 25),
          ),
        ],
        isOffline: false,
      );

  @override
  Future<void> add(
    AppUser owner, {
    required String trackingCode,
    required String description,
  }) async {}

  @override
  Future<void> edit(
    AppUser user, {
    required String oldCode,
    required String newCode,
    required String description,
  }) async {}

  @override
  Future<void> delete(AppUser user, String trackingCode) async {}

  @override
  Future<void> setWeight(
    AppUser user,
    String trackingCode,
    int weightGrams,
  ) async {}

  @override
  Future<void> advance(
    AppUser user,
    String trackingCode,
    ParcelStatus target,
  ) async {}
}

Future<void> pumpApp(WidgetTester tester, {AppUser? savedUser}) async {
  final auth = AuthProvider(FakeAuthRepository(savedUser));
  await auth.restore();
  await tester.pumpWidget(
    CargoApp(auth: auth, parcelRepository: FakeParcelRepository()),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('хоосон форм илгээхэд хоёр алдаа гарна', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Утсаа оруулна уу'), findsOneWidget);
    expect(find.text('Нууц үгээ оруулна уу'), findsOneWidget);
  });

  testWidgets('нэвтэрсэн хэрэглэгч ачаа, нийт төлбөрөө харна', (tester) async {
    await pumpApp(tester, savedUser: customer);
    expect(find.text('Миний ачаа'), findsOneWidget);
    expect(find.text('ABCD1234'), findsOneWidget);
    // Нийт төлбөр + картын үнэ
    expect(find.text('7 000₮'), findsNWidgets(2));
  });

  testWidgets('админ жин бичихэд үнэ бодогдоно', (tester) async {
    await pumpApp(tester, savedUser: admin);
    expect(find.textContaining('99112233'), findsOneWidget);
    await tester.tap(find.text('ABCD1234'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('weight-field')), '2.5');
    await tester.pump();
    expect(find.text('Үнэ: 7 000₮'), findsOneWidget);
  });
}
