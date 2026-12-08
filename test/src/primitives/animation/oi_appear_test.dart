// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/primitives/animation/oi_appear.dart';

import '../../../helpers/pump_app.dart';

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(
        of: find.byType(OiAppear),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

Offset _offset(WidgetTester tester) => tester
    .widget<Transform>(
      find.descendant(
        of: find.byType(OiAppear),
        matching: find.byType(Transform),
      ),
    )
    .transform
    .getTranslation()
    .let((v) => Offset(v.x, v.y));

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

void main() {
  testWidgets('starts clear and low, ends in place', (tester) async {
    await tester.pumpObers(const OiAppear(child: SizedBox(width: 10)));

    expect(_opacity(tester), 0);
    expect(_offset(tester), const Offset(0, 6));

    await tester.pump(const Duration(milliseconds: 400));

    expect(_opacity(tester), 1);
    expect(_offset(tester), Offset.zero);
  });

  testWidgets('does not play again on a rebuild', (tester) async {
    await tester.pumpObers(const OiAppear(child: SizedBox(width: 10)));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.pumpObers(const OiAppear(child: SizedBox(width: 20)));

    expect(_opacity(tester), 1);
  });

  testWidgets('is simply there with animations off', (tester) async {
    await tester.pumpObers(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: OiAppear(child: SizedBox(width: 10)),
      ),
    );

    expect(_opacity(tester), 1);
    expect(_offset(tester), Offset.zero);
  });
}
