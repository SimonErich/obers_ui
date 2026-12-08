// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/inputs/oi_switch.dart';
import 'package:obers_ui/src/foundation/theme/oi_component_themes.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme_data.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders off state', (tester) async {
    await tester.pumpObers(const OiSwitch(value: false));
    expect(find.byType(OiSwitch), findsOneWidget);
  });

  testWidgets('renders on state', (tester) async {
    await tester.pumpObers(const OiSwitch(value: true));
    expect(find.byType(OiSwitch), findsOneWidget);
  });

  testWidgets('tapping off switch calls onChanged with true', (tester) async {
    bool? result;
    await tester.pumpObers(
      OiSwitch(value: false, onChanged: (v) => result = v),
    );
    await tester.tap(find.byType(OiTappable).first);
    await tester.pump();
    expect(result, isTrue);
  });

  testWidgets('tapping on switch calls onChanged with false', (tester) async {
    bool? result;
    await tester.pumpObers(OiSwitch(value: true, onChanged: (v) => result = v));
    await tester.tap(find.byType(OiTappable).first);
    await tester.pump();
    expect(result, isFalse);
  });

  testWidgets('label is shown', (tester) async {
    await tester.pumpObers(const OiSwitch(value: false, label: 'Dark mode'));
    expect(find.text('Dark mode'), findsOneWidget);
  });

  testWidgets('all size variants render', (tester) async {
    for (final size in OiSwitchSize.values) {
      await tester.pumpObers(OiSwitch(value: false, size: size));
      expect(find.byType(OiSwitch), findsOneWidget);
    }
  });

  testWidgets('enabled=false suppresses onChanged', (tester) async {
    bool? result;
    await tester.pumpObers(
      OiSwitch(value: false, enabled: false, onChanged: (v) => result = v),
    );
    await tester.tap(find.byType(OiSwitch), warnIfMissed: false);
    await tester.pump();
    expect(result, isNull);
  });

  testWidgets('the theme sizes the track and the thumb', (tester) async {
    final base = OiThemeData.light();
    await tester.pumpObers(
      const Center(child: OiSwitch(value: true)),
      theme: base.copyWith(
        components: const OiComponentThemes(
          switchTheme: OiSwitchThemeData(
            width: 48,
            height: 28,
            thumbInset: 3,
            thumbShadow: [],
          ),
        ),
      ),
    );
    final containers = find.descendant(
      of: find.byType(OiSwitch),
      matching: find.byType(AnimatedContainer),
    );
    expect(tester.getSize(containers.first), const Size(48, 28));
    expect(tester.getSize(containers.last), const Size(22, 22));
    final thumbBox =
        tester.widget<AnimatedContainer>(containers.last).decoration!
            as BoxDecoration;
    expect(thumbBox.boxShadow, isEmpty);
  });

  testWidgets('announces its state as toggled', (tester) async {
    await tester.pumpObers(const OiSwitch(value: true));
    expect(
      tester.getSemantics(find.byType(OiSwitch)),
      isSemantics(hasToggledState: true, isToggled: true),
    );
  });
}
