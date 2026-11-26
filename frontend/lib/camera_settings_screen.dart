
import 'package:flutter/material.dart';
import 'app_theme.dart';

class CameraSettingsScreen extends StatefulWidget {
  const CameraSettingsScreen({super.key});

  @override
  State<CameraSettingsScreen> createState() =>
      _CameraSettingsScreenState();
}

class _CameraSettingsScreenState extends State<CameraSettingsScreen> {
  String _camera = 'Front camera';
  String _quality = 'Medium';

  static const deepPurple = Color(0xFF642D72);
  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Camera Settings'),
        backgroundColor: AppPalette.surface,
        foregroundColor: darkPink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        children: [
          // Gradient header
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [deepPurple, darkPink, rosePink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: darkPink.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.camera_enhance_rounded,
                  color: Colors.white,
                  size: 42,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Camera preferences',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Choose the camera and image quality '
                        'that suit your signing experience.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Camera selection
          const _SettingsSectionHeading(
            title: 'Camera selection',
            subtitle: 'Choose which camera to use.',
          ),
          const SizedBox(height: 14),

          _CameraOption(
            title: 'Front camera',
            subtitle: 'Face the camera while signing',
            icon: Icons.camera_front_rounded,
            selected: _camera == 'Front camera',
            onTap: () {
              if (_camera != 'Front camera') {
                setState(() => _camera = 'Front camera');
              }
            },
          ),
          const SizedBox(height: 12),

          _CameraOption(
            title: 'Back camera',
            subtitle: 'Use the rear-facing camera',
            icon: Icons.camera_rear_rounded,
            selected: _camera == 'Back camera',
            onTap: () {
              if (_camera != 'Back camera') {
                setState(() => _camera = 'Back camera');
              }
            },
          ),

          const SizedBox(height: 28),

          // Quality selection
          const _SettingsSectionHeading(
            title: 'Camera quality',
            subtitle: 'Balance visual detail and performance.',
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppPalette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppPalette.outline),
            ),
            child: Column(
              children: [
                _QualityOption(
                  title: 'Low',
                  subtitle: 'Lower resource usage',
                  icon: Icons.battery_saver_rounded,
                  selected: _quality == 'Low',
                  onTap: () {
                    if (_quality != 'Low') {
                      setState(() => _quality = 'Low');
                    }
                  },
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _QualityOption(
                  title: 'Medium',
                  subtitle: 'Balanced performance',
                  icon: Icons.balance_rounded,
                  selected: _quality == 'Medium',
                  onTap: () {
                    if (_quality != 'Medium') {
                      setState(() => _quality = 'Medium');
                    }
                  },
                ),
                const Divider(height: 1, indent: 12, endIndent: 12),
                _QualityOption(
                  title: 'High',
                  subtitle: 'Higher image detail',
                  icon: Icons.hd_rounded,
                  selected: _quality == 'High',
                  onTap: () {
                    if (_quality != 'High') {
                      setState(() => _quality = 'High');
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Performance note
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: rosePink.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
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
                  size: 22,
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Lower quality may help reduce processing load '
                    'on some devices. These choices are returned '
                    'when you save; the Scanner must apply them '
                    'separately to affect the live camera.',
                    style: TextStyle(
                      color: AppPalette.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Save button
          SizedBox(
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [darkPink, rosePink],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: darkPink.withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context, {
                    'camera': _camera,
                    'quality': _quality,
                  });
                },
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Save preferences'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _SettingsSectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SettingsSectionHeading({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppPalette.muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _CameraOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CameraOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? darkPink : AppPalette.outline,
              width: selected ? 1.6 : 1,
            ),
            color: selected
                ? rosePink.withValues(alpha: 0.055)
                : AppPalette.surface,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected
                      ? rosePink.withValues(alpha: 0.13)
                      : AppPalette.palePink,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: selected ? darkPink : rosePink,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppPalette.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppPalette.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: selected ? darkPink : AppPalette.outline,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QualityOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _QualityOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: selected
              ? rosePink.withValues(alpha: 0.12)
              : AppPalette.palePink,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          color: selected ? darkPink : rosePink,
          size: 23,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppPalette.ink,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppPalette.muted,
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        selected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_unchecked_rounded,
        color: selected ? darkPink : AppPalette.outline,
      ),
    );
  }
}
