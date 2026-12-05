// WHAT THIS FILE DOES
// The user's profile (who they are, optional name), their optional trusted
// contact, the check-in text setting and light mode. All saved only on this
// phone (SharedPreferences). No accounts and no server.
// The check-in text goes from the user's own phone, over their mobile network.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/design_system.dart';

class Profile {
  static const roles = ['Student', 'Counselor', 'Adult'];
  static const _native = MethodChannel('calm/detection');
  static late SharedPreferences _prefs;

  static Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    AppTheme.themeModeNotifier.value = lightMode
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  /// Null until first-launch setup is done.
  static String? get role => _prefs.getString('role');
  static String get name => _prefs.getString('name') ?? '';
  static String get contactName => _prefs.getString('contact_name') ?? '';
  static String get contactPhone => _prefs.getString('contact_phone') ?? '';
  static bool get textOn => _prefs.getBool('text_on') ?? false;

  /// How many different signs one scan needs before the check-in is sent.
  static int get minSigns => _prefs.getInt('min_signs') ?? 1;
  static bool get lightMode => _prefs.getBool('light_mode') ?? false;

  /// Save a video of each scan to Download/Calm Kaba. Off until turned on.
  static bool get saveVideo => _prefs.getBool('save_video') ?? false;

  static Future<void> save(String key, Object value) => switch (value) {
    String v => _prefs.setString(key, v.trim()),
    bool v => _prefs.setBool(key, v),
    int v => _prefs.setInt(key, v),
    _ => throw ArgumentError(value),
  };

  /// Counselors don't scan themselves, so they get no contact or check-in.
  static bool get usesContact => role != 'Counselor';
  static String get contactLabel =>
      role == 'Student' ? 'guardian' : 'trusted contact';

  static bool shouldCheckIn(int signsThisScan) =>
      textOn &&
      usesContact &&
      contactPhone.isNotEmpty &&
      signsThisScan >= minSigns;

  /// No symptom names, on purpose: it only asks the contact to check in.
  static String checkInText() =>
      'Calm Kaba (automatic message): '
      '${name.isEmpty ? 'Someone who chose you as their $contactLabel' : name} '
      'just finished a scan, and the app noticed some signs of anxiety. '
      'You might want to check in on them. '
      'Calm Kaba is a screening app, not a diagnosis.';

  /// Asks Android once for permission to send texts. False if refused.
  static Future<bool> askSmsPermission() async {
    try {
      return await _native.invokeMethod<bool>('smsPermission') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Sends the check-in and returns what to tell the user, or null when the
  /// texting app was opened with the message ready instead (no permission).
  static Future<String?> sendCheckIn() async {
    try {
      await _native.invokeMethod('sendSms', {
        'phone': contactPhone,
        'text': checkInText(),
      });
      return 'Check-in sent.';
    } on PlatformException catch (e) {
      // The phone tried and the network refused it (no load, no signal).
      if (e.code == 'sms_failed') {
        return "The check-in couldn't be sent. Check your load or signal.";
      }
    } on MissingPluginException {
      // Non-Android builds: same as no permission.
    }
    await launchUrl(
      Uri.parse(
        'sms:${Uri.encodeComponent(contactPhone)}'
        '?body=${Uri.encodeComponent(checkInText())}',
      ),
    );
    return null;
  }
}
