// WHAT THIS FILE DOES
// Disclaimer page (the '?' button and Settings): not a diagnosis, limits of
// the camera, and the National Mental Health Crisis Hotline numbers.
// On first launch it has no back button and an 18+ checkbox before Continue.

import 'package:flutter/material.dart';
import 'theme/design_system.dart';

class DisclaimerPage extends StatefulWidget {
  final bool firstLaunch;
  const DisclaimerPage({super.key, this.firstLaunch = false});

  @override
  State<DisclaimerPage> createState() => _DisclaimerPageState();
}

class _DisclaimerPageState extends State<DisclaimerPage> {
  bool _adult = false;

  Widget _buildDisclaimerSection(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.titleSmall.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Centered title aligned with the back button
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!widget.firstLaunch)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.primary,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Back',
                        ),
                      ),
                    Center(
                      child: Text(
                        'Disclaimer',
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Please read the following information carefully '
                'before using the screening tools.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 16),

              _buildDisclaimerSection(
                '1. Not a Diagnostic Tool',
                'This application is NOT a diagnostic tool. Its '
                    'detections are not meant to confirm that you are '
                    'diagnosed with an anxiety disorder. It is meant '
                    'to be used as a screening tool and to provide '
                    'assistance and accessibility to mental healthcare.',
              ),

              _buildDisclaimerSection(
                '2. Symptom Scope',
                'Anxiety manifests differently in each person. '
                    'The symptoms that the system can detect have been '
                    'limited to the seven most recurring symptoms identified '
                    'from the participants of the study. Furthermore, please '
                    'note that the muscle tension symptom detected in this '
                    'application is limited to facial tension only, '
                    'as this is the only manifestation of the symptom '
                    'that is visible externally.',
              ),

              _buildDisclaimerSection(
                '3. Condition Overlap & Misclassification',
                'Anxiety disorders share similar symptoms with '
                    'other health conditions. If you have any such '
                    'condition, please note that the system may make '
                    'a mistake and misclassify a symptom of another '
                    'health condition (e.g., an asthma attack '
                    'misclassified as heavy breathing due to anxiety).',
              ),

              _buildDisclaimerSection(
                '4. Accuracy and Reliability',
                'The system may produce inaccurate, incomplete, '
                    'or inconsistent results. It may identify a symptom '
                    'when one is not present or fail to recognize a '
                    'symptom that is present. Results are estimates '
                    'generated by the system and should not be treated '
                    'as definitive conclusions about your mental health.',
              ),

              _buildDisclaimerSection(
                '5. Camera and Environmental Limitations',
                'Detection results may be affected by lighting, '
                    'camera position, video quality, movement, '
                    'obstructions, and other environmental conditions. '
                    'Poor recording conditions may reduce the system’s '
                    'ability to recognize certain movements or visual '
                    'patterns accurately.',
              ),

              _buildDisclaimerSection(
                '6. Individual Differences',
                'People express emotions, physical sensations, and '
                    'behaviors differently. A movement or facial '
                    'expression does not necessarily indicate anxiety. '
                    'How severe your anxiety is can also change how '
                    'strongly, or whether, a symptom shows. '
                    'The absence of a detected symptom also does not '
                    'mean that a person is not experiencing anxiety '
                    'or emotional distress.',
              ),

              _buildDisclaimerSection(
                '7. Professional Guidance',
                'The information and suggestions provided by this '
                    'application are for general informational and '
                    'supportive purposes only. They are not a substitute '
                    'for professional medical advice, psychological '
                    'assessment, diagnosis, or treatment. Consult a '
                    'qualified healthcare professional if you have '
                    'concerns about your mental or physical health.',
              ),

              _buildDisclaimerSection(
                '8. Emergencies and Urgent Symptoms',
                'This application is not designed to detect or '
                    'manage medical or mental health emergencies. '
                    'Do not rely on its results when experiencing '
                    'severe or sudden symptoms. Seek immediate help '
                    'from a qualified healthcare professional or '
                    'local emergency services when needed. You may '
                    'also reach out to a trusted adult for support. '
                    'If help is unavailable and you are in a crisis, '
                    'please contact the National Mental Health '
                    'Crisis Hotline at:\n\n'
                    '• Nationwide Landline Toll-Free: 1553 or 1800-1888-1553\n'
                    '• Smart / TNT: 0919-057-1553, 0908-639-2672, or 1800-1888-1553\n'
                    '• Globe / TM: 0917-899-8727 (USAP) or 0966-351-4518\n',
              ),

              _buildDisclaimerSection(
                '9. Use of Coping Techniques',
                'The coping techniques provided in this application '
                    'are intended for general support and may not be '
                    'suitable for everyone. Individual responses to '
                    'these techniques may vary. Stop a technique if '
                    'it causes discomfort and seek appropriate guidance '
                    'if you are unsure whether it is suitable for you.',
              ),

              _buildDisclaimerSection(
                '10. Responsible Use of Results',
                'Screening results should be interpreted with care '
                    'and in the context of your individual experiences. '
                    'Do not use the results alone to make decisions '
                    'about your health, medication, treatment, or the '
                    'health of another person. Avoid using the system '
                    'to label, judge, or make assumptions about others.',
              ),

              _buildDisclaimerSection(
                '11. Your Profile and Trusted Contact',
                'Your profile and your trusted contact are saved only on '
                    'this phone. There are no accounts. If you turn on '
                    'check-in texts, Calm Kaba sends a text from your phone '
                    'to your trusted contact after a scan that found signs '
                    'of anxiety. The text never names your symptoms, and you '
                    'can stop it each time or turn it off in Settings. '
                    'Normal texting charges may apply.',
              ),

              _buildDisclaimerSection(
                '12. Scan Videos',
                'A scan is recorded only if you turn on "Save a video of '
                    'this scan". The video has no sound, is saved only on '
                    'this phone in Download/Calm Kaba, and is never '
                    'uploaded. You can delete it anytime from your Files '
                    'or Gallery app.',
              ),

              if (widget.firstLaunch)
                CheckboxListTile(
                  value: _adult,
                  onChanged: (v) => setState(() => _adult = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  title: Text(
                    "I confirm I'm 18 or older and I've read this.",
                    style: AppTypography.bodyMedium,
                  ),
                ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: !widget.firstLaunch
                      ? () => Navigator.of(context).pop()
                      : _adult
                      ? () => Navigator.pushReplacementNamed(context, '/setup')
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    // Faded pink until the 18+ box is ticked, so it stays visible on lime.
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    widget.firstLaunch ? 'Continue' : 'I Understand',
                    style: AppTypography.titleMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
