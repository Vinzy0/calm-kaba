import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thesis_anxiety/disclaimer.dart';
import 'package:thesis_anxiety/services/profile.dart';
import 'package:thesis_anxiety/theme/design_system.dart';
import 'package:thesis_anxiety/welcome.dart';

void main() {
  test(
    'check-in needs texting on, a phone, a non-counselor and enough signs',
    () async {
      SharedPreferences.setMockInitialValues({
        'role': 'Student',
        'contact_phone': '0917 000 0000',
        'text_on': true,
      });
      await Profile.load();
      expect(Profile.shouldCheckIn(0), isFalse);
      expect(Profile.shouldCheckIn(1), isTrue);
      await Profile.save('min_signs', 2);
      expect(Profile.shouldCheckIn(1), isFalse);
      expect(Profile.shouldCheckIn(2), isTrue);
      await Profile.save('role', 'Counselor');
      expect(Profile.shouldCheckIn(5), isFalse);
      await Profile.save('role', 'Adult');
      await Profile.save('text_on', false);
      expect(Profile.shouldCheckIn(5), isFalse);
    },
  );

  test(
    'check-in text never names symptoms and falls back without a name',
    () async {
      SharedPreferences.setMockInitialValues({'role': 'Student'});
      await Profile.load();
      expect(
        Profile.checkInText(),
        startsWith(
          'Calm Kaba (automatic message): Someone who chose you as their guardian just',
        ),
      );
      await Profile.save('name', ' Vince ');
      expect(Profile.checkInText(), contains(': Vince just finished a scan'));
      for (final s in [
        'tremor',
        'breathing',
        'gaze',
        'fidget',
        'fear',
        'tension',
      ]) {
        expect(Profile.checkInText().toLowerCase(), isNot(contains(s)));
      }
    },
  );

  testWidgets(
    'first launch: 18+ box, then who are you, then contact for students',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      SharedPreferences.setMockInitialValues({});
      await Profile.load();
      await tester.binding.setSurfaceSize(const Size(430, 2400));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          routes: {
            '/': (_) => Profile.role == null
                ? const DisclaimerPage(firstLaunch: true)
                : const Text('HOME'),
            '/setup': (_) => const ProfileSetupPage(),
          },
        ),
      );
      final cont = find.widgetWithText(ElevatedButton, 'Continue');
      expect(tester.widget<ElevatedButton>(cont).onPressed, isNull);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(cont);
      await tester.pumpAndSettle();

      expect(find.text('Who are you?'), findsOneWidget);
      await tester.tap(find.text('Student'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
      await tester.pumpAndSettle();
      expect(find.text("Add your guardian's contact?"), findsOneWidget);
      await tester.tap(find.text('Add later'));
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsOneWidget);
      expect(Profile.role, 'Student');
      expect(Profile.textOn, isFalse);
      await tester.binding.setSurfaceSize(null);
    },
  );
}
