
import 'package:flutter/material.dart';
import 'app_theme.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _notificationsEnabled = true;
  bool _visualAlerts = true;
  bool _vibrationAlerts = true;
  bool _learningReminders = false;

  static const deepPurple = Color(0xFF642D72);
  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  void _updateSetting(VoidCallback update) {
    setState(update);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text(
          'Notification Settings',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppPalette.background,
        foregroundColor: darkPink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        children: [
          // Modern gradient header
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [deepPurple, darkPink, rosePink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: darkPink.withValues(alpha: 0.17),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.17),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stay in the loop',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Make DeafConnect yours',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 19),
                Text(
                  'Choose how you receive alerts, accessibility '
                  'updates and sign-language practice reminders.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _notificationsEnabled
                            ? Icons.check_circle_rounded
                            : Icons.notifications_off_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _notificationsEnabled
                            ? 'Preferences enabled'
                            : 'Notifications switched off',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const _SectionHeading(
            title: 'General',
            subtitle: 'Manage your notification preferences',
            icon: Icons.tune_rounded,
          ),
          const SizedBox(height: 13),

          _SettingCard(
            icon: Icons.notifications_active_outlined,
            title: 'Enable notifications',
            subtitle: 'Turn your notification preferences on or off',
            value: _notificationsEnabled,
            onChanged: (value) {
              _updateSetting(() {
                _notificationsEnabled = value;
              });
            },
          ),

          const SizedBox(height: 25),

          const _SectionHeading(
            title: 'Accessibility',
            subtitle: 'Choose the alerts that work for you',
            icon: Icons.accessibility_new_rounded,
          ),
          const SizedBox(height: 13),

          _SettingCard(
            icon: Icons.visibility_rounded,
            title: 'Visual alerts',
            subtitle: 'Use on-screen indicators for important alerts',
            value: _visualAlerts,
            enabled: _notificationsEnabled,
            onChanged: (value) {
              _updateSetting(() {
                _visualAlerts = value;
              });
            },
          ),

          const SizedBox(height: 11),

          _SettingCard(
            icon: Icons.vibration_rounded,
            title: 'Vibration alerts',
            subtitle: 'Use device vibration where supported',
            value: _vibrationAlerts,
            enabled: _notificationsEnabled,
            onChanged: (value) {
              _updateSetting(() {
                _vibrationAlerts = value;
              });
            },
          ),

          const SizedBox(height: 25),

          const _SectionHeading(
            title: 'Learning',
            subtitle: 'Keep your sign-language practice consistent',
            icon: Icons.school_rounded,
          ),
          const SizedBox(height: 13),

          _SettingCard(
            icon: Icons.auto_stories_rounded,
            title: 'Learning reminders',
            subtitle: 'Remind me to practise sign language',
            value: _learningReminders,
            enabled: _notificationsEnabled,
            onChanged: (value) {
              _updateSetting(() {
                _learningReminders = value;
              });
            },
          ),

          const SizedBox(height: 23),

          // Informational card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: rosePink.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: rosePink.withValues(alpha: 0.18),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: darkPink,
                  size: 23,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'A quick note',
                        style: TextStyle(
                          color: darkPink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'These settings currently update preferences '
                        'on this screen only. System notifications, '
                        'actual vibration and scheduled reminders '
                        'need additional implementation.',
                        style: TextStyle(
                          color: AppPalette.muted,
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  static const darkPink = Color(0xFF982E72);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: darkPink.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: darkPink,
            size: 21,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppPalette.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppPalette.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _SettingCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  @override
  Widget build(BuildContext context) {
    final active = value && enabled;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 140),
      opacity: enabled ? 1 : 0.52,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppPalette.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: active
                ? rosePink.withValues(alpha: 0.45)
                : AppPalette.outline,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: active
                    ? rosePink.withValues(alpha: 0.14)
                    : darkPink.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: darkPink,
                size: 23,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppPalette.ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppPalette.muted,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Switch.adaptive(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeTrackColor: darkPink,
              activeThumbColor: Colors.white,
              inactiveTrackColor: AppPalette.outline,
              inactiveThumbColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
