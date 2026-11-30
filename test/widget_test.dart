import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:deli_kadir_video_izliyor/main.dart';

void main() {
  testWidgets('uygulama ana ekranı açılır', (tester) async {
    await tester.pumpWidget(const DeliKadirApp());
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Telefonundaki videolar'), findsOneWidget);
  });
}
