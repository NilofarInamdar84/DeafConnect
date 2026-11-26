import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'find_hospitals_screen.dart';
import 'find_doctors_screen.dart';
import 'deaf_friendly_care_screen.dart';
import 'medical_emergency_screen.dart';
import 'notification_settings_screen.dart';
import 'camera_settings_screen.dart';
import 'screens/scanner_screen.dart';
import 'splash_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'edit_profile_screen.dart';

void main() {
  runApp(const DeafConnectApp());
}

class DeafConnectApp extends StatelessWidget {
  const DeafConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DeafConnect',
      theme: AppTheme.light,
      home: const SplashScreen(
        // destination: LoginScreen(
        destination: HomeScreen(),
        // ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      HomeContent(
        onScannerTap: () => _selectTab(1),
        onLearnTap: () => _selectTab(2),
        onEmergencyTap: () => _selectTab(3),
        onHealthcareTap: () => _selectTab(4),
      ),
      const SizedBox.shrink(),
      const LearnPage(),
      const EmergencyPage(),
      const ProfilePage(),
    ];
  }

  void _selectTab(int index) {
    if (index < 0 || index >= pages.length) return;
    setState(() {
      selectedIndex = index;
      if (index == 1) {
        if (pages[1] is! ScannerScreen) pages[1] = const ScannerScreen();
      } else if (pages[1] is ScannerScreen) {
        pages[1] = const SizedBox.shrink();
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: selectedIndex == 0
        ? AppBar(
            toolbarHeight: 82,
            automaticallyImplyLeading: false,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            titleSpacing: 0,
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.035),
                    border: Border(
                      bottom: BorderSide(
                        color: const Color(0xFFC64D79).withValues(alpha: 0.22),
                        width: 0.7,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            title: Row(
              children: [
                // Glass-style logo container
                Container(
                  width: 49,
                  height: 49,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF642D72).withValues(alpha: 0.13),
                        const Color(0xFF982E72).withValues(alpha: 0.09),
                        const Color(0xFFC64D79).withValues(alpha: 0.05),
                      ],
                    ),
                    border: Border.all(
                      color: const Color(0xFFC64D79).withValues(alpha: 0.30),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF982E72).withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFF642D72),
                          Color(0xFF982E72),
                          Color(0xFFC64D79),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Icon(
                        Icons.sign_language_rounded,
                        size: 29,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Brand title and subtitle
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Color(0xFF642D72),
                            Color(0xFF982E72),
                            Color(0xFFC64D79),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ).createShader(bounds),
                        child: const Text(
                          'DeafConnect',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.65,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF982E72), Color(0xFFC64D79)],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'COMMUNICATION WITHOUT BARRIERS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: const Color(
                                  0xFF982E72,
                                ).withValues(alpha: 0.95),
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.05,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 15),
                child: Tooltip(
                  message: 'Profile and settings',
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => _selectTab(4),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.035),
                          border: Border.all(
                            color: const Color(
                              0xFF982E72,
                            ).withValues(alpha: 0.28),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF642D72), Color(0xFFC64D79)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 23,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        : null,
    body: IndexedStack(index: selectedIndex, children: pages),
    bottomNavigationBar: _FloatingGlassNavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: _selectTab,
    ),
  );
}

class _FloatingGlassNavigationBar extends StatelessWidget {
  const _FloatingGlassNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const Color _deepPurple = Color(0xFF642D72);
  static const Color _darkPink = Color(0xFF982E72);
  static const Color _rosePink = Color(0xFFC64D79);

