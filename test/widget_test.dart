import 'package:cargo_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('апп нээгдэж, тариф харагдана', (tester) async {
    await tester.pumpWidget(const CargoApp());
    expect(find.text('Карго'), findsOneWidget);
    expect(find.text('1 кг-ийн тариф: 2800₮'), findsOneWidget);
  });
}
