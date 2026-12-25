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

/// Firebase-гүй хуурамч repository-ууд.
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
            ownerId: viewer.id,
            description: 'Гутал',
            status: ParcelStatus.arrived,
            weightGrams: 2500,
            price: 7000,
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
}
