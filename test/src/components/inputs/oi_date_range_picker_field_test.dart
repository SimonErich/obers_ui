// Tests do not require documentation comments.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obers_ui/obers_ui.dart';

import '../../../helpers/pump_app.dart';

void main() {
  // 9 and 10 March 2024 are a Saturday and a Sunday.
  bool noWeekends(DateTime day) => day.weekday < DateTime.saturday;

  OiTappable dayTappable(WidgetTester tester, String day) => tester.widget(
    find.ancestor(of: find.text(day), matching: find.byType(OiTappable)).first,
  );

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(find.text('Mar 4 \u2013 Mar 5, 2024'));
    await tester.pumpAndSettle();
    expect(find.byType(OiDatePicker), findsOneWidget);
  }

  testWidgets('passes disabled days and selectableDayPredicate to the '
      'calendar', (tester) async {
    await tester.pumpObers(
      OiDateRangePickerField(
        startDate: DateTime(2024, 3, 4),
        endDate: DateTime(2024, 3, 5),
        showPresets: false,
        disabledDates: {DateTime(2024, 3, 12)},
        disabledDaysOfWeek: const {DateTime.wednesday},
        selectableDayPredicate: noWeekends,
      ),
      surfaceSize: const Size(1200, 1200),
    );
    await openDialog(tester);
    expect(dayTappable(tester, '10').enabled, isFalse);
    expect(dayTappable(tester, '12').enabled, isFalse);
    expect(dayTappable(tester, '13').enabled, isFalse);
    expect(dayTappable(tester, '11').enabled, isTrue);
  });

  testWidgets('a refused day cannot be an endpoint, but a range may span it', (
    tester,
  ) async {
    final picked = <(DateTime, DateTime)>[];
    await tester.pumpObers(
      OiDateRangePickerField(
        startDate: DateTime(2024, 3, 4),
        endDate: DateTime(2024, 3, 5),
        showPresets: false,
        selectableDayPredicate: noWeekends,
        onChanged: (start, end) => picked.add((start, end)),
      ),
      surfaceSize: const Size(1200, 1200),
    );
    await openDialog(tester);
    await tester.tap(find.text('8'));
    await tester.pump();
    await tester.tap(find.text('10'), warnIfMissed: false);
    await tester.pump();
    await tester.tap(find.text('11'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(picked, [(DateTime(2024, 3, 8), DateTime(2024, 3, 11))]);
  });

  testWidgets('without disabled days every day is selectable', (tester) async {
    await tester.pumpObers(
      OiDateRangePickerField(
        startDate: DateTime(2024, 3, 4),
        endDate: DateTime(2024, 3, 5),
        showPresets: false,
      ),
      surfaceSize: const Size(1200, 1200),
    );
    await openDialog(tester);
    for (var day = 1; day <= 31; day++) {
      expect(
        dayTappable(tester, '$day').enabled,
        isTrue,
        reason: 'day $day',
      );
    }
  });
}