  static const List<({String label, IconData icon, IconData active})>
  _destinations = [
    (label: 'Home', icon: Icons.home_outlined, active: Icons.home_rounded),
    (
      label: 'Scanner',
      icon: Icons.camera_alt_outlined,
      active: Icons.camera_alt_rounded,
    ),
    (
      label: 'Learn',
      icon: Icons.menu_book_outlined,
      active: Icons.menu_book_rounded,
    ),
    (
      label: 'Emergency',
      icon: Icons.warning_amber_outlined,
      active: Icons.warning_rounded,
    ),
    (
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      active: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 92,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: RepaintBoundary(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: Container(
                      height: 72,
                      decoration: BoxDecoration(
                        // Transparent: the blur creates the glass effect.
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.42),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _deepPurple.withValues(alpha: 0.12),
                            blurRadius: 28,
                            spreadRadius: 0,
                            offset: const Offset(0, 8),
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.12),
                            blurRadius: 8,
                            spreadRadius: 0,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: List.generate(
                          _destinations.length,
                          (index) => Expanded(child: _buildDestination(index)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestination(int index) {
    final destination = _destinations[index];
    final isSelected = selectedIndex == index;

    return Semantics(
      button: true,
      selected: isSelected,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onDestinationSelected(index),
            borderRadius: BorderRadius.circular(22),
            splashColor: _rosePink.withValues(alpha: 0.12),
            highlightColor: _darkPink.withValues(alpha: 0.06),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_deepPurple, _darkPink, _rosePink],
                      )
                    : null,
                border: isSelected
                    ? Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                        width: 0.8,
                      )
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: _darkPink.withValues(alpha: 0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    );
                  },
                  child: Column(
                    key: ValueKey('${destination.label}-$isSelected'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? destination.active : destination.icon,
                        size: isSelected ? 23 : 21,
                        color: isSelected
                            ? Colors.white
                            : _deepPurple.withValues(alpha: 0.76),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        destination.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : _deepPurple.withValues(alpha: 0.76),
                          fontSize: 9.5,
                          height: 1.1,
                          letterSpacing: 0.1,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/*
        top: false,
        child: SizedBox(
          height: 86,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: RepaintBoundary(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        height: 68,
                        decoration: BoxDecoration(
                          color: const Color(0xCCFFFFFF),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xCCFFFFFF)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x160E3927),
                              blurRadius: 20,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            for (var index = 0;
                                index < _destinations.length;
                                index++)
                              Expanded(child: _buildDestination(index)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
        // Dispose of the scanner page when switching to another tab.
        if (pages[1] is ScannerScreen) {
          pages[1] = const SizedBox.shrink();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: _FloatingGlassNavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _selectTab,
      ),
    );
  }
}

// ---------------- HOME ----------------
class _FloatingGlassNavigationBar extends StatelessWidget {
  const _FloatingGlassNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    (label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    (
      label: 'Scanner',
      icon: Icons.camera_alt_outlined,
      activeIcon: Icons.camera_alt_rounded,
    ),
    (
      label: 'Learn',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    (
      label: 'Emergency',
      icon: Icons.warning_amber_outlined,
      activeIcon: Icons.warning_rounded,
    ),
    (
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 86,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: RepaintBoundary(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xCCFFFFFF),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xCCFFFFFF)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x160E3927),
                            blurRadius: 20,
                            offset: Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          for (
                            var index = 0;
                            index < _destinations.length;
                            index++
                          )
                            Expanded(child: _buildDestination(index)),
                        ],
                      ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestination(int index) {
    final destination = _destinations[index];
    final selected = index == selectedIndex;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onDestinationSelected(index),
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppPalette.paleSky : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                ),
              );
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? destination.activeIcon : destination.icon,
                    size: 21,
                    color: selected ? AppPalette.raspberry : AppPalette.muted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? AppPalette.raspberry : AppPalette.muted,
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

*/
class HomeContent extends StatelessWidget {
  final VoidCallback onScannerTap;
  final VoidCallback onLearnTap;
  final VoidCallback onEmergencyTap;
  final VoidCallback onHealthcareTap;

  const HomeContent({
    super.key,
    required this.onScannerTap,
    required this.onLearnTap,
    required this.onEmergencyTap,
    required this.onHealthcareTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome header
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome label
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 22,
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF642D72), Color(0xFFC64D79)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'WELCOME TO DEAFCONNECT',
                            style: TextStyle(
                              color: Color(0xFF982E72),
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 13),

                      // Main heading
                      const Text(
                        'Communication\nwithout limits.',
                        style: TextStyle(
                          color: AppPalette.ink,
                          fontSize: 30,
                          height: 1.13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.1,
                        ),
                      ),

                      const SizedBox(height: 11),

                      // Supporting text
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFF642D72), Color(0xFFC64D79)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Every gesture tells a story.\n'
                              'Let every voice be understood.',
                              style: TextStyle(
                                color: AppPalette.muted,
                                fontSize: 12,
                                height: 1.55,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Premium glass-inspired sign language badge
                Container(
                  width: 76,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF642D72).withValues(alpha: 0.12),
                        const Color(0xFF982E72).withValues(alpha: 0.08),
                        const Color(0xFFC64D79).withValues(alpha: 0.14),
                      ],
                    ),
                    border: Border.all(
                      color: const Color(0xFFC64D79).withValues(alpha: 0.25),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF982E72).withValues(alpha: 0.09),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 10,
                        right: 11,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFC64D79),
                          ),
                        ),
                      ),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF642D72),
                            Color(0xFF982E72),
                            Color(0xFFC64D79),
                          ],
                        ).createShader(bounds),
                        child: const Icon(
                          Icons.waving_hand_rounded,
                          size: 39,
                          color: Colors.white,
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        child: Container(
                          width: 25,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF642D72), Color(0xFFC64D79)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Main scanner hero card
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF642D72),
                    Color(0xFF982E72),
                    Color(0xFFC64D79),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: AppPalette.raspberry.withValues(alpha: 0.17),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -32,
                    top: -35,
                    child: Container(
                      width: 155,
                      height: 155,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 28,
                    bottom: -55,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                          width: 22,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 7),
                              Text(
                                'AI-POWERED SIGN RECOGNITION',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Let your hands\nspeak for you.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Recognise trained signs and turn gestures '
                          'into meaningful communication.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 13,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 22),
                        FilledButton(
                          onPressed: onScannerTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF812E72),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.center_focus_strong_rounded, size: 19),
                              SizedBox(width: 9),
                              Text(
                                'Start sign scanner',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded, size: 17),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Section heading
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explore DeafConnect',
                        style: TextStyle(
                          color: AppPalette.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Everything you need, in one place.',
                        style: TextStyle(color: AppPalette.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.grid_view_rounded,
                  color: AppPalette.raspberry,
                  size: 22,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Learning and emergency cards
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildHomeFeature(
                    icon: Icons.menu_book_rounded,
                    title: 'Learn ISL',
                    subtitle: 'Signs & lessons',
                    color: const Color(0xFF7C4DAB),
                    background: const Color(0xFFF3EAFB),
                    onTap: onLearnTap,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildHomeFeature(
                    icon: Icons.health_and_safety_rounded,
                    title: 'Emergency',
                    subtitle: 'Quick assistance',
                    color: const Color(0xFFD9534F),
                    background: const Color(0xFFFFEEEC),
                    onTap: onEmergencyTap,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Healthcare feature
            Material(
              color: AppPalette.surface,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: onHealthcareTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppPalette.outline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F6F1),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: Color(0xFF27866A),
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Healthcare support',
                              style: TextStyle(
                                color: AppPalette.ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Find doctors, hospitals & assistance',
                              style: TextStyle(
                                color: AppPalette.muted,
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppPalette.muted,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Quick Phrases Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 4,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF642D72), Color(0xFFC64D79)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Phrases',
                        style: TextStyle(
                          color: AppPalette.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Everyday communication made easier',
                        style: TextStyle(color: AppPalette.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EAF3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        color: Color(0xFF982E72),
                        size: 15,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'QUICK',
                        style: TextStyle(
                          color: Color(0xFF982E72),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFEBDCE8), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF642D72).withValues(alpha: 0.045),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.waving_hand_rounded,
                        color: Color(0xFF982E72),
                        size: 20,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Start a conversation',
                        style: TextStyle(
                          color: AppPalette.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Explore useful words for everyday situations.',
                    style: TextStyle(
                      color: AppPalette.muted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 17),

                  Wrap(
                    spacing: 9,
                    runSpacing: 10,
                    children: const [
                      PhraseChip(text: 'Hello'),
                      PhraseChip(text: 'Thank You'),
                      PhraseChip(text: 'Help'),
                      PhraseChip(text: 'Sorry'),
                      PhraseChip(text: 'Please'),
                      PhraseChip(text: 'Doctor'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Learning Journey Heading
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 4,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF642D72), Color(0xFFC64D79)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Learning Journey',
                        style: TextStyle(
                          color: AppPalette.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Every step brings you closer to fluency',
                        style: TextStyle(color: AppPalette.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EAF3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.trending_up_rounded,
                    color: Color(0xFF982E72),
                    size: 23,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Learning Progress Card
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFEBDCE8)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF642D72).withValues(alpha: 0.06),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Gradient top banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF642D72),
                          Color(0xFF982E72),
                          Color(0xFFC64D79),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'YOUR PROGRESS',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              SizedBox(height: 7),
                              Text(
                                'Keep up the great work!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Consistency is the key to learning ISL.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12),
                        Icon(
                          Icons.emoji_events_rounded,
                          color: Color(0xFFFFD88A),
                          size: 42,
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // Circular progress indicator
                            SizedBox(
                              width: 82,
                              height: 82,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox.expand(
                                    child: CircularProgressIndicator(
                                      value: 0.35,
                                      strokeWidth: 7,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor: const Color(0xFFF0E4EF),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Color(0xFF982E72),
                                          ),
                                    ),
                                  ),
                                  const Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '35%',
                                        style: TextStyle(
                                          color: Color(0xFF642D72),
                                          fontSize: 21,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        'COMPLETE',
                                        style: TextStyle(
                                          color: AppPalette.muted,
                                          fontSize: 7,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 18),

                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your learning path',
                                    style: TextStyle(
                                      color: AppPalette.ink,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 7),
                                  Text(
                                    'You are building your sign language '
                                    'skills one lesson at a time.',
                                    style: TextStyle(
                                      color: AppPalette.muted,
                                      fontSize: 11,
                                      height: 1.55,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 23),

                        // Progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: const LinearProgressIndicator(
                            value: 0.35,
                            minHeight: 8,
                            backgroundColor: Color(0xFFF0E4EF),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF982E72),
                            ),
                          ),
                        ),

                        const SizedBox(height: 13),

                        const Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              size: 15,
                              color: Color(0xFF982E72),
                            ),
                            SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                'Learning progress',
                                style: TextStyle(
                                  color: AppPalette.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '35 / 100%',
                              style: TextStyle(
                                color: Color(0xFF982E72),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF4F8),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: const Color(0xFFF0E1EC)),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                color: Color(0xFF982E72),
                                size: 21,
                              ),
                              SizedBox(width: 11),
                              Expanded(
                                child: Text(
                                  'Practise a little every day to strengthen '
                                  'your communication skills.',
                                  style: TextStyle(
                                    color: Color(0xFF642D72),
                                    fontSize: 11,
                                    height: 1.5,
                                    fontWeight: FontWeight.w600,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }

  // Add this helper method inside the same State class.
  Widget _buildHomeFeature({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppPalette.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppPalette.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(height: 17),
              Text(
                title,
                style: const TextStyle(
                  color: AppPalette.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppPalette.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Icon(Icons.arrow_forward_rounded, color: color, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- REUSABLE WIDGETS ----------------

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppPalette.outline),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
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
            ],
          ),
        ),
      ),
    );
  }
}

class PhraseChip extends StatelessWidget {
  final String text;

  const PhraseChip({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.sign_language, size: 18),
      label: Text(text),
    );
  }
}

// ---------------- PLACEHOLDER PAGES ----------------
/*

class DeafConnectApp extends StatelessWidget {
  const DeafConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DeafConnect',
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      HomeContent(
        onScannerTap: () => _selectTab(1),
        onLearnTap: () => _selectTab(2),
        onEmergencyTap: () => _selectTab(3),
        onHealthcareTap: () => _selectTab(4),
      ),
      const SizedBox.shrink(),
      const LearnPage(),
      const EmergencyPage(),
      const ProfilePage(),
    ];
  }

  void _selectTab(int index) {
    if (index < 0 || index >= pages.length) return;

    setState(() {
      selectedIndex = index;
      if (index == 1) {
        if (pages[1] is! ScannerScreen) {
          pages[1] = const ScannerScreen();
        }
      } else if (pages[1] is ScannerScreen) {
        pages[1] = const SizedBox.shrink();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: _FloatingGlassNavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _selectTab,
      ),
    );
  }
}
            ),

            const SizedBox(height: 6),

            const Text(
              'Communicate using Indian Sign Language',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),

            const SizedBox(height: 24),

            // Camera Preview
            Container(
              width: double.infinity,
              height: 330,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(24),
              ),
              clipBehavior: Clip.antiAlias,
              child:
                  _isCameraReady &&
                      _controller != null &&
                      _controller!.value.isInitialized
                  ? Stack(
                      children: [
                        SizedBox.expand(child: CameraPreview(_controller!)),
                        if (_isScanning)
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    size: 10,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    'SCANNING',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Text(
                            _cameraMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_outlined,
                            size: 70,
                            color: Colors.white70,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Camera Preview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Camera will appear here',
                            style: TextStyle(color: Colors.white60),
                          ),
                        ],
                      ),
                    ),
            ),

            const SizedBox(height: 20),

            // Start / Stop
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _isScanning ? _stopCamera : _startCamera,
                icon: Icon(_isScanning ? Icons.stop : Icons.camera_alt),
                label: Text(_isScanning ? 'Stop Scanner' : 'Start Scanner'),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Detected Sign',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E7FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.sign_language,
                        color: Color(0xFF4F46E5),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No sign detected',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'AI detection will appear here.',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'English Translation',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Translation will appear here...',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.volume_up,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

*/
class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final _LearnProgress _progress = _LearnProgress();

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _openCategory(_LearnCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            _LearnCategoryScreen(category: category, progress: _progress),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const deepPurple = Color(0xFF642D72);
    const darkPink = Color(0xFF982E72);
    const rosePink = Color(0xFFC64D79);

    return AnimatedBuilder(
      animation: _progress,
      builder: (context, child) {
        return _AppPage(
          title: 'Learn ISL',
          subtitle: 'Build confidence one phrase at a time.',
          icon: Icons.menu_book_rounded,
          accent: rosePink,
          children: [
            // Learning progress
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [deepPurple, darkPink, rosePink],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: darkPink.withValues(alpha: 0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.auto_stories_rounded,
                                color: Colors.white,
                                size: 25,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'YOUR LEARNING JOURNEY',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Keep making progress',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.trending_up_rounded,
                              color: Colors.white,
                              size: 25,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _ProgressPanel(progress: _progress),
                        const SizedBox(height: 12),
                        const Text(
                          'Every phrase you practise brings you closer '
                          'to confident communication.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 26),

            // Section heading
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 4,
                  height: 27,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [deepPurple, rosePink],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Continue learning',
                        style: TextStyle(
                          color: deepPurple,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Choose a lesson and practise at your pace.',
                        style: TextStyle(
                          color: Color(0xFF817582),
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: rosePink.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: darkPink,
                    size: 19,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Lesson one
            _LessonTile(
              title: _learnCategories[0].title,
              subtitle:
                  '${_learnCategories[0].phrases.length} phrases • 12 min',
              icon: Icons.waving_hand_rounded,
              color: const Color(0xFFF8EAF3),
              onTap: () => _openCategory(_learnCategories[0]),
            ),

            const SizedBox(height: 12),

            // Lesson two
            _LessonTile(
              title: _learnCategories[1].title,
              subtitle: '${_learnCategories[1].phrases.length} phrases • 9 min',
              icon: Icons.forum_rounded,
              color: const Color(0xFFF3EAF8),
              onTap: () => _openCategory(_learnCategories[1]),
            ),

            const SizedBox(height: 22),

            // Practice reminder
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8FB),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: rosePink.withValues(alpha: 0.16)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [deepPurple, darkPink],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.tips_and_updates_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'A little practice goes a long way',
                          style: TextStyle(
                            color: deepPurple,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Practise each sign slowly, pay attention to '
                          'hand shape and movement, and repeat it regularly.',
                          style: TextStyle(
                            color: Color(0xFF756B78),
                            fontSize: 11,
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
        );
      },
    );
  }
}

class _LearnCategoryScreen extends StatelessWidget {
  final _LearnCategory category;
  final _LearnProgress progress;

  const _LearnCategoryScreen({required this.category, required this.progress});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        return _AppPage(
          title: category.title,
          subtitle: category.subtitle,
          icon: category.icon,
          accent: category.accent,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back to Learn ISL'),
              ),
            ),
            _PageSectionTitle(title: 'Phrases'),
            const SizedBox(height: 10),
            ...category.phrases.map((phrase) {
              final completed = progress.isCompleted(phrase.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _LessonTile(
                  title: phrase.text,
                  subtitle: completed
                      ? 'Completed • Tap to review'
                      : 'Open lesson',
                  icon: Icons.sign_language_rounded,
                  color: category.tileColor,
                  completed: completed,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => _LearnLessonScreen(
                          phrase: phrase,
                          progress: progress,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _LearnLessonScreen extends StatelessWidget {
  final _LearnPhrase phrase;
  final _LearnProgress progress;

  const _LearnLessonScreen({required this.phrase, required this.progress});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final completed = progress.isCompleted(phrase.id);
        final imagePath = switch (phrase.text.toLowerCase().trim()) {
          'hello' => 'assets/isl/hello.png.jpeg',
          'help' => 'assets/isl/help.png.jpeg',
          'thank you' => 'assets/isl/thank_you.png.jpeg',
          'yes' => 'assets/isl/yes.png.jpeg',
          'no' => 'assets/isl/no.png.jpeg',
          'good morning' => 'assets/isl/good_morning.png.jpeg',
          'good afternoon' => 'assets/isl/good_afternoon.png.jpeg',
          'good evening' => 'assets/isl/good_evening.png.jpeg',
          _ => null,
        };
        return Scaffold(
          backgroundColor: AppPalette.background,
          appBar: AppBar(
            title: const Text('Lesson'),
            backgroundColor: AppPalette.background,
            foregroundColor: AppPalette.ink,
          ),
          body: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            children: [
              Text(
                phrase.text,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppPalette.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Phrase to practice',
                style: TextStyle(fontSize: 15, color: AppPalette.muted),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppPalette.outline),
                ),
                child: imagePath != null
                    ? Image.asset(
                        imagePath,
                        height: 280,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Text(
                            'Unable to load ISL image.',
                            style: TextStyle(color: AppPalette.muted),
                          );
                        },
                      )
                    : const Column(
                        children: [
                          Icon(
                            Icons.image_not_supported_outlined,
                            size: 52,
                            color: AppPalette.muted,
                          ),
                          SizedBox(height: 14),
                          Text(
                            'ISL image is not available yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppPalette.ink,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: completed
                    ? null
                    : () => progress.markCompleted(phrase.id),
                icon: Icon(
                  completed ? Icons.check_circle_outline : Icons.check,
                ),
                label: Text(completed ? 'Completed' : 'Mark as Completed'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppPalette.raspberry,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LearnProgress extends ChangeNotifier {
  final Set<String> _completedPhraseIds = {};

  int _totalCount = _learnCategories.fold(
    0,
    (total, category) => total + category.phrases.length,
  );

  int get completedCount => _completedPhraseIds.length;
  int get totalCount => _totalCount;

  int get percentage =>
      _totalCount == 0 ? 0 : (completedCount / _totalCount * 100).round();

  bool isCompleted(String phraseId) => _completedPhraseIds.contains(phraseId);

  void updateTotalCount(int count) {
    if (_totalCount != count) {
      _totalCount = count;
      notifyListeners();
    }
  }

  void markCompleted(String phraseId) {
    if (_completedPhraseIds.add(phraseId)) {
      notifyListeners();
    }
  }
}

class _LearnCategory {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color tileColor;
  final List<_LearnPhrase> phrases;

  const _LearnCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.tileColor,
    required this.phrases,
  });
}

class _LearnPhrase {
  final String id;
  final String text;

  const _LearnPhrase(this.id, this.text);
}

const List<_LearnCategory> _learnCategories = [
  _LearnCategory(
    title: 'Everyday Greetings',
    subtitle: 'Learn greetings and polite everyday phrases.',
    icon: Icons.waving_hand_rounded,
    accent: Color(0xFF982E72),
    tileColor: Color(0xFFFCEBF2),
    phrases: [
      _LearnPhrase('hello', 'Hello'),
      _LearnPhrase('good-morning', 'Good morning'),
      _LearnPhrase('good-afternoon', 'Good afternoon'),
      _LearnPhrase('good-evening', 'Good evening'),
      _LearnPhrase('goodbye', 'Goodbye'),
      _LearnPhrase('how-are-you', 'How are you?'),
      _LearnPhrase('i-am-fine', 'I am fine'),
      _LearnPhrase('thank-you', 'Thank you'),
    ],
  ),

  _LearnCategory(
    title: 'Essential Questions',
    subtitle: 'Build confidence in everyday conversations.',
    icon: Icons.forum_rounded,
    accent: Color(0xFFC64D79),
    tileColor: Color(0xFFFFF0F4),
    phrases: [
      _LearnPhrase('what-is-your-name', 'What is your name?'),
      _LearnPhrase('where-are-you-from', 'Where are you from?'),
      _LearnPhrase('how-can-i-help', 'How can I help?'),
      _LearnPhrase('do-you-understand', 'Do you understand?'),
      _LearnPhrase('can-you-repeat-that', 'Can you repeat that?'),
      _LearnPhrase('where-is-restroom', 'Where is the restroom?'),
    ],
  ),

  _LearnCategory(
    title: 'DeafConnect Learning',
    subtitle: 'Practise regularly and grow your signing skills.',
    icon: Icons.sign_language_rounded,
    accent: Color(0xFF642D72),
    tileColor: Color(0xFFF3EAF5),
    phrases: [
      _LearnPhrase('hello', 'Practise saying hello'),
      _LearnPhrase('thank-you', 'Practise saying thank you'),
      _LearnPhrase('how-are-you', 'Practise asking how are you'),
    ],
  ),
];

class EmergencyPage extends StatefulWidget {
  const EmergencyPage({super.key});

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  static const purple = Color(0xFF642D72);
  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);
  static const pageBackground = Color(0xFFFFF8FB);

  String trustedName = '';
  String trustedPhone = '';

  Future<void> _callEmergencyServices() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency services'),
        content: const Text(
          'Open your phone dialer to call 112? '
          'Use this number for emergency assistance in India.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final uri = Uri(scheme: 'tel', path: '112');
    try {
      final opened = await launchUrl(uri);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the phone dialer.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the phone dialer.')),
        );
      }
    }
  }

  Future<void> _shareCurrentLocation() async {
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable location services first.'),
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission was not granted.')),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final message =
          'My current location: '
          'https://www.google.com/maps/search/?api=1'
          '&query=${position.latitude},${position.longitude}';

      await SharePlus.instance.share(
        ShareParams(text: message, title: 'Share my emergency location'),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get or share your location.')),
      );
    }
  }

  Future<void> _showCommunicationGuide() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Communicate your needs'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Use ISL signs or gestures to explain your needs.'),
            SizedBox(height: 12),
            Text('• Type a short message on your phone.'),
            SizedBox(height: 12),
            Text('• Show your message to a trusted person or responder.'),
            SizedBox(height: 12),
            Text('• In India, call 112 for emergency assistance.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportantInformation() async {
    final medicalController = TextEditingController();
    final contactController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Important information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: medicalController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Medical notes',
                  hintText: 'Allergies or important medical details',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Emergency contact number',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Details entered, but not saved permanently.'),
                ),
              );
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );

    medicalController.dispose();
    contactController.dispose();
  }

  Future<void> _editTrustedContact() async {
    final nameController = TextEditingController(text: trustedName);
    final phoneController = TextEditingController(text: trustedPhone);

    final result = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Trusted contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Contact name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: 'Enter phone number',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              final digits = phone.replaceAll(RegExp(r'\D'), '');

              if (name.isEmpty || digits.length < 10) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter a name and a valid phone number.'),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext, [name, phone]);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    nameController.dispose();
    phoneController.dispose();

    if (result != null && mounted) {
      setState(() {
        trustedName = result[0];
        trustedPhone = result[1];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact saved for this session only.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pageBackground,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          // Safety banner
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [purple, darkPink, rosePink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: purple.withValues(alpha: 0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _iconBox(
                      Icons.health_and_safety_rounded,
                      Colors.white,
                      background: Colors.white.withValues(alpha: 0.17),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Your safety matters',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Quickly find emergency support or prepare a '
                  'trusted contact for situations when you need assistance.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Keep emergency details accessible',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _sectionTitle('Emergency contacts'),
          const SizedBox(height: 6),
          const Text(
            'Reach the right support when it matters.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),

          _contactCard(
            icon: Icons.phone_in_talk_rounded,
            title: 'Emergency services',
            description: 'Call 112 for emergency assistance in India',
            iconBackground: const Color(0xFFFFE7E9),
            iconColor: darkPink,
            onTap: _callEmergencyServices,
          ),
          const SizedBox(height: 12),

          _contactCard(
            icon: Icons.person_add_alt_1_rounded,
            title: trustedName.isEmpty ? 'Trusted contact' : trustedName,
            description: trustedName.isEmpty
                ? 'Add someone you trust for urgent situations'
                : trustedPhone,
            iconBackground: const Color(0xFFF3E5F5),
            iconColor: darkPink,
            onTap: _editTrustedContact,
          ),
          const SizedBox(height: 28),

          const _PageSectionTitle(title: 'Safety essentials'),
          const SizedBox(height: 16),
          _safetyCard(
            icon: Icons.sign_language_rounded,
            title: 'Communicate your needs',
            description:
                'Use sign language, written messages or your phone '
                'to explain what assistance you need.',
            color: const Color(0xFF642D72),
            background: const Color(0xFFF3E5F5),
            onTap: _showCommunicationGuide,
          ),
          const SizedBox(height: 14),

          _safetyCard(
            icon: Icons.location_on_outlined,
            title: 'Share your location',
            description:
                'When safe to do so, share your current location '
                'with a trusted person or emergency responder.',
            color: const Color(0xFF982E72),
            background: const Color(0xFFFCE4EC),
            onTap: _shareCurrentLocation,
          ),
          const SizedBox(height: 14),

          _safetyCard(
            icon: Icons.medical_information_outlined,
            title: 'Keep important information ready',
            description:
                'Know your essential medical information and '
                'emergency contact details.',
            color: const Color(0xFFC64D79),
            background: const Color(0xFFFFE7ED),
            onTap: _showImportantInformation,
          ),

          const SizedBox(height: 22),

          const SizedBox(height: 20),

          const SizedBox(height: 22),

          // Immediate emergency warning
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2F0),
              border: Border.all(color: const Color(0xFFFFD8D3)),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFC44242),
                  size: 30,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'In an immediate emergency',
                        style: TextStyle(
                          color: Color(0xFF8F2525),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Move to a safer place if possible and contact '
                        'local emergency services. In India, dial 112.',
                        style: TextStyle(
                          color: Color(0xFF754747),
                          height: 1.6,
                          fontSize: 14,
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

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF30212D),
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _iconBox(
    IconData icon,
    Color color, {
    Color background = const Color(0xFFFFE7ED),
  }) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }

  Widget _contactCard({
    required IconData icon,
    required String title,
    required String description,
    required Color iconBackground,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E0E4)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _iconBox(icon, iconColor, background: iconBackground),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF30212D),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Color(0xFF817780),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.blueGrey, size: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _safetyCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required Color background,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDE5EB)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(icon, color, background: background),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF594553),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.65,
                    color: Color(0xFF8C808A),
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

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = '';
  String _email = '';
  String _phone = '';

  Future<void> _editProfile() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => EditProfileScreen(
          initialName: _name,
          initialEmail: _email,
          initialPhone: _phone,
          onSave: (name, email, phone) {
            setState(() {
              _name = name;
              _email = email;
              _phone = phone;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const deepPurple = Color(0xFF642D72);
    const darkPink = Color(0xFF982E72);
    const rosePink = Color(0xFFC64D79);

    return _AppPage(
      title: 'My Profile',
      subtitle: 'Your DeafConnect account and preferences.',
      icon: Icons.person_rounded,
      accent: rosePink,
      children: [
        // Profile overview with user information
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [deepPurple, darkPink, rosePink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: darkPink.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile header
              Row(
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Profile',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          _name.isEmpty ? 'DeafConnect User' : _name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Personal account',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // User details
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  children: [
                    _ProfileInfoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Full name',
                      value: _name.isEmpty ? 'Add your name' : _name,
                    ),
                    SizedBox(height: 15),
                    _ProfileInfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email address',
                      value: _email.isEmpty ? 'Add your email' : _email,
                    ),
                    SizedBox(height: 15),
                    _ProfileInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Mobile number',
                      value: _phone.isEmpty ? 'Add your mobile number' : _phone,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Edit profile button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _editProfile,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit profile information'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.10),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              const Row(
                children: [
                  Icon(
                    Icons.accessibility_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Accessibility comes first',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // Preferences
        const _PageSectionTitle(title: 'App preferences'),
        const SizedBox(height: 6),
        Text(
          'Configure how DeafConnect works for you.',
          style: TextStyle(
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 14),

        _SettingsTile(
          title: 'Camera settings',
          subtitle: 'Camera selection and video quality',
          icon: Icons.videocam_rounded,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CameraSettingsScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        _SettingsTile(
          title: 'Notifications',
          subtitle: 'Manage reminders and notifications',
          icon: Icons.notifications_active_outlined,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const NotificationSettingsScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 28),

        // Healthcare section
        const _PageSectionTitle(title: 'Healthcare & support'),
        const SizedBox(height: 6),
        Text(
          'Explore healthcare services and accessible care.',
          style: TextStyle(
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 14),

        _SettingsTile(
          icon: Icons.local_hospital_rounded,
          title: 'Find hospitals',
          subtitle: 'Explore hospitals and contact information',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const FindHospitalsScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        _SettingsTile(
          icon: Icons.medical_services_rounded,
          title: 'Find doctors',
          subtitle: 'Discover doctors and medical specialties',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const FindDoctorsScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        _SettingsTile(
          icon: Icons.accessible_forward_rounded,
          title: 'Deaf-friendly care',
          subtitle: 'Explore accessible healthcare support',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const DeafFriendlyCareScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        _SettingsTile(
          icon: Icons.emergency_rounded,
          title: 'Medical emergency help',
          subtitle: 'Access emergency medical information',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const MedicalEmergencyScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 22),

        // Accessibility reminder
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: rosePink.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: rosePink.withValues(alpha: 0.18)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.favorite_rounded, color: rosePink, size: 25),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Communication without barriers',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.titleMedium?.color,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'DeafConnect is designed to make communication '
                      'and access to support more convenient.',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color?.withValues(alpha: 0.72),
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

        const SizedBox(height: 12),
      ],
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<Widget> children;

  const _AppPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).appBarTheme.titleTextStyle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppPalette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: children,
      ),
    );
  }
}

class _PageSectionTitle extends StatelessWidget {
  final String title;

  const _PageSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppPalette.ink,
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  final _LearnProgress progress;

  const _ProgressPanel({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDDE5DF)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            height: 62,
            child: CircularProgressIndicator(
              value: progress.totalCount == 0
                  ? 0.0
                  : progress.completedCount / progress.totalCount,
              strokeWidth: 7,
              backgroundColor: const Color(0xFFE7ECE8),
              valueColor: const AlwaysStoppedAnimation(AppPalette.raspberry),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your progress',
                  style: TextStyle(color: AppPalette.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  '${progress.percentage}% complete',
                  style: const TextStyle(
                    color: AppPalette.ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${progress.completedCount} of ${progress.totalCount} phrases completed',
                  style: const TextStyle(color: AppPalette.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool completed;
  final VoidCallback? onTap;

  const _LessonTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.completed = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfaceTile(
      icon: icon,
      color: color,
      title: title,
      subtitle: subtitle,
      trailing: Icon(
        completed
            ? Icons.check_circle_rounded
            : Icons.arrow_forward_ios_rounded,
        size: 16,
        color: completed ? AppPalette.raspberry : null,
      ),
      onTap: onTap,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _SurfaceTile(
      icon: icon,
      color: AppPalette.palePink,
      title: title,
      subtitle: subtitle,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _SurfaceTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SurfaceTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDDE5DF)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: AppPalette.raspberry),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppPalette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconTheme(
                data: const IconThemeData(color: Color(0xFF8B97A8)),
                child: trailing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
