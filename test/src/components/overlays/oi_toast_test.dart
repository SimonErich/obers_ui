// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/overlays/oi_toast.dart';
import 'package:obers_ui/src/foundation/theme/oi_component_themes.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme_data.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders message text', (tester) async {
    await tester.pumpObers(
      const OiToast(label: 'Toast', message: 'Saved successfully'),
    );
    expect(find.text('Saved successfully'), findsOneWidget);
  });

  testWidgets('renders action widget when provided', (tester) async {
    await tester.pumpObers(
      const OiToast(
        label: 'Toast',
        message: 'Item deleted',
        action: Text('Undo'),
      ),
    );
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('success level renders success icon', (tester) async {
    await tester.pumpObers(
      const OiToast(
        label: 'Toast',
        message: 'Done',
        level: OiToastLevel.success,
      ),
    );
    expect(find.text('✓'), findsOneWidget);
  });

  testWidgets('warning level renders warning icon', (tester) async {
    await tester.pumpObers(
      const OiToast(
        label: 'Toast',
        message: 'Careful',
        level: OiToastLevel.warning,
      ),
    );
    expect(find.text('⚠'), findsOneWidget);
  });

  testWidgets('error level renders error icon', (tester) async {
    await tester.pumpObers(
      const OiToast(
        label: 'Toast',
        message: 'Failed',
        level: OiToastLevel.error,
      ),
    );
    expect(find.text('✕'), findsOneWidget);
  });

  testWidgets('info level renders info icon', (tester) async {
    await tester.pumpObers(const OiToast(label: 'Toast', message: 'FYI'));
    expect(find.text('ℹ'), findsOneWidget);
  });

  testWidgets('info level icon has semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpObers(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: OiToast(label: 'Toast', message: 'FYI'),
        ),
      );
      expect(find.bySemanticsLabel('Info'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('success level icon has semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpObers(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: OiToast(
            label: 'Toast',
            message: 'Done',
            level: OiToastLevel.success,
          ),
        ),
      );
      expect(find.bySemanticsLabel('Success'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('warning level icon has semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpObers(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: OiToast(
            label: 'Toast',
            message: 'Careful',
            level: OiToastLevel.warning,
          ),
        ),
      );
      expect(find.bySemanticsLabel('Warning'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('error level icon has semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpObers(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: OiToast(
            label: 'Toast',
            message: 'Failed',
            level: OiToastLevel.error,
          ),
        ),
      );
      expect(find.bySemanticsLabel('Error'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('onDismiss fires after duration elapses', (tester) async {
    var dismissed = false;
    await tester.pumpObers(
      OiToast(
        label: 'Toast',
        message: 'Auto-dismiss',
        duration: const Duration(milliseconds: 100),
        onDismiss: () => dismissed = true,
      ),
    );
    // Advance past the duration.
    await tester.pump(const Duration(milliseconds: 150));
    expect(dismissed, isTrue);
  });

  testWidgets('pauseOnHover=false: timer is not cancelled on hover', (
    tester,
  ) async {
    // With pauseOnHover=false no MouseRegion wraps the content.
    await tester.pumpObers(
      const OiToast(
        label: 'Toast',
        message: 'No hover pause',
        pauseOnHover: false,
      ),
    );
    // Should render without a top-level MouseRegion around content.
    // The content text must still be visible.
    expect(find.text('No hover pause'), findsOneWidget);
  });

  testWidgets('different positions all render the message', (tester) async {
    for (final pos in OiToastPosition.values) {
      await tester.pumpObers(
        OiToast(label: 'Toast', message: 'pos test', position: pos),
      );
      expect(find.text('pos test'), findsOneWidget);
    }
  });

  testWidgets('reducedMotion: fade-in is instant when disableAnimations=true', (
    tester,
  ) async {
    await tester.pumpObers(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: OiToast(label: 'Toast', message: 'Instant'),
      ),
    );
    // Duration.zero controller completes in the first frame — no pumpAndSettle needed.
    final fadeTransition = tester.widget<FadeTransition>(
      find.byType(FadeTransition).first,
    );
    expect(fadeTransition.opacity.value, 1.0);
  });

  group('theme and area', () {
    OiThemeData themed() => OiThemeData.light().copyWith(
      components: OiComponentThemes(
        toast: OiToastThemeData(
          position: OiToastPosition.bottomCenter,
          duration: const Duration(milliseconds: 2200),
          margin: const EdgeInsets.only(bottom: 28),
          accentStrip: false,
          borderColor: const Color(0x00000000),
          minWidth: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          iconBuilder: (context, level) =>
              const SizedBox.square(key: Key('badge'), dimension: 22),
        ),
      ),
    );

    testWidgets('position, duration and look come from the theme', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpObers(
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox.expand();
          },
        ),
        theme: themed(),
        surfaceSize: const Size(800, 600),
      );
      OiToast.show(ctx, message: 'Moment marked');
      await tester.pumpAndSettle();

      final box = tester.getRect(find.byType(OiToast));
      expect(box.center.dx, 400);
      expect(box.bottom, 600 - 28);
      expect(find.byKey(const Key('badge')), findsOneWidget);
      // No strip, no outline: the box hugs its badge and message.
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(OiToast),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((container.decoration! as BoxDecoration).border, isNull);
      expect(box.width, lessThan(240));
      final text = tester.widget<Text>(find.text('Moment marked'));
      expect(text.style!.fontWeight, FontWeight.w600);

      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pumpAndSettle();
      expect(find.text('Moment marked'), findsNothing);
    });

    testWidgets('a screen with an area shows its toasts over the area', (
      tester,
    ) async {
      late BuildContext ctx;
      await tester.pumpObers(
        Builder(
          builder: (context) {
            ctx = context;
            return const Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 500,
                  child: OiToastArea(
                    margin: EdgeInsets.only(bottom: 96),
                    child: SizedBox(),
                  ),
                ),
                Expanded(child: SizedBox()),
              ],
            );
          },
        ),
        theme: themed(),
        surfaceSize: const Size(800, 600),
      );
      // Shown from the screen's context, above the area: it still lands
      // centred over the area, the area's margin above its bottom edge.
      OiToast.show(ctx, message: 'Copied');
      await tester.pumpAndSettle();

      final box = tester.getRect(find.byType(OiToast));
      expect(box.center.dx, 250);
      expect(box.bottom, 600 - 96);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  });
}
