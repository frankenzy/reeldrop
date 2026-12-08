import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:reeldrop/ui/social_spiral_loader.dart';

void main() {
  testWidgets('des logos différents apparaissent autour de la spirale', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: SocialSpiralLoader())),
    );
    expect(find.byType(FaIcon), findsNothing);

    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final shown = tester.widgetList<FaIcon>(find.byType(FaIcon));
    expect(shown.length, greaterThan(1));
    expect(shown.map((i) => i.icon).toSet().length, shown.length);

    // Le ticker doit s'arrêter proprement quand le chargement disparaît.
    await tester.pumpWidget(const SizedBox());
  });
}
