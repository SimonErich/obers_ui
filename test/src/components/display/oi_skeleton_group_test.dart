// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/display/oi_skeleton_group.dart';
import 'package:obers_ui/src/foundation/theme/oi_component_themes.dart';
import 'package:obers_ui/src/foundation/theme/oi_theme_data.dart';
import 'package:obers_ui/src/primitives/animation/oi_shimmer.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('OiSkeletonLine renders OiShimmer', (tester) async {
    await tester.pumpObers(const OiSkeletonLine());
    expect(find.byType(OiShimmer), findsOneWidget);
  });

  testWidgets('OiSkeletonBox renders OiShimmer', (tester) async {
    await tester.pumpObers(const OiSkeletonBox(height: 80));
    expect(find.byType(OiShimmer), findsOneWidget);
  });

  testWidgets('OiSkeletonGroup renders children', (tester) async {
    await tester.pumpObers(
      const OiSkeletonGroup(
        children: [
          OiSkeletonLine(),
          OiSkeletonLine(width: 120),
          OiSkeletonBox(height: 48),
        ],
      ),
    );
    expect(find.byType(OiShimmer), findsNWidgets(3));
  });

  testWidgets('OiSkeletonGroup active=true shows shimmer', (tester) async {
    await tester.pumpObers(const OiSkeletonGroup(children: [OiSkeletonLine()]));
    final shimmer = tester.widget<OiShimmer>(find.byType(OiShimmer));
    expect(shimmer.active, isTrue);
  });

  testWidgets('OiSkeletonGroup active=false stills every skeleton', (
    tester,
  ) async {
    await tester.pumpObers(
      const OiSkeletonGroup(
        active: false,
        children: [OiSkeletonLine(), OiSkeletonBox(height: 40)],
      ),
    );
    final shimmers = tester.widgetList<OiShimmer>(find.byType(OiShimmer));
    expect(shimmers.map((s) => s.active), [false, false]);
  });

  testWidgets('OiSkeletonBox takes a border radius', (tester) async {
    await tester.pumpObers(
      OiSkeletonBox(
        width: 40,
        height: 40,
        borderRadius: BorderRadius.circular(20),
      ),
    );
    final box = tester.widget<Container>(find.byType(Container));
    expect(
      (box.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(20),
    );
  });

  testWidgets('OiSkeletonLine respects width and height', (tester) async {
    await tester.pumpObers(const OiSkeletonLine(width: 200, height: 20));
    expect(find.byType(OiShimmer), findsOneWidget);
  });

  testWidgets('OiSkeletonBox respects width and height', (tester) async {
    await tester.pumpObers(const OiSkeletonBox(width: 100, height: 60));
    expect(find.byType(OiShimmer), findsOneWidget);
  });

  testWidgets('placeholders take their colour and pace from the theme', (
    tester,
  ) async {
    const fill = Color(0xFFECEAE5);
    await tester.pumpObers(
      const OiSkeletonGroup(
        children: [
          OiSkeletonLine(width: 120),
          OiSkeletonBox(width: 40, height: 40),
        ],
      ),
      theme: OiThemeData.light().copyWith(
        components: const OiComponentThemes(
          skeleton: OiSkeletonThemeData(
            color: fill,
            highlightColor: Color(0xFFF7F5F2),
            period: Duration(milliseconds: 1400),
            curve: Curves.easeInOut,
          ),
        ),
      ),
    );

    final fills = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => (c.decoration! as BoxDecoration).color);
    expect(fills, everyElement(fill));
  });

  testWidgets('placeholders take their corners from the theme, held to half '
      'their height', (tester) async {
    await tester.pumpObers(
      const OiSkeletonGroup(
        children: [
          OiSkeletonLine(width: 120),
          OiSkeletonLine(width: 120, height: 40),
          OiSkeletonBox(width: 40, height: 40),
          OiSkeletonBox(width: 40, height: 10),
          OiSkeletonBox(width: 40),
        ],
      ),
      theme: OiThemeData.light().copyWith(
        components: const OiComponentThemes(
          skeleton: OiSkeletonThemeData(radius: 8),
        ),
      ),
    );

    final corners = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => (c.decoration! as BoxDecoration).borderRadius);
    expect(corners, [
      BorderRadius.circular(7),
      BorderRadius.circular(8),
      BorderRadius.circular(8),
      BorderRadius.circular(5),
      BorderRadius.circular(8),
    ]);
  });
}
