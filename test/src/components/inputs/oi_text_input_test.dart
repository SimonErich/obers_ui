// Tests do not require documentation comments.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/inputs/oi_text_input.dart';
import 'package:obers_ui/src/foundation/theme/oi_component_themes.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme_data.dart';
import 'package:obers_ui/src/primitives/input/oi_raw_input.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders without error', (tester) async {
    await tester.pumpObers(const OiTextInput());
    expect(find.byType(OiTextInput), findsOneWidget);
  });

  testWidgets('displays label', (tester) async {
    await tester.pumpObers(const OiTextInput(label: 'Email'));
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('displays hint', (tester) async {
    await tester.pumpObers(const OiTextInput(hint: 'Enter your email'));
    expect(find.text('Enter your email'), findsOneWidget);
  });

  testWidgets('displays error and hides hint', (tester) async {
    await tester.pumpObers(
      const OiTextInput(hint: 'Enter email', error: 'Required'),
    );
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Enter email'), findsNothing);
  });

  testWidgets('onChanged fires when text is entered', (tester) async {
    final values = <String>[];
    await tester.pumpObers(OiTextInput(onChanged: values.add));
    await tester.enterText(find.byType(EditableText), 'hello');
    await tester.pump();
    expect(values, contains('hello'));
  });

  testWidgets('enabled=false makes input read-only', (tester) async {
    final values = <String>[];
    await tester.pumpObers(OiTextInput(enabled: false, onChanged: values.add));
    await tester.enterText(find.byType(EditableText), 'test');
    await tester.pump();
    expect(values, isEmpty);
  });

  testWidgets('external controller is used', (tester) async {
    final ctrl = TextEditingController(text: 'initial');
    await tester.pumpObers(OiTextInput(controller: ctrl));
    expect(find.text('initial'), findsOneWidget);
    ctrl.dispose();
  });

  testWidgets('placeholder shown when empty', (tester) async {
    await tester.pumpObers(const OiTextInput(placeholder: 'Type here'));
    expect(find.text('Type here'), findsOneWidget);
  });

  testWidgets('uses OiRawInput internally', (tester) async {
    await tester.pumpObers(const OiTextInput());
    expect(find.byType(OiRawInput), findsOneWidget);
  });

  group('text-input theme', () {
    OiThemeData themed() => OiThemeData.light().copyWith(
      components: const OiComponentThemes(
        textInput: OiTextInputThemeData(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderColor: Color(0x00000000),
          height: 48,
          contentPadding: EdgeInsets.symmetric(horizontal: 14),
        ),
      ),
    );

    testWidgets('sets the radius, the resting border and the height', (
      tester,
    ) async {
      await tester.pumpObers(
        const Center(child: SizedBox(width: 300, child: OiTextInput())),
        theme: themed(),
      );
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(OiTextInput),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (box.decoration as BoxDecoration).borderRadius,
        const BorderRadius.all(Radius.circular(14)),
      );
      expect(tester.getSize(find.byType(OiTextInput)).height, 48);
    });

    testWidgets('a field can set its own style and padding', (tester) async {
      const mono = TextStyle(fontFamily: 'Mono', fontSize: 13);
      await tester.pumpObers(
        const Center(
          child: SizedBox(
            width: 300,
            child: OiTextInput(
              style: mono,
              contentPadding: EdgeInsets.only(left: 14, right: 6),
            ),
          ),
        ),
        theme: themed(),
      );
      final raw = tester.widget<OiRawInput>(find.byType(OiRawInput));
      expect(raw.style, mono);
      final padding = tester.widget<Padding>(
        find
            .ancestor(of: find.byType(Row), matching: find.byType(Padding))
            .first,
      );
      expect(padding.padding, const EdgeInsets.only(left: 14, right: 6));
    });
  });
  group('border by state', () {
    const rest = Color(0x00000000);
    const hover = Color(0xFFC9C5BE);
    const focus = Color(0xFF17171B);

    OiThemeData themed() => OiThemeData.light().copyWith(
      components: const OiComponentThemes(
        textInput: OiTextInputThemeData(
          borderColor: rest,
          hoverBorderColor: hover,
          focusBorderColor: focus,
          borderWidth: 0,
          hoverBorderWidth: 1.5,
          focusBorderWidth: 2,
        ),
      ),
    );

    RenderObject frameOf(WidgetTester tester) => tester.renderObject(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            '${w.foregroundPainter.runtimeType}' == '_InputFrameBorderPainter',
      ),
    );

    testWidgets('draws no border at rest', (tester) async {
      await tester.pumpObers(
        const Center(child: SizedBox(width: 300, child: OiTextInput())),
        theme: themed(),
      );

      expect(
        frameOf(tester),
        // The fill, and no stroke after it.
        isNot(
          paints
            ..rrect()
            ..rrect(style: PaintingStyle.stroke),
        ),
      );
    });

    testWidgets('rings the field while the pointer is over it', (
      tester,
    ) async {
      await tester.pumpObers(
        const Center(child: SizedBox(width: 300, child: OiTextInput())),
        theme: themed(),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(OiTextInput)));
      await tester.pumpAndSettle();

      expect(
        frameOf(tester),
        // The fill, then the ring.
        paints
          ..rrect()
          ..rrect(
            color: hover,
            strokeWidth: 1.5,
            style: PaintingStyle.stroke,
          ),
      );
    });

    testWidgets('focus beats hover', (tester) async {
      await tester.pumpObers(
        const Center(child: SizedBox(width: 300, child: OiTextInput())),
        theme: themed(),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(OiTextInput)));
      await tester.tap(find.byType(OiTextInput));
      await tester.pumpAndSettle();

      expect(
        frameOf(tester),
        paints
          ..rrect()
          ..rrect(
            color: focus,
            strokeWidth: 2,
            style: PaintingStyle.stroke,
          ),
      );
    });
  });
}
