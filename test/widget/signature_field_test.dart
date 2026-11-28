import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:offline_bill/features/business_profile/presentation/signature_field.dart';

void main() {
  testWidgets('saves a clipped signature when the stroke leaves and re-enters',
      (tester) async {
    String? signature;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body: SignatureField(
              value: null, onChanged: (value) => signature = value)),
    ));
    await tester.tap(find.text('Draw signature'));
    await tester.pumpAndSettle();
    final bounds =
        tester.getRect(find.bySemanticsLabel('Signature drawing area'));
    final above = bounds.center.dy - 15;
    final below = bounds.center.dy + 15;
    final outside = bounds.right + 40;
    final gesture =
        await tester.startGesture(Offset(bounds.center.dx - 35, above));
    await gesture.moveTo(Offset(outside, above));
    await gesture.moveTo(Offset(outside, below));
    await gesture.moveTo(Offset(bounds.center.dx - 20, below));
    await gesture.up();
    await tester.pump();

    await tester.runAsync(() => tester.tap(find.text('Use signature')));
    for (var attempt = 0; signature == null && attempt < 100; attempt++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(signature, isNotNull);
    final bitmap = img.decodePng(base64Decode(signature!))!;
    expect(bitmap.width, inInclusiveRange(10, 480));
    expect(bitmap.height, inInclusiveRange(10, 180));
    expect(bitmap.getPixel(bitmap.width - 1, bitmap.height ~/ 2).a, 0);
  });

  testWidgets('signature pad accepts strokes and supports undo and clear',
      (tester) async {
    String? signature;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body: SignatureField(
        value: null,
        onChanged: (value) => signature = value,
      )),
    ));

    await tester.tap(find.text('Draw signature'));
    await tester.pumpAndSettle();
    final useSignature = find.widgetWithText(FilledButton, 'Use signature');
    bool canSave() =>
        tester.widget<FilledButton>(useSignature).onPressed != null;
    expect(canSave(), isFalse);
    final area = find.bySemanticsLabel('Signature drawing area');
    await tester.dragFrom(
        tester.getCenter(area) - const Offset(40, 8), const Offset(80, 20));
    await tester.pump();
    expect(canSave(), isTrue);

    await tester.tap(find.text('Undo stroke'));
    await tester.pump();
    expect(canSave(), isFalse);
    await tester.tap(area);
    await tester.pump();
    expect(canSave(), isTrue);
    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(canSave(), isFalse);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Signature drawing area'), findsNothing);
    expect(signature, isNull);
  });
}
