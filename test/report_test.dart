import 'package:flutter_test/flutter_test.dart';
import 'package:thesis_anxiety/coping_techniques/breathing_regulation.dart';
import 'package:thesis_anxiety/services/log_service.dart';

void main() {
  test('report counts symptoms, explains them and groups by day', () {
    final report = buildReport([
      LogEntry(symptom: 'Fear', timestamp: DateTime(2026, 11, 15, 22, 10)),
      LogEntry(symptom: 'Hand Tremor', timestamp: DateTime(2026, 11, 14, 9, 5)),
      LogEntry(symptom: 'Fear', timestamp: DateTime(2026, 11, 15, 22, 11)),
    ], DateTime(2026, 11, 15, 23));

    expect(report, contains('noticed 3 signs'));
    expect(report, contains('- Fear: 2 times'));
    expect(report, contains('- Hand Tremor: 1 time\n'));
    expect(report, contains('Fear: Your face may be showing fear'));
    expect(
      report.indexOf('November 14, 2026\n'),
      lessThan(report.indexOf('November 15, 2026\n')),
    );
    expect(report, contains('10:10 PM  Fear'));
  });

  test('report says who it is from and when signs show up', () {
    final report = buildReport(
      [
        LogEntry(symptom: 'Fear', timestamp: DateTime(2026, 11, 14, 22, 10)),
        LogEntry(symptom: 'Fear', timestamp: DateTime(2026, 11, 15, 23, 30)),
        LogEntry(symptom: 'Fidgeting', timestamp: DateTime(2026, 11, 15, 9)),
      ],
      DateTime(2026, 11, 16),
      role: 'Student',
      name: 'Ana',
    );

    expect(report, contains('Name: Ana\nUser type: Student\n'));
    expect(report, contains('FOR A COUNSELOR READING THIS'));
    expect(report, contains('noticed on 2 different days.'));
    expect(report, contains('most in the night (2 of 3)'));
    expect(buildReport([], DateTime(2026, 11, 16)), isNot(contains('Name:')));
  });

  test('empty report says so', () {
    expect(buildReport([], DateTime(2026, 11, 15)), contains('No detections'));
  });

  test('phaseSecond counts 1-based within each phase', () {
    expect(phaseSecond(0, [4, 7, 8]), 1);
    expect(phaseSecond(3.9, [4, 7, 8]), 4);
    expect(phaseSecond(4.0, [4, 7, 8]), 1);
    expect(phaseSecond(10.5, [4, 7, 8]), 7);
    expect(phaseSecond(18.99, [4, 7, 8]), 8);
    expect(phaseSecond(19, [4, 7, 8]), 8);
  });
}
