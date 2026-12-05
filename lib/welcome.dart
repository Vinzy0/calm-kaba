// WHAT THIS FILE DOES
// First launch, after the disclaimer: "Who are you?" (Student, Counselor,
// Adult or Other) and an optional name. Students and Adults are then asked
// for an optional trusted contact (a guardian, for Students).
// Also has the contact pop-up that Settings reuses.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/design_system.dart';
import 'services/profile.dart';

/// Student / Counselor / Adult chips, or Other with the user's own words.
class RolePicker extends StatefulWidget {
  final String? initial;
  final ValueChanged<String> onChanged;
  const RolePicker({super.key, this.initial, required this.onChanged});

  @override
  State<RolePicker> createState() => _RolePickerState();
}

class _RolePickerState extends State<RolePicker> {
  late String? _chip = widget.initial == null
      ? null
      : Profile.roles.contains(widget.initial)
      ? widget.initial
      : 'Other';
  late final _other = TextEditingController(
    text: _chip == 'Other' ? widget.initial : '',
  );

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  void _emit() => widget.onChanged(_chip == 'Other' ? _other.text.trim() : _chip!);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in [...Profile.roles, 'Other'])
              ChoiceChip(
                label: Text(r),
                selected: _chip == r,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.primary),
                labelStyle: AppTypography.titleSmall.copyWith(
                  color: _chip == r ? Colors.white : AppColors.primary,
                ),
                onSelected: (_) {
                  setState(() => _chip = r);
                  _emit();
                },
              ),
          ],
        ),
        if (_chip == 'Other') ...[
          const SizedBox(height: 12),
          TextField(
            controller: _other,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 30,
            decoration: _field('Type who you are (e.g. Parent)'),
            onChanged: (_) => _emit(),
          ),
        ],
      ],
    );
  }
}

InputDecoration _field(String label) => InputDecoration(
  labelText: label,
  filled: true,
  fillColor: Colors.white,
  counterText: '',
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
);

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  String _role = '';
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    await Profile.save('name', _name.text);
    await Profile.save('role', _role);
    if (!mounted) return;
    if (_role == 'Student' || _role == 'Adult') {
      await showContactDialog(context, firstTime: true);
    }
    if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        // Light defaults so the white fields keep dark text in the lime theme too.
        child: Theme(
          data: AppTheme.lightTheme,
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'Who are you?',
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This stays on this phone. There is no account, and you can '
                'change it anytime in Settings.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 24),
              RolePicker(onChanged: (r) => setState(() => _role = r)),
              const SizedBox(height: 24),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                maxLength: 40,
                decoration: _field('Your name (optional)'),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _role.isEmpty ? null : _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

/// Add or edit the trusted contact. [firstTime] shows "Add later" instead of
/// "Cancel". Texting stays off until the user turns it on here or in Settings.
Future<void> showContactDialog(BuildContext context, {bool firstTime = false}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ContactDialog(firstTime: firstTime),
    );

class _ContactDialog extends StatefulWidget {
  final bool firstTime;
  const _ContactDialog({required this.firstTime});

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _name = TextEditingController(text: Profile.contactName);
  final _phone = TextEditingController(text: Profile.contactPhone);
  var _textOn = Profile.textOn;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final on = _textOn && _phone.text.trim().isNotEmpty;
    if (on && !Profile.textOn) await Profile.askSmsPermission();
    await Profile.save('contact_name', _name.text);
    await Profile.save('contact_phone', _phone.text);
    await Profile.save('text_on', on);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final student = Profile.role == 'Student';
    final hasPhone = _phone.text.trim().isNotEmpty;
    return Theme(
      data: AppTheme.lightTheme,
      child: AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          student ? "Add your guardian's contact?" : 'Add a trusted contact?',
          style: AppTypography.titleLarge.copyWith(color: AppColors.primary),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'If you want, Calm Kaba can text them to check in on you '
                'when a scan finds signs of anxiety. The text never names '
                'your symptoms. This is optional and stays on this phone.',
                style: AppTypography.bodySmall.copyWith(height: 1.5),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                maxLength: 40,
                decoration: _field(student ? "Guardian's name" : 'Their name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                maxLength: 20,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ \-]')),
                ],
                decoration: _field('Phone number'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Text them when a scan finds signs',
                  style: AppTypography.bodyMedium,
                ),
                value: _textOn && hasPhone,
                onChanged: hasPhone ? (v) => setState(() => _textOn = v) : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.firstTime ? 'Add later' : 'Cancel'),
          ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
