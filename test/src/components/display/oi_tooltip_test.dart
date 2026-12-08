// Tests do not require documentation comments.

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/display/oi_tooltip.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('tooltip hidden by default', (tester) async {
    await tester.pumpObers(
      const OiTooltip(
        label: 'Tip',
        message: 'Tip text',
        child: Text('hover me'),
      ),
    );
    expect(find.text('Tip text'), findsNothing);
  });

  testWidgets('long-press shows tooltip', (tester) async {
    await tester.pumpObers(
      const OiTooltip(
        label: 'Tip',
        message: 'Tip text',
        showDelay: Duration.zero,
        child: Text('hold me'),
      ),
    );
    await tester.longPress(find.text('hold me'));
    await tester.pump();
    expect(find.text('Tip text'), findsOneWidget);
  });

  testWidgets('tooltip auto-dismisses after 2s on long-press', (tester) async {
    await tester.pumpObers(
      const OiTooltip(
        label: 'Tip',
        message: 'Gone soon',
        showDelay: Duration.zero,
        child: Text('hold me'),
      ),
    );
    await tester.longPress(find.text('hold me'));
    await tester.pump();
    expect(find.text('Gone soon'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Gone soon'), findsNothing);
  });

  testWidgets('hover shows tooltip after delay', (tester) async {
    await tester.pumpObers(
      const OiTooltip(
        label: 'Tip',
        message: 'Hover tip',
        showDelay: Duration(milliseconds: 100),
        child: Text('hover me'),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: tester.getCenter(find.text('hover me')));
    addTearDown(gesture.removePointer);
    await tester.pump();

    // Before delay — not visible.
    expect(find.text('Hover tip'), findsNothing);

    // After delay — visible.
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Hover tip'), findsOneWidget);
  });

  testWidgets('pressing the anchor hides the tooltip until re-entry', (
    tester,
  ) async {
    await tester.pumpObers(
      const Center(
        child: OiTooltip(
          label: 'Tip',
          message: 'Hover tip',
          showDelay: Duration(milliseconds: 100),
          child: SizedBox(width: 80, height: 40, child: Text('press me')),
        ),
      ),
    );
    final at = tester.getCenter(find.text('press me'));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: at);
    addTearDown(gesture.removePointer);
    await tester.pump();

    // A click before the delay cancels the pending tooltip…
    await gesture.down(at);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hover tip'), findsNothing);

    // …and it comes back only after the pointer leaves and returns.
    await gesture.moveTo(const Offset(5, 5));
    await tester.pump();
    await gesture.moveTo(at);
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Hover tip'), findsOneWidget);

    // A click on a visible tooltip's anchor hides it.
    await gesture.down(at);
    await tester.pump();
    expect(find.text('Hover tip'), findsNothing);
    await gesture.up();
  });

  testWidgets('hover shows tooltip immediately when reducedMotion', (
    tester,
  ) async {
    await tester.pumpObers(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: OiTooltip(
          label: 'Tip',
          message: 'Instant tip',
          child: Text('hover me'),
        ),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: tester.getCenter(find.text('hover me')));
    addTearDown(gesture.removePointer);
    await tester.pump();

    // With reducedMotion, the tooltip should appear immediately — no delay.
    expect(find.text('Instant tip'), findsOneWidget);
  });

  testWidgets('rich content overrides message', (tester) async {
    await tester.pumpObers(
      const OiTooltip(
        label: 'Tip',
        message: 'plain',
        showDelay: Duration.zero,
        content: Text('rich content'),
        child: Text('hold me'),
      ),
    );
    await tester.longPress(find.text('hold me'));
    await tester.pump();
    expect(find.text('rich content'), findsOneWidget);
    expect(find.text('plain'), findsNothing);
  });

  testWidgets('a button with a tooltip is named once, not twice', (
    tester,
  ) async {
    await tester.pumpObers(
      OiTooltip(
        label: 'Copy',
        message: 'Copy',
        child: OiTappable(
          onTap: () {},
          semanticLabel: 'Copy',
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Copy'), findsOneWidget);
  });
}
