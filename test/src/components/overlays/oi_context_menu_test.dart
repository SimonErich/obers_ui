// Tests do not require documentation comments.

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/overlays/oi_context_menu.dart';
import 'package:obers_ui/src/foundation/oi_icons.dart';
import 'package:obers_ui/src/primitives/display/oi_icon.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  // ── Trigger tests ────────────────────────────────────────────────────────

  group('OiContextMenu triggers', () {
    testWidgets('long-press shows menu items', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(label: 'Copy'),
            OiMenuItem(label: 'Paste'),
          ],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);
    });

    testWidgets('right-click shows menu (secondary pointer button)', (
      tester,
    ) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Right-click item')],
          child: Text('target'),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('target')),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Right-click item'), findsOneWidget);
    });

    testWidgets('enabled=false suppresses context menu', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Hidden')],
          enabled: false,
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Hidden'), findsNothing);
    });

    testWidgets('re-triggering closes old menu and opens new one', (
      tester,
    ) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Item')],
          child: SizedBox(width: 300, height: 200, child: Text('target')),
        ),
      );
      // Open first time.
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Item'), findsOneWidget);

      // Open again (simulates right-clicking elsewhere).
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      // Should still show exactly one menu, not two stacked.
      expect(find.text('Item'), findsOneWidget);
    });
  });

  // ── Dismissal tests ──────────────────────────────────────────────────────

  group('OiContextMenu dismissal', () {
    testWidgets('tapping an item calls onTap and closes menu', (tester) async {
      var tapped = false;
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Action', onTap: () => tapped = true)],
          child: const Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
      expect(find.text('Action'), findsNothing);
    });

    testWidgets('tapping barrier closes the menu', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'CloseMe')],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('CloseMe'), findsOneWidget);

      await tester.tapAt(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(find.text('CloseMe'), findsNothing);
    });

    testWidgets('Escape key dismisses the menu', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Item')],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Item'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Item'), findsNothing);
    });
  });

  // ── Item state tests ─────────────────────────────────────────────────────

  group('OiContextMenu item states', () {
    testWidgets('disabled item does not call onTap', (tester) async {
      var tapped = false;
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(
              label: 'Disabled',
              enabled: false,
              onTap: () => tapped = true,
            ),
          ],
          child: const Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tapped, isFalse);
    });

    testWidgets('OiMenuDivider renders as divider (no text)', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(label: 'Above'),
            OiMenuDivider(),
            OiMenuItem(label: 'Below'),
          ],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Above'), findsOneWidget);
      expect(find.text('Below'), findsOneWidget);
    });

    testWidgets('shortcut text is displayed', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Save', shortcut: 'Cmd+S')],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Cmd+S'), findsOneWidget);
    });

    testWidgets('checked=true renders OiIcons.check icon', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(label: 'Checked', checked: true),
            OiMenuItem(label: 'Unchecked', checked: false),
          ],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      // Verify the check icon is present for checked=true.
      final checkIcons = tester.widgetList<OiIcon>(
        find.byWidgetPredicate((w) => w is OiIcon && w.icon == OiIcons.check),
      );
      expect(checkIcons, hasLength(1));
    });

    testWidgets('sub-menu item shows chevron indicator', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(
              label: 'Share',
              children: [
                OiMenuItem(label: 'Email'),
                OiMenuItem(label: 'Link'),
              ],
            ),
          ],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget);
      // Chevron icon should be present.
      final chevrons = tester.widgetList<OiIcon>(
        find.byWidgetPredicate(
          (w) => w is OiIcon && w.icon == OiIcons.chevronRight,
        ),
      );
      expect(chevrons, isNotEmpty);
      // Sub-menu items should not be visible until triggered.
      expect(find.text('Email'), findsNothing);
    });
  });

  // ── Keyboard navigation tests ────────────────────────────────────────────

  group('OiContextMenu keyboard navigation', () {
    testWidgets('arrow down/up cycles through items, Enter activates', (
      tester,
    ) async {
      var lastTapped = '';
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(label: 'First', onTap: () => lastTapped = 'First'),
            OiMenuItem(label: 'Second', onTap: () => lastTapped = 'Second'),
          ],
          child: const Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();

      // Down → First, Down → Second, Enter → activate.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(lastTapped, 'Second');
    });

    testWidgets('Space key activates focused item', (tester) async {
      var tapped = false;
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Action', onTap: () => tapped = true)],
          child: const Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('dividers are skipped during keyboard navigation', (
      tester,
    ) async {
      var lastTapped = '';
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(label: 'First', onTap: () => lastTapped = 'First'),
            const OiMenuDivider(),
            OiMenuItem(label: 'Third', onTap: () => lastTapped = 'Third'),
          ],
          child: const Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();

      // Down → First, Down → should skip divider → Third.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(lastTapped, 'Third');
    });

    testWidgets('disabled items are skipped during keyboard navigation', (
      tester,
    ) async {
      var lastTapped = '';
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(label: 'First', onTap: () => lastTapped = 'First'),
            const OiMenuItem(label: 'Disabled', enabled: false),
            OiMenuItem(label: 'Third', onTap: () => lastTapped = 'Third'),
          ],
          child: const Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();

      // Down → First, Down → should skip disabled → Third.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(lastTapped, 'Third');
    });

    testWidgets('right-arrow opens sub-menu via keyboard', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [
            OiMenuItem(
              label: 'Share',
              children: [
                OiMenuItem(label: 'Email'),
                OiMenuItem(label: 'Link'),
              ],
            ),
          ],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();

      // Focus "Share" then press right-arrow to open sub-menu.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Link'), findsOneWidget);
    });
  });

  // ── Animation tests ──────────────────────────────────────────────────────

  group('OiContextMenu animation', () {
    testWidgets('FadeTransition and ScaleTransition are present', (
      tester,
    ) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Animated')],
          child: Text('target'),
        ),
      );
      await tester.longPress(find.text('target'));
      await tester.pump();
      expect(find.byType(FadeTransition), findsWidgets);
      expect(find.byType(ScaleTransition), findsWidgets);
      await tester.pumpAndSettle();
    });
  });

  // ── Positioning tests ────────────────────────────────────────────────────

  group('OiContextMenu positioning', () {
    testWidgets('menu clamps to screen edges', (tester) async {
      await tester.pumpObers(
        const OiContextMenu(
          label: 'Test menu',
          items: [OiMenuItem(label: 'Edge item')],
          child: Align(alignment: Alignment.bottomRight, child: Text('target')),
        ),
        surfaceSize: const Size(400, 400),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      expect(find.text('Edge item'), findsOneWidget);
    });
  });

  // ── Scrolling tests ──────────────────────────────────────────────────────

  group('OiContextMenu scrolling', () {
    testWidgets('menu with many items contains a SingleChildScrollView', (
      tester,
    ) async {
      await tester.pumpObers(
        OiContextMenu(
          label: 'Test menu',
          items: [for (var i = 0; i < 50; i++) OiMenuItem(label: 'Item $i')],
          child: const Text('target'),
        ),
        surfaceSize: const Size(400, 400),
      );
      await tester.longPress(find.text('target'));
      await tester.pumpAndSettle();
      // Verify scrolling is in place.
      expect(find.byType(SingleChildScrollView), findsWidgets);
      // First few items should be visible.
      expect(find.text('Item 0'), findsOneWidget);
    });
  });

  // ── Model unit tests ─────────────────────────────────────────────────────

  group('OiMenuItem', () {
    test('OiMenuDivider is a subtype of OiMenuItem', () {
      const divider = OiMenuDivider();
      expect(divider, isA<OiMenuItem>());
      expect(divider.label, '');
    });

    test('default values are correct', () {
      const item = OiMenuItem(label: 'Test');
      expect(item.enabled, isTrue);
      expect(item.destructive, isFalse);
      expect(item.icon, isNull);
      expect(item.shortcut, isNull);
      expect(item.checked, isNull);
      expect(item.children, isNull);
      expect(item.semanticLabel, isNull);
      expect(item.onTap, isNull);
    });
  });

  group('OiContextMenu.anchored', () {
    const trigger = Key('trigger');
    var picked = <String>[];

    setUp(() => picked = []);

    Widget menu({
      Alignment at = Alignment.topLeft,
      OiMenuAlignment alignment = OiMenuAlignment.start,
    }) => Align(
      alignment: at,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: OiContextMenu.anchored(
          label: 'Sort',
          alignment: alignment,
          items: [
            OiMenuItem(label: 'Newest', onTap: () => picked.add('Newest')),
            OiMenuItem(label: 'Oldest', onTap: () => picked.add('Oldest')),
          ],
          builder: (context, menu) => OiTappable(
            key: trigger,
            onTap: menu.open,
            semanticLabel: menu.expanded ? 'Sort, open' : 'Sort',
            child: const SizedBox(width: 120, height: 40),
          ),
        ),
      ),
    );

    Rect panelRect(WidgetTester tester) => tester.getRect(
      find
          .ancestor(of: find.text('Newest'), matching: find.byType(Container))
          .last,
    );

    testWidgets('opens under the trigger, left edges aligned', (tester) async {
      await tester.pumpObers(menu(), surfaceSize: const Size(800, 600));
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      final anchor = tester.getRect(find.byKey(trigger));
      final panel = panelRect(tester);
      expect(panel.left, anchor.left);
      expect(panel.top, anchor.bottom + 6);
    });

    testWidgets('end alignment lines up the right edges', (tester) async {
      await tester.pumpObers(
        menu(at: Alignment.topRight, alignment: OiMenuAlignment.end),
        surfaceSize: const Size(800, 600),
      );
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      final anchor = tester.getRect(find.byKey(trigger));
      expect(panelRect(tester).right, anchor.right);
    });

    testWidgets('flips above a trigger near the bottom edge', (tester) async {
      await tester.pumpObers(
        menu(at: Alignment.bottomLeft),
        surfaceSize: const Size(800, 600),
      );
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      final anchor = tester.getRect(find.byKey(trigger));
      expect(panelRect(tester).bottom, anchor.top - 6);
    });

    group('a menu longer than the screen', () {
      Widget long() => Padding(
        padding: const EdgeInsets.only(left: 40, top: 100),
        child: Align(
          alignment: Alignment.topLeft,
          child: OiContextMenu.anchored(
            label: 'People',
            items: [
              for (var i = 0; i < 60; i++)
                OiMenuItem(label: 'Person $i', onTap: () {}),
            ],
            builder: (context, menu) => OiTappable(
              key: trigger,
              onTap: menu.open,
              semanticLabel: 'People',
              child: const SizedBox(width: 120, height: 40),
            ),
          ),
        ),
      );

      Rect longPanel(WidgetTester tester) => tester.getRect(
        find
            .ancestor(
              of: find.text('Person 0'),
              matching: find.byType(Container),
            )
            .last,
      );

      testWidgets('stays under its trigger and scrolls instead', (
        tester,
      ) async {
        await tester.pumpObers(long(), surfaceSize: const Size(800, 600));
        await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();

        final anchor = tester.getRect(find.byKey(trigger));
        final panel = longPanel(tester);
        expect(panel.top, anchor.bottom + 6, reason: 'trigger stays visible');
        expect(panel.bottom, lessThanOrEqualTo(600));
        expect(find.text('Person 59').hitTestable(), findsNothing);
      });

      testWidgets('arrow keys scroll the focused row into view', (
        tester,
      ) async {
        await tester.pumpObers(long(), surfaceSize: const Size(800, 600));
        await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();

        // Up from nothing wraps to the last row, far below the fold.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        final panel = longPanel(tester);
        final last = tester.getRect(find.text('Person 59'));
        expect(last.bottom, lessThanOrEqualTo(panel.bottom));
        expect(last.top, greaterThanOrEqualTo(panel.top));

        // Down wraps back to the first row, which scrolls back in.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.text('Person 0')).top,
          greaterThanOrEqualTo(longPanel(tester).top),
        );
      });
    });

    testWidgets('matchTriggerWidth makes a select list as wide as its field', (
      tester,
    ) async {
      Widget select({required bool match}) => Align(
        alignment: Alignment.topLeft,
        child: OiContextMenu.anchored(
          label: 'Theme',
          matchTriggerWidth: match,
          items: [OiMenuItem(label: 'Newest', onTap: () {})],
          builder: (context, menu) => OiTappable(
            key: trigger,
            onTap: menu.open,
            semanticLabel: 'Theme',
            child: const SizedBox(width: 420, height: 44),
          ),
        ),
      );
      await tester.pumpObers(
        select(match: true),
        surfaceSize: const Size(800, 600),
      );
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(panelRect(tester).width, 420);

      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      await tester.pumpObers(
        select(match: false),
        surfaceSize: const Size(800, 600),
      );
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(panelRect(tester).width, lessThan(420), reason: 'sized to items');
    });

    testWidgets('typing a letter jumps to the row it starts', (tester) async {
      await tester.pumpObers(menu(), surfaceSize: const Size(800, 600));
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, ['Oldest']);
    });

    testWidgets('repeating a letter walks its rows; a prefix narrows', (
      tester,
    ) async {
      final names = Align(
        alignment: Alignment.topLeft,
        child: OiContextMenu.anchored(
          label: 'Said by',
          items: [
            for (final name in ['Anna', 'Alex', 'Bob', 'Alexandra'])
              OiMenuItem(label: name, onTap: () => picked.add(name)),
          ],
          builder: (context, menu) => OiTappable(
            key: trigger,
            onTap: menu.open,
            semanticLabel: 'Said by',
            child: const SizedBox(width: 120, height: 40),
          ),
        ),
      );
      await tester.pumpObers(names, surfaceSize: const Size(800, 600));
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, ['Alex'], reason: 'a, a: Anna, then Alex');

      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      for (final key in [
        LogicalKeyboardKey.keyA,
        LogicalKeyboardKey.keyL,
        LogicalKeyboardKey.keyE,
        LogicalKeyboardKey.keyX,
        LogicalKeyboardKey.keyA,
      ]) {
        await tester.sendKeyEvent(key);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked.last, 'Alexandra');
    });

    testWidgets('a second click on the trigger closes the menu', (
      tester,
    ) async {
      await tester.pumpObers(menu(), surfaceSize: const Size(800, 600));
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsOneWidget);

      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsNothing);

      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsOneWidget, reason: 'and reopens');
    });

    testWidgets('opens from the keyboard and returns focus on close', (
      tester,
    ) async {
      await tester.pumpObers(menu(), surfaceSize: const Size(800, 600));
      final node = Focus.of(
        tester.element(
          find.descendant(
            of: find.byKey(trigger),
            matching: find.byType(GestureDetector),
          ),
        ),
      )..requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(picked, ['Oldest']);
      expect(find.text('Newest'), findsNothing);
      expect(node.hasFocus, isTrue);
    });

    testWidgets('isOpen reaches the trigger', (tester) async {
      await tester.pumpObers(menu(), surfaceSize: const Size(800, 600));
      expect(find.bySemanticsLabel('Sort'), findsOneWidget);
      await tester.tap(find.byKey(trigger), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Sort, open'), findsOneWidget);
    });
  });
}
