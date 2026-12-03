// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/src/components/navigation/oi_date_picker.dart';
import 'package:obers_ui/src/foundation/oi_icons.dart';
import 'package:obers_ui/src/primitives/interaction/oi_tappable.dart';

import '../../../helpers/pump_app.dart';

void main() {
  // ── Rendering ──────────────────────────────────────────────────────────────

  testWidgets('renders month/year header', (tester) async {
    await tester.pumpObers(OiDatePicker(value: DateTime(2024, 3, 15)));
    expect(find.text('March 2024'), findsOneWidget);
  });

  testWidgets('renders weekday headers', (tester) async {
    await tester.pumpObers(const OiDatePicker());
    expect(find.text('Mo'), findsOneWidget);
    expect(find.text('Su'), findsOneWidget);
    expect(find.text('Sa'), findsOneWidget);
  });

  testWidgets('renders day numbers in current month', (tester) async {
    await tester.pumpObers(OiDatePicker(value: DateTime(2024, 1, 15)));
    // January — verify some day numbers appear.
    expect(find.text('15'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
  });

  // ── Navigation ─────────────────────────────────────────────────────────────

  testWidgets('prev arrow navigates to previous month', (tester) async {
    await tester.pumpObers(OiDatePicker(value: DateTime(2024, 3, 15)));
    await tester.tap(find.byIcon(OiIcons.chevronLeft));
    await tester.pump();
    expect(find.text('February 2024'), findsOneWidget);
  });

  testWidgets('next arrow navigates to next month', (tester) async {
    await tester.pumpObers(OiDatePicker(value: DateTime(2024, 3, 15)));
    await tester.tap(find.byIcon(OiIcons.chevronRight));
    await tester.pump();
    expect(find.text('April 2024'), findsOneWidget);
  });

  // ── Selection ──────────────────────────────────────────────────────────────

  testWidgets('tapping a day fires onChanged', (tester) async {
    DateTime? picked;
    await tester.pumpObers(
      OiDatePicker(value: DateTime(2024, 3, 15), onChanged: (d) => picked = d),
    );
    // Tap day 10.
    await tester.tap(find.text('10'));
    await tester.pump();
    expect(picked, isNotNull);
    expect(picked!.day, 10);
    expect(picked!.month, 3);
  });

  // ── Range mode ─────────────────────────────────────────────────────────────

  testWidgets('range mode: tapping two days fires onRangeChanged', (
    tester,
  ) async {
    DateTime? rs;
    DateTime? re;
    await tester.pumpObers(
      OiDatePicker(
        rangeMode: true,
        value: DateTime(2024, 3, 15),
        onRangeChanged: (s, e) {
          rs = s;
          re = e;
        },
      ),
    );
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('10'));
    await tester.pump();
    expect(rs?.day, 5);
    expect(re?.day, 10);
  });

  // ── Selectable day predicate ────────────────────────────────────────────────

  // 9 and 10 March 2024 are a Saturday and a Sunday.
  bool noWeekends(DateTime day) => day.weekday < DateTime.saturday;

  OiTappable dayTappable(WidgetTester tester, String day) => tester.widget(
    find.ancestor(of: find.text(day), matching: find.byType(OiTappable)).first,
  );

  testWidgets('selectableDayPredicate disables the days it refuses', (
    tester,
  ) async {
    final asked = <DateTime>[];
    await tester.pumpObers(
      OiDatePicker(
        value: DateTime(2024, 3, 15),
        selectableDayPredicate: (day) {
          asked.add(day);
          return noWeekends(day);
        },
      ),
    );
    expect(dayTappable(tester, '9').enabled, isFalse);
    expect(dayTappable(tester, '10').enabled, isFalse);
    expect(dayTappable(tester, '11').enabled, isTrue);
    expect(asked, contains(DateTime(2024, 3, 10)));
  });

  testWidgets('selectableDayPredicate: refused days cannot be picked', (
    tester,
  ) async {
    final picked = <DateTime>[];
    await tester.pumpObers(
      OiDatePicker(
        value: DateTime(2024, 3, 15),
        selectableDayPredicate: noWeekends,
        onChanged: picked.add,
      ),
    );
    await tester.tap(find.text('10'), warnIfMissed: false);
    await tester.pump();
    expect(picked, isEmpty);

    await tester.tap(find.text('11'));
    await tester.pump();
    expect(picked, [DateTime(2024, 3, 11)]);
  });

  testWidgets('selectableDayPredicate: refused days look like out-of-range '
      'days', (tester) async {
    await tester.pumpObers(
      OiDatePicker(
        value: DateTime(2024, 3, 15),
        firstDate: DateTime(2024, 3, 2),
        selectableDayPredicate: noWeekends,
      ),
    );
    Color? colorOf(String day) =>
        tester.widget<Text>(find.text(day)).style?.color;
    expect(colorOf('10'), colorOf('1'));
    expect(colorOf('10'), isNot(colorOf('11')));
  });

  testWidgets('without selectableDayPredicate every day is selectable', (
    tester,
  ) async {
    await tester.pumpObers(OiDatePicker(value: DateTime(2024, 3, 15)));
    for (var day = 1; day <= 31; day++) {
      expect(dayTappable(tester, '$day').enabled, isTrue, reason: 'day $day');
    }
  });

  testWidgets('show passes selectableDayPredicate and disabled days on', (
    tester,
  ) async {
    await tester.pumpObers(
      Builder(
        builder: (context) => GestureDetector(
          onTap: () => OiDatePicker.show(
            context,
            initialDate: DateTime(2024, 3, 15),
            selectableDayPredicate: noWeekends,
            disabledDates: {DateTime(2024, 3, 12)},
            disabledDaysOfWeek: {DateTime.wednesday},
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(dayTappable(tester, '10').enabled, isFalse);
    expect(dayTappable(tester, '12').enabled, isFalse);
    expect(dayTappable(tester, '13').enabled, isFalse);
    expect(dayTappable(tester, '11').enabled, isTrue);
  });

  // ── Labels ─────────────────────────────────────────────────────────────────

  const germanLabels = OiDatePickerLabels(
    months: [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ],
    weekdays: ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'],
    previousMonth: 'Vorheriger Monat',
    nextMonth: 'Nächster Monat',
    cancel: 'Abbrechen',
    confirm: 'Übernehmen',
  );

  testWidgets('renders the given month and weekday labels', (tester) async {
    await tester.pumpObers(
      OiDatePicker(value: DateTime(2024, 3, 15), labels: germanLabels),
    );
    expect(find.text('März 2024'), findsOneWidget);
    expect(find.text('Di'), findsOneWidget);
    expect(find.text('So'), findsOneWidget);
  });

  testWidgets('labels the month arrows for screen readers', (tester) async {
    await tester.pumpObers(const OiDatePicker(labels: germanLabels));
    expect(find.bySemanticsLabel('Vorheriger Monat'), findsOneWidget);
    expect(find.bySemanticsLabel('Nächster Monat'), findsOneWidget);
  });

  testWidgets('passes its labels on to the month picker', (tester) async {
    await tester.pumpObers(
      OiDatePicker(value: DateTime(2024, 3, 15), labels: germanLabels),
    );
    await tester.tap(find.text('März 2024'));
    await tester.pumpAndSettle();
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Übernehmen'), findsOneWidget);
    expect(find.text('Februar'), findsWidgets);
  });
}
