// WHAT THIS FILE DOES
// Settings (gear icon on Home): profile, trusted contact and check-in
// texts, light mode, and the disclaimer. Everything saves on this phone.

import 'package:flutter/material.dart';
import 'theme/design_system.dart';
import 'services/profile.dart';
import 'welcome.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Text(
      text,
      style: AppTypography.titleLarge.copyWith(color: AppColors.primary),
    ),
  );

  // Light theme inside the white cards: the "dark" theme's defaults are white text.
  Widget _card(List<Widget> children) => Theme(
    data: AppTheme.lightTheme,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );

  Future<void> _setTexting(bool on) async {
    if (on) await Profile.askSmsPermission();
    await Profile.save('text_on', on);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasPhone = Profile.contactPhone.isNotEmpty;
    final label = Profile.contactLabel;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.primary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Back',
                      ),
                    ),
                    Text(
                      'Settings',
                      style: AppTypography.titleLarge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              _heading('You'),
              _card([
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: Profile.name,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Your name (optional)',
                    counterText: '',
                  ),
                  onChanged: (v) => Profile.save('name', v),
                ),
                const SizedBox(height: 16),
                RolePicker(
                  initial: Profile.role,
                  onChanged: (r) async {
                    if (r.isEmpty) return;
                    await Profile.save('role', r);
                    if (mounted) setState(() {});
                  },
                ),
                const SizedBox(height: 12),
              ]),

              if (Profile.usesContact) ...[
                _heading(
                  Profile.role == 'Student' ? 'Guardian' : 'Trusted contact',
                ),
                _card([
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      hasPhone
                          ? (Profile.contactName.isEmpty
                                ? Profile.contactPhone
                                : Profile.contactName)
                          : 'Not added yet',
                      style: AppTypography.titleSmall,
                    ),
                    subtitle: hasPhone && Profile.contactName.isNotEmpty
                        ? Text(Profile.contactPhone)
                        : null,
                    trailing: TextButton(
                      onPressed: () async {
                        await showContactDialog(context);
                        if (mounted) setState(() {});
                      },
                      child: Text(hasPhone ? 'Edit' : 'Add'),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Text my $label when a scan finds signs',
                      style: AppTypography.bodyMedium,
                    ),
                    subtitle: Text(
                      'Sent after you tap Stop, and you can stop it each '
                      'time. It never names your symptoms.',
                      style: AppTypography.bodySmall,
                    ),
                    value: Profile.textOn && hasPhone,
                    onChanged: hasPhone ? _setTexting : null,
                  ),
                  if (Profile.textOn && hasPhone) ...[
                    Text('Send it when a scan finds:', style: AppTypography.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final n in [1, 2])
                          ChoiceChip(
                            label: Text(n == 1 ? 'Any sign' : '2 or more signs'),
                            selected: Profile.minSigns == n,
                            showCheckmark: false,
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.primary),
                            labelStyle: AppTypography.bodySmall.copyWith(
                              color: Profile.minSigns == n
                                  ? Colors.white
                                  : AppColors.primary,
                            ),
                            onSelected: (_) async {
                              await Profile.save('min_signs', n);
                              if (mounted) setState(() {});
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ]),
              ],

              _heading('Appearance'),
              _card([
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Light mode', style: AppTypography.bodyMedium),
                  value: Profile.lightMode,
                  onChanged: (v) async {
                    AppTheme.themeModeNotifier.value = v
                        ? ThemeMode.light
                        : ThemeMode.dark;
                    await Profile.save('light_mode', v);
                    if (mounted) setState(() {});
                  },
                ),
              ]),

              _heading('About'),
              _card([
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Disclaimer', style: AppTypography.bodyMedium),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.primary,
                  ),
                  onTap: () => Navigator.pushNamed(context, '/disclaimer'),
                ),
              ]),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
