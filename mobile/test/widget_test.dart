import 'package:flutter_test/flutter_test.dart';
import 'package:lovestory/app.dart';
import 'package:lovestory/controller.dart';
import 'package:lovestory/store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('registers, creates a couple, and shows the home day count', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    final store = LoveStoryStore.memory();
    final controller = LoveStoryController(store);
    await controller.boot();
    await tester.pumpWidget(LoveStoryApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Bu hikoya sizniki.'), findsOneWidget);
    await tester.tap(find.text("Ro'yxatdan o'tish"));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Laylo Karimova');
    await tester.enterText(find.byType(TextField).at(1), 'laylo_test');
    await tester.enterText(find.byType(TextField).at(2), 'laylo@example.com');
    await tester.enterText(find.byType(TextField).at(3), 'secret1');
    await tester.tap(find.text('Hisob yaratish ♡'));
    await tester.pumpAndSettle();

    expect(find.text('Salom, Laylo!'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'Aziz');
    await tester.tap(find.text('Juftlik yaratish ♡'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Salom, Laylo!'), findsOneWidget);
    expect(find.text('kundan beri birgasiz'), findsOneWidget);
    expect(find.text('Laylo & Aziz'), findsOneWidget);

    await tester.tap(find.text('Xotiralar'));
    await tester.pumpAndSettle();
    expect(find.text('Bizning xotiralar ♡'), findsOneWidget);

    await tester.tap(find.text('Film Room'));
    await tester.pumpAndSettle();
    expect(find.text('Birga kino ♡'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Yangilanishni tekshirish'), findsOneWidget);
    await tester.tap(find.text('Yangilanishni tekshirish'));
    await tester.pumpAndSettle();
    expect(find.textContaining('LoveStory 1.0.0'), findsOneWidget);
  });
}
