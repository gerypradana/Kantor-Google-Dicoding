import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pemula_project/app.dart';
import 'package:flutter_pemula_project/main.dart' as app;
import 'package:flutter_pemula_project/model/google_office.dart';
import 'package:flutter_pemula_project/view/detail_page.dart';
import 'package:flutter_pemula_project/view/home_page.dart';
import 'package:flutter_pemula_project/view/office_card.dart';
import 'package:flutter_pemula_project/view/office_display.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('main membuka HomePage melalui SubmissionApp', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.byType(SubmissionApp), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Aarhus'), findsOneWidget);
    final aarhus = listOfGoogleOffice.firstWhere((o) => o.name == 'Aarhus');
    expect(find.image(NetworkImage(aarhus.image)), findsOneWidget);
  });

  testWidgets('Daftar memakai urutan dan URL gambar asli dari starter', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SubmissionApp());
    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    for (final office in listOfGoogleOffice) {
      final card = find.widgetWithText(OfficeCard, office.name);
      await tester.scrollUntilVisible(card, 220, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: card,
          matching: find.image(NetworkImage(office.image)),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('Setiap detail menampilkan region dan URL persis dari model', (
    tester,
  ) async {
    for (final office in listOfGoogleOffice) {
      await tester.pumpWidget(
        MaterialApp(home: DetailPage(googleOfficeId: office.id)),
      );
      await tester.pumpAndSettle();
      expect(find.text(office.region), findsOneWidget);
      expect(find.image(NetworkImage(office.image)), findsOneWidget);
    }
  });

  testWidgets(
    'Setiap kantor memiliki ID unik dan foto lokal yang bisa dibuka',
    (tester) async {
      expect(listOfGoogleOffice.length, 10);
      expect(
        listOfGoogleOffice.map((office) => office.id).toSet(),
        hasLength(10),
      );
      await tester.runAsync(() async {
        for (final office in listOfGoogleOffice) {
          final bytes = await rootBundle.load(office.imageAsset);
          final image = await decodeImageFromList(Uint8List.sublistView(bytes));
          expect(image.width, greaterThan(0));
          image.dispose();
        }
      });
    },
  );

  testWidgets('ListView pada 700 piksel berubah ke GridView pada 701 piksel', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(700, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SubmissionApp());
    expect(
      tester.widget<ListView>(find.byType(ListView)).semanticChildCount,
      10,
    );
    final aarhus = listOfGoogleOffice.firstWhere((o) => o.id == 'aarhus');
    expect(find.image(NetworkImage(aarhus.image)), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    await tester.binding.setSurfaceSize(const Size(701, 640));
    await tester.pumpAndSettle();
    expect(
      tester.widget<GridView>(find.byType(GridView)).semanticChildCount,
      10,
    );
    expect(find.byType(ListView), findsNothing);
    expect(find.image(NetworkImage(aarhus.image)), findsOneWidget);
  });

  testWidgets('Pencarian berdasarkan nama dan alamat bisa direset', (
    tester,
  ) async {
    await tester.pumpWidget(const SubmissionApp());
    final search = find.byType(TextField);
    await tester.enterText(search, ' DuBLin ');
    await tester.pumpAndSettle();
    expect(find.byType(OfficeCard), findsOneWidget);
    expect(find.text('Dublin'), findsOneWidget);

    await tester.enterText(search, 'TRAVERWOOD');
    await tester.pumpAndSettle();
    expect(find.text('Ann Arbor'), findsOneWidget);
    expect(find.text('Dublin'), findsNothing);

    await tester.enterText(search, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Kantor tidak ditemukan'), findsOneWidget);
    await tester.tap(find.text('Tampilkan semua kantor'));
    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('Filter wilayah dapat digabung dengan pengurutan dan pencarian', (
    tester,
  ) async {
    await tester.pumpWidget(const SubmissionApp());
    await tester.tap(find.byTooltip('Filter wilayah'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<String>, 'Asia Pasifik'),
    );
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Berlin'), findsNothing);

    await tester.tap(find.text('Urutkan'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<OfficeCard>(find.byType(OfficeCard).first).office.id,
      'bangalore',
    );
    await tester.tap(find.text('A–Z'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<OfficeCard>(find.byType(OfficeCard).first).office.id,
      'jakarta',
    );
    await tester.enterText(find.byType(TextField), 'Berlin');
    await tester.pumpAndSettle();
    expect(find.byType(OfficeCard), findsNothing);
  });

  testWidgets(
    'Transisi dari bawah, detail sesuai ID, pencarian tetap ada saat kembali',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 470));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const SubmissionApp());
      final office = listOfGoogleOffice.firstWhere((o) => o.id == 'jakarta');
      await tester.enterText(find.byType(TextField), 'Sudirman');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(OfficeCard));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      final page = find.byType(DetailPage);
      expect(
        find.ancestor(of: page, matching: find.byType(SlideTransition)),
        findsWidgets,
      );
      expect(tester.getTopLeft(page).dy, inExclusiveRange(0, 470));
      await tester.pumpAndSettle();
      expect(tester.widget<DetailPage>(page).googleOfficeId, office.id);
      expect(tester.widget<DetailPage>(page).googleOffice, same(office));
      for (final value in [
        office.name,
        office.address,
        'asia-pacific',
        office.phone,
        office.lat.toString(),
        office.lng.toString(),
      ]) {
        expect(find.text(value), findsOneWidget);
      }
      expect(find.image(NetworkImage(office.image)), findsOneWidget);
      await tester.ensureVisible(find.text(office.lng.toString()));
      await tester.pumpAndSettle();
      expect(find.text(office.lng.toString()).hitTestable(), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Sudirman'), findsOneWidget);
      expect(find.byType(OfficeCard), findsOneWidget);
    },
  );
}
