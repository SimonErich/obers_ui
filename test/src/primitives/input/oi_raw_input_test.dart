// Tests do not require documentation comments.

import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/primitives/input/oi_raw_input.dart';

import '../../../helpers/pump_app.dart';

void main() {
  // ── Helper ─────────────────────────────────────────────────────────────────

  Widget buildInput({
    TextEditingController? controller,
    FocusNode? focusNode,
    String? placeholder,
    Widget? leading,
    Widget? trailing,
    int? maxLines = 1,
    int? maxLength,
    bool enabled = true,
    bool obscureText = false,
    bool selectAllOnFocus = false,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
  }) {
    return OiRawInput(
      controller: controller ?? TextEditingController(),
      focusNode: focusNode ?? FocusNode(),
      placeholder: placeholder,
      leading: leading,
      trailing: trailing,
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      obscureText: obscureText,
      selectAllOnFocus: selectAllOnFocus,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }

  // ── Renders EditableText ───────────────────────────────────────────────────

  testWidgets('renders EditableText', (tester) async {
    await tester.pumpObers(buildInput());
    expect(find.byType(EditableText), findsOneWidget);
  });

  // ── Max length ─────────────────────────────────────────────────────────────

  testWidgets('caps input at maxLength', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpObers(buildInput(controller: controller, maxLength: 5));

    await tester.enterText(find.byType(EditableText), 'abcdefghij');

    expect(controller.text, 'abcde');
  });

  testWidgets('leaves input uncapped without a maxLength', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpObers(buildInput(controller: controller));

    await tester.enterText(find.byType(EditableText), 'abcdefghij');

    expect(controller.text, 'abcdefghij');
  });

  testWidgets('keeps caller formatters working alongside maxLength', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpObers(
      buildInput(
        controller: controller,
        maxLength: 3,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
    );

    await tester.enterText(find.byType(EditableText), 'a1b2c3d4');

    expect(controller.text, '123');
  });

  testWidgets('a click cannot move the caret after newer keyboard input', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'previous translation name');
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await tester.pumpObers(
      Center(
        child: SizedBox(
          width: 400,
          child: buildInput(controller: controller, focusNode: focus),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getTopLeft(find.byType(EditableText)) + const Offset(80, 10),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(focus.hasFocus, isTrue);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'qa-workflows-17910',
        selection: TextSelection.collapsed(offset: 18),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(controller.text, 'qa-workflows-17910');
    expect(controller.selection, const TextSelection.collapsed(offset: 18));
  });

  for (final placeholder in <String?>[null, 'Enter a name']) {
    testWidgets(
      'double tap selects the tapped word with placeholder $placeholder',
      (
        tester,
      ) async {
        final controller = TextEditingController(text: 'one second third');
        final focus = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focus.dispose);
        await tester.pumpObers(
          Center(
            child: SizedBox(
              width: 400,
              child: buildInput(
                controller: controller,
                focusNode: focus,
                placeholder: placeholder,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final render = tester
            .state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
        final point = render.localToGlobal(
          render.getLocalRectForCaret(const TextPosition(offset: 6)).center,
        );
        await tester.tapAt(point);
        await tester.pump(const Duration(milliseconds: 40));
        await tester.tapAt(point);
        await tester.pump();
        expect(controller.selection.start, 4);
        expect(controller.selection.end, 10);
        expect(controller.text, 'one second third');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'enabled input exposes editable web semantics and accessible focus',
    (tester) async {
      final handle = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpObers(buildInput(focusNode: focus));
      final node = tester.getSemantics(find.byType(EditableText));
      expect(node.flagsCollection.isEnabled, Tristate.isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      node.owner!.performAction(
        node.id,
        SemanticsAction.tap,
      );
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      handle.dispose();
    },
  );

  // ── Placeholder ────────────────────────────────────────────────────────────

  testWidgets('placeholder visible when controller text is empty', (
    tester,
  ) async {
    await tester.pumpObers(buildInput(placeholder: 'Enter text'));
    expect(find.text('Enter text'), findsOneWidget);
  });

  testWidgets('a multi-line placeholder sits on the first line', (
    tester,
  ) async {
    await tester.pumpObers(
      SizedBox(
        height: 200,
        child: buildInput(
          placeholder: 'Write something',
          maxLines: null,
        ),
      ),
    );

    final field = tester.getRect(find.byType(EditableText));
    final placeholder = tester.getRect(find.text('Write something'));
    expect(placeholder.top, field.top);
  });

  testWidgets('a single-line placeholder stays centred', (tester) async {
    await tester.pumpObers(
      SizedBox(height: 60, child: buildInput(placeholder: 'Search')),
    );

    final field = tester.getRect(find.byType(EditableText));
    final placeholder = tester.getRect(find.text('Search'));
    expect(placeholder.center.dy, closeTo(field.center.dy, 1));
  });

  testWidgets('dragging with the mouse selects text', (tester) async {
    final controller = TextEditingController(text: 'hello wonderful world');
    await tester.pumpObers(
      SizedBox(width: 400, child: buildInput(controller: controller)),
    );

    final field = tester.getRect(find.byType(EditableText));
    final gesture = await tester.startGesture(
      field.centerLeft + const Offset(2, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveTo(field.center);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(controller.selection.isCollapsed, isFalse);
  });

  testWidgets('dragging selects text in a field with a placeholder', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'hello wonderful world');
    await tester.pumpObers(
      SizedBox(
        width: 400,
        child: buildInput(controller: controller, placeholder: 'Write…'),
      ),
    );

    final field = tester.getRect(find.byType(EditableText));
    final gesture = await tester.startGesture(
      field.centerLeft + const Offset(2, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveTo(field.center);
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(controller.selection.isCollapsed, isFalse);
  });

  testWidgets('a click places the cursor and typing inserts there', (
    tester,
  ) async {
    final controller = TextEditingController(text: '10');
    addTearDown(controller.dispose);
    await tester.pumpObers(
      SizedBox(width: 400, child: buildInput(controller: controller)),
    );

    final field = tester.getRect(find.byType(EditableText));
    final gesture = await tester.startGesture(
      field.centerLeft + const Offset(1, 0),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.up();
    await tester.pumpAndSettle();

    expect(controller.selection.isCollapsed, isTrue);
    expect(controller.selection.baseOffset, 0);
  });

  testWidgets('selectAllOnFocus: a click selects all, typing replaces it', (
    tester,
  ) async {
    final controller = TextEditingController(text: '10');
    addTearDown(controller.dispose);
    await tester.pumpObers(
      SizedBox(
        width: 400,
        child: buildInput(controller: controller, selectAllOnFocus: true),
      ),
    );

    final field = tester.getRect(find.byType(EditableText));
    final gesture = await tester.startGesture(
      field.centerLeft + const Offset(1, 0),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.up();
    await tester.pumpAndSettle();

    expect(
      controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 2),
    );

    tester.testTextInput.updateEditingValue(
      controller.value.copyWith(
        text: '35',
        selection: const TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pump();
    expect(controller.text, '35');
  });

  testWidgets('selectAllOnFocus: a second click while focused places cursor', (
    tester,
  ) async {
    final controller = TextEditingController(text: '1000');
    addTearDown(controller.dispose);
    await tester.pumpObers(
      SizedBox(
        width: 400,
        child: buildInput(controller: controller, selectAllOnFocus: true),
      ),
    );

    final field = tester.getRect(find.byType(EditableText));
    for (var i = 0; i < 2; i++) {
      final g = await tester.startGesture(
        field.centerLeft + const Offset(1, 0),
        kind: PointerDeviceKind.mouse,
      );
      await g.up();
      await tester.pump(const Duration(seconds: 1));
    }

    expect(controller.selection.isCollapsed, isTrue);
  });

  testWidgets('without selectAllOnFocus focusing does not select', (
    tester,
  ) async {
    final controller = TextEditingController(text: '10');
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    await tester.pumpObers(
      SizedBox(
        width: 400,
        child: buildInput(controller: controller, focusNode: node),
      ),
    );
    node.requestFocus();
    await tester.pump();
    expect(controller.selection.isCollapsed, isTrue);
  });

  testWidgets('selectAllOnFocus selects when focused programmatically', (
    tester,
  ) async {
    final controller = TextEditingController(text: '10');
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    await tester.pumpObers(
      SizedBox(
        width: 400,
        child: buildInput(
          controller: controller,
          focusNode: node,
          selectAllOnFocus: true,
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    expect(
      controller.selection.extentOffset - controller.selection.baseOffset,
      2,
    );
  });

  testWidgets('a double tap selects the word', (tester) async {
    final controller = TextEditingController(text: 'hello world');
    await tester.pumpObers(
      SizedBox(width: 400, child: buildInput(controller: controller)),
    );

    final field = tester.getRect(find.byType(EditableText));
    final word = field.centerLeft + const Offset(8, 0);
    await tester.tapAt(word);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(word);
    await tester.pumpAndSettle();

    expect(controller.selection.textInside(controller.text), 'hello');
  });

  testWidgets('placeholder hidden when controller has text', (tester) async {
    final controller = TextEditingController(text: 'hello');
    await tester.pumpObers(
      buildInput(controller: controller, placeholder: 'Enter text'),
    );
    expect(find.text('Enter text'), findsNothing);
  });

  testWidgets('placeholder hides after text is entered', (tester) async {
    final controller = TextEditingController();
    await tester.pumpObers(
      buildInput(controller: controller, placeholder: 'Type here'),
    );
    expect(find.text('Type here'), findsOneWidget);

    controller.text = 'a';
    await tester.pump();
    expect(find.text('Type here'), findsNothing);
  });

  testWidgets('no placeholder widget when placeholder is null', (tester) async {
    await tester.pumpObers(buildInput());
    expect(
      find.descendant(
        of: find.byType(OiRawInput),
        matching: find.byType(Stack),
      ),
      findsNothing,
    );
  });

  // ── Leading / trailing ─────────────────────────────────────────────────────

  testWidgets('leading widget renders', (tester) async {
    await tester.pumpObers(
      buildInput(leading: const Text('L', key: Key('leading'))),
    );
    expect(find.byKey(const Key('leading')), findsOneWidget);
  });

  testWidgets('trailing widget renders', (tester) async {
    await tester.pumpObers(
      buildInput(trailing: const Text('R', key: Key('trailing'))),
    );
    expect(find.byKey(const Key('trailing')), findsOneWidget);
  });

  testWidgets('both leading and trailing render inside Row', (tester) async {
    await tester.pumpObers(
      buildInput(
        leading: const Text('L', key: Key('leading')),
        trailing: const Text('R', key: Key('trailing')),
      ),
    );
    expect(find.byType(Row), findsOneWidget);
    expect(find.byKey(const Key('leading')), findsOneWidget);
    expect(find.byKey(const Key('trailing')), findsOneWidget);
  });

  // ── onChanged ─────────────────────────────────────────────────────────────

  testWidgets('onChanged fires when text changes', (tester) async {
    final received = <String>[];
    await tester.pumpObers(buildInput(onChanged: received.add));
    await tester.enterText(find.byType(EditableText), 'hi');
    expect(received, isNotEmpty);
    expect(received.last, 'hi');
  });

  // ── onSubmitted ───────────────────────────────────────────────────────────

  testWidgets('onSubmitted fires on submit action', (tester) async {
    final submitted = <String>[];
    await tester.pumpObers(
      buildInput(onSubmitted: submitted.add, onChanged: (_) {}),
    );
    await tester.enterText(find.byType(EditableText), 'send');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, contains('send'));
  });

  // ── enabled = false ───────────────────────────────────────────────────────

  testWidgets('enabled=false makes field readOnly', (tester) async {
    final controller = TextEditingController(text: 'initial');
    await tester.pumpObers(buildInput(controller: controller, enabled: false));
    final et = tester.widget<EditableText>(find.byType(EditableText));
    expect(et.readOnly, isTrue);
  });

  testWidgets('disabling releases focus and reenabling permits editing', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'MISSING');
    final focus = FocusNode();
    final enabled = ValueNotifier(true);
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    addTearDown(enabled.dispose);
    await tester.pumpObers(
      ValueListenableBuilder<bool>(
        valueListenable: enabled,
        builder: (context, value, child) => buildInput(
          controller: controller,
          focusNode: focus,
          enabled: value,
        ),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 7);

    enabled.value = false;
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isFalse);
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isFalse);
    expect(controller.text, 'MISSING');
    expect(
      controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 7),
    );

    focus.canRequestFocus = false;
    enabled.value = true;
    await tester.pumpAndSettle();
    expect(focus.canRequestFocus, isFalse);
    focus.canRequestFocus = true;
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    await tester.enterText(find.byType(EditableText), 'lunch15');
    expect(controller.text, 'lunch15');
  });

  // ── obscureText ───────────────────────────────────────────────────────────

  testWidgets('obscureText passed through to EditableText', (tester) async {
    await tester.pumpObers(buildInput(obscureText: true));
    final et = tester.widget<EditableText>(find.byType(EditableText));
    expect(et.obscureText, isTrue);
  });

  testWidgets('obscureText false by default', (tester) async {
    await tester.pumpObers(buildInput());
    final et = tester.widget<EditableText>(find.byType(EditableText));
    expect(et.obscureText, isFalse);
  });

  // ── maxLines ──────────────────────────────────────────────────────────────

  testWidgets('maxLines passed through to EditableText', (tester) async {
    await tester.pumpObers(buildInput(maxLines: 4));
    final et = tester.widget<EditableText>(find.byType(EditableText));
    expect(et.maxLines, 4);
  });

  testWidgets('maxLines null (unlimited) passed through', (tester) async {
    await tester.pumpObers(buildInput(maxLines: null));
    final et = tester.widget<EditableText>(find.byType(EditableText));
    expect(et.maxLines, isNull);
  });

  // ── reducedMotion ─────────────────────────────────────────────────────────

  testWidgets('ensureVisible uses Duration.zero when reducedMotion', (
    tester,
  ) async {
    final focusNode = FocusNode();
    final scrollController = ScrollController();
    await tester.pumpObers(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: SizedBox(
          height: 200,
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                const SizedBox(height: 800),
                buildInput(focusNode: focusNode, placeholder: 'input'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Scroll position starts at 0 — the input is off-screen.
    expect(scrollController.offset, 0.0);

    // Focus the input, which triggers ensureVisible.
    focusNode.requestFocus();
    // One pump to process the focus change, one for the post-frame callback.
    await tester.pump();
    await tester.pump();

    // With Duration.zero, the scroll should have jumped instantly —
    // no animation frames needed. The offset must be non-zero.
    expect(scrollController.offset, greaterThan(0));
    expect(find.byType(EditableText), findsOneWidget);

    scrollController.dispose();
  });
}
