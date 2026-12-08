// Tests do not require documentation comments.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/foundation/theme/oi_component_themes.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme_data.dart';
import 'package:obers_ui/src/primitives/input/oi_field_frame.dart';

import '../../../helpers/pump_app.dart';

const _fill = Color(0xFFF4F2EE);
const _hover = Color(0xFFC9C5BE);
const _focus = Color(0xFF17171B);

OiThemeData _theme() => OiThemeData.light().copyWith(
  components: const OiComponentThemes(
    textInput: OiTextInputThemeData(
      backgroundColor: _fill,
      borderColor: Color(0x00000000),
      hoverBorderColor: _hover,
      focusBorderColor: _focus,
      borderWidth: 0,
      hoverBorderWidth: 1.5,
      focusBorderWidth: 2,
    ),
  ),
);

Widget _field({FocusNode? node, bool? focused, BorderSide? outline}) => Center(
  child: OiFieldFrame(
    height: 44,
    focused: focused,
    outline: outline,
    borderRadius: BorderRadius.circular(22),
    child: SizedBox(
      width: 200,
      child: Focus(focusNode: node, child: const SizedBox.expand()),
    ),
  ),
);

BoxDecoration _fillOf(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration!
        as BoxDecoration;

Border? _ringOf(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );
  final border =
      (container.foregroundDecoration! as BoxDecoration).border as Border?;
  return border == null || border.top.width == 0 ? null : border;
}

void main() {
  testWidgets('takes the field fill and draws no ring at rest', (
    tester,
  ) async {
    await tester.pumpObers(_field(), theme: _theme());

    expect(_fillOf(tester).color, _fill);
    expect(_fillOf(tester).borderRadius, BorderRadius.circular(22));
    expect(_ringOf(tester), isNull);
  });

  testWidgets('rings the field under the pointer', (tester) async {
    await tester.pumpObers(_field(), theme: _theme());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(OiFieldFrame)));
    await tester.pump();

    expect(_ringOf(tester)?.top.color, _hover);
    expect(_ringOf(tester)?.top.width, 1.5);
  });

  testWidgets('rings it darker while anything inside has focus', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpObers(_field(node: node), theme: _theme());

    node.requestFocus();
    await tester.pump();

    expect(_ringOf(tester)?.top.color, _focus);
    expect(_ringOf(tester)?.top.width, 2);

    node.unfocus();
    await tester.pump();
    expect(_ringOf(tester), isNull);
  });

  testWidgets('can always look focused', (tester) async {
    await tester.pumpObers(_field(focused: true), theme: _theme());

    expect(_ringOf(tester)?.top.color, _focus);
  });

  testWidgets('keeps its size whatever the ring', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpObers(_field(node: node), theme: _theme());
    final before = tester.getSize(find.byType(OiFieldFrame));

    node.requestFocus();
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(OiFieldFrame)), before);
  });

  testWidgets('an outline stands in for rest and hover, focus still wins', (
    tester,
  ) async {
    const good = Color(0xFF19B394);
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpObers(
      _field(
        node: node,
        outline: const BorderSide(color: good, width: 2),
      ),
      theme: _theme(),
    );
    expect(_ringOf(tester)?.top.color, good);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(OiFieldFrame)));
    await tester.pump();
    expect(_ringOf(tester)?.top.color, good);

    node.requestFocus();
    await tester.pump();
    await tester.pump();
    expect(node.hasFocus, isTrue);
    expect(_ringOf(tester)?.top.color, _focus);
  });

  testWidgets('BorderSide.none keeps the field plain under the pointer', (
    tester,
  ) async {
    await tester.pumpObers(
      _field(outline: BorderSide.none),
      theme: _theme(),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(OiFieldFrame)));
    await tester.pump();

    expect(_ringOf(tester), isNull);
  });
}
