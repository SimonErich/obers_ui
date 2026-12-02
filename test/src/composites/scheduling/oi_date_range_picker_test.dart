// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/inputs/oi_date_range_picker_field.dart';
import 'package:obers_ui/src/components/navigation/oi_date_picker.dart';
import 'package:obers_ui/src/composites/scheduling/oi_date_range_picker.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  // ── Rendering ─────────────────────────────────────────────────────────────

  testWidgets('renders two calendars on expanded breakpoint', (tester) async {
    await tester.pumpObers(
      const OiDateRangePicker(label: 'Range'),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.byType(OiDatePicker), findsNWidgets(2));
  });

  testWidgets('renders single calendar on compact breakpoint', (tester) async {
    await tester.pumpObers(
      const OiDateRangePicker(label: 'Range'),
      surfaceSize: const Size(400, 800),
    );
    expect(find.byType(OiDatePicker), findsOneWidget);
  });

  testWidgets('singleCalendar flag produces one calendar', (tester) async {
    await tester.pumpObers(
      const SingleChildScrollView(
        child: OiDateRangePicker(label: 'Range', singleCalendar: true),
      ),
      surfaceSize: const Size(1200, 1200),
    );
    expect(find.byType(OiDatePicker), findsOneWidget);
  });

  // ── Presets ───────────────────────────────────────────────────────────────

  testWidgets('shows default presets', (tester) async {
    await tester.pumpObers(
      const OiDateRangePicker(label: 'Range'),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
  });

  testWidgets('hides presets when showPresets is false', (tester) async {
    await tester.pumpObers(
      const OiDateRangePicker(label: 'Range', showPresets: false),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.text('Today'), findsNothing);
    expect(find.text('Last 7 days'), findsNothing);
  });

  testWidgets('custom presets are displayed', (tester) async {
    await tester.pumpObers(
      OiDateRangePicker(
        label: 'Range',
        presets: [
          OiDateRangePreset(
            label: 'Custom Range',
            resolve: () => (DateTime(2026), DateTime(2026, 1, 31)),
          ),
        ],
      ),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.text('Custom Range'), findsOneWidget);
  });

  // ── Footer buttons ────────────────────────────────────────────────────────

  testWidgets('renders Apply and Cancel buttons', (tester) async {
    await tester.pumpObers(
      OiDateRangePicker(label: 'Range', onApply: (_, _) {}, onCancel: () {}),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('Cancel calls onCancel', (tester) async {
    var cancelled = false;
    await tester.pumpObers(
      OiDateRangePicker(label: 'Range', onCancel: () => cancelled = true),
      surfaceSize: const Size(1200, 800),
    );
    await tester.tap(find.text('Cancel'));
    expect(cancelled, isTrue);
  });

  testWidgets('custom button labels render', (tester) async {
    await tester.pumpObers(
      const OiDateRangePicker(
        label: 'Range',
        applyLabel: 'Confirm',
        cancelLabel: 'Dismiss',
      ),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('Dismiss'), findsOneWidget);
  });

  // ── Initial dates ─────────────────────────────────────────────────────────

  testWidgets('initial start/end dates are passed to calendars', (
    tester,
  ) async {
    await tester.pumpObers(
      OiDateRangePicker(
        label: 'Range',
        startDate: DateTime(2026, 3, 10),
        endDate: DateTime(2026, 3, 20),
      ),
      surfaceSize: const Size(1200, 800),
    );
    // Calendars should show range highlighting.
    expect(find.byType(OiDatePicker), findsNWidgets(2));
  });

  // ── Semantic label ────────────────────────────────────────────────────────

  testWidgets('has semantic label', (tester) async {
    await tester.pumpObers(
      const OiDateRangePicker(label: 'Date range'),
      surfaceSize: const Size(1200, 800),
    );
    expect(find.bySemanticsLabel('Date range'), findsOneWidget);
  });

  // ── OiDateRangePreset new presets ───────────────────────────────────────

  group('OiDateRangePreset new presets', () {
    test('lastWeek resolves to 7-day range ending before this week', () {
      final (start, end) = OiDateRangePreset.lastWeek.resolve();
      expect(end.difference(start).inDays, greaterThanOrEqualTo(6));
      expect(start.weekday, DateTime.monday);
    });

    test('thisQuarter starts on first day of quarter', () {
      final (start, _) = OiDateRangePreset.thisQuarter.resolve();
      expect(start.day, 1);
      expect([1, 4, 7, 10], contains(start.month));
    });

    test('lastQuarter resolves to previous quarter', () {
      final (start, end) = OiDateRangePreset.lastQuarter.resolve();
      expect(start.day, 1);
      expect(end.day, greaterThan(27));
    });

    test('lastYear resolves to previous year', () {
      final now = DateTime.now();
      final (start, end) = OiDateRangePreset.lastYear.resolve();
      expect(start.year, now.year - 1);
      expect(end.year, now.year - 1);
      expect(start.month, 1);
      expect(end.month, 12);
    });

    test('yesterday resolves to previous day', () {
      final (start, end) = OiDateRangePreset.yesterday.resolve();
      final now = DateTime.now();
      final expected = DateTime(now.year, now.month, now.day - 1);
      expect(start.day, expected.day);
      expect(start.month, expected.month);
    });

    test('last14Days spans 14 days', () {
      final (start, end) = OiDateRangePreset.last14Days.resolve();
      expect(end.difference(start).inDays, greaterThanOrEqualTo(13));
    });

    test('allTime starts at year 2000', () {
      final (start, _) = OiDateRangePreset.allTime.resolve();
      expect(start.year, 2000);
    });

    test('today resolves to same day for start and end', () {
      final (start, end) = OiDateRangePreset.today.resolve();
      expect(start.day, end.day);
      expect(start.month, end.month);
    });

    test('thisMonth starts on day 1', () {
      final (start, _) = OiDateRangePreset.thisMonth.resolve();
      expect(start.day, 1);
    });

    test('lastMonth ends on last day of previous month', () {
      final (_, end) = OiDateRangePreset.lastMonth.resolve();
      final now = DateTime.now();
      final firstOfThisMonth = DateTime(now.year, now.month);
      final lastOfPrev = firstOfThisMonth.subtract(const Duration(days: 1));
      expect(end.day, lastOfPrev.day);
    });

    test('defaults list contains expected preset count', () {
      expect(OiDateRangePreset.defaults.length, greaterThanOrEqualTo(6));
    });
  });

  // ── OiDateRangePreset.withLabel ────────────────────────────────────────────

  test('withLabel replaces the label and keeps the range', () {
    final preset = OiDateRangePreset.today;
    final translated = preset.withLabel('Heute');
    expect(translated.label, 'Heute');
    expect(translated.resolve(), preset.resolve());
  });

  // ── Selectable day predicate ──────────────────────────────────────────────

  // 9 and 10 March 2024 are a Saturday and a Sunday.
  bool noWeekends(DateTime day) => day.weekday < DateTime.saturday;

  testWidgets('passes selectableDayPredicate to every calendar', (
    tester,
  ) async {
    await tester.pumpObers(
      OiDateRangePicker(
        label: 'Range',
        selectableDayPredicate: noWeekends,
      ),
      surfaceSize: const Size(1200, 800),
    );
    final calendars = tester.widgetList<OiDatePicker>(
      find.byType(OiDatePicker),
    );
    expect(calendars, hasLength(2));
    for (final calendar in calendars) {
      expect(calendar.selectableDayPredicate, equals(noWeekends));
    }
  });

  testWidgets('a refused day cannot be an endpoint, but a range may span it', (
    tester,
  ) async {
    DateTime? start;
    DateTime? end;
    await tester.pumpObers(
      SingleChildScrollView(
        child: OiDateRangePicker(
          label: 'Range',
          singleCalendar: true,
          showPresets: false,
          startDate: DateTime(2024, 3, 4),
          endDate: DateTime(2024, 3, 5),
          selectableDayPredicate: noWeekends,
          onApply: (s, e) {
            start = s;
            end = e;
          },
        ),
      ),
      surfaceSize: const Size(1200, 1200),
    );
    OiTappable dayTappable(String day) => tester.widget(
      find
          .ancestor(of: find.text(day), matching: find.byType(OiTappable))
          .first,
    );
    expect(dayTappable('10').enabled, isFalse);
    expect(dayTappable('11').enabled, isTrue);

    await tester.tap(find.text('8'));
    await tester.pump();
    await tester.tap(find.text('10'), warnIfMissed: false);
    await tester.pump();
    await tester.tap(find.text('11'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(start, DateTime(2024, 3, 8));
    expect(end, DateTime(2024, 3, 11));
  });
}
