
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_theme.dart';

class DeafFriendlyCareScreen extends StatefulWidget {
  const DeafFriendlyCareScreen({super.key});

  @override
  State<DeafFriendlyCareScreen> createState() =>
      _DeafFriendlyCareScreenState();
}

class _DeafFriendlyCareScreenState
    extends State<DeafFriendlyCareScreen> {
  final TextEditingController _locationController =
      TextEditingController();

  String _selectedService = 'Sign language interpreters';
  bool _isSearching = false;

  static const deepPurple = Color(0xFF642D72);
  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  static const List<String> _services = [
    'Sign language interpreters',
    'Deaf-friendly clinics',
    'Accessible hospitals',
    'Speech and hearing centres',
  ];

  static const List<IconData> _serviceIcons = [
    Icons.sign_language_rounded,
    Icons.medical_services_rounded,
    Icons.local_hospital_rounded,
    Icons.hearing_rounded,
  ];

  Future<void> _searchCare() async {
    final location = _locationController.text.trim();

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a city or area.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_isSearching) return;

    setState(() => _isSearching = true);

    final query = Uri.encodeComponent(
      '$_selectedService in $location',
    );

    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );

    try {
      final opened = await launchUrl(url);

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open the search.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open Google Maps.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text(
          'Deaf-Friendly Care',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 19,
          ),
        ),
        backgroundColor: AppPalette.background,
        foregroundColor: darkPink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            // Healthcare hero section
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
                    color: darkPink.withValues(alpha: 0.16),
                    blurRadius: 15,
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
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: const Icon(
                          Icons.accessible_forward_rounded,
                          color: Colors.white,
                          size: 31,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Healthcare without barriers',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Text(
                    'Discover healthcare services that may support '
                    'Deaf and hard-of-hearing people.',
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
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 17,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Accessible care matters',
                          style: TextStyle(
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

            // Section heading
            const Text(
              'Find the right support',
              style: TextStyle(
                color: AppPalette.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Choose a service and enter your location to get started.',
              style: TextStyle(
                color: AppPalette.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 21),

            // Service selector
            const _FieldLabel(
              icon: Icons.medical_information_outlined,
              text: 'Healthcare service',
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: AppPalette.outline),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedService,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(16),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: darkPink,
                    size: 27,
                  ),
                  items: List.generate(_services.length, (index) {
                    final service = _services[index];

                    return DropdownMenuItem<String>(
                      value: service,
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: rosePink.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              _serviceIcons[index],
                              color: darkPink,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              service,
                              style: const TextStyle(
                                color: AppPalette.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  onChanged: (value) {
                    if (value != null && value != _selectedService) {
                      setState(() => _selectedService = value);
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 21),

            // Location field
            const _FieldLabel(
              icon: Icons.location_on_outlined,
              text: 'Your location',
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _locationController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchCare(),
              decoration: InputDecoration(
                hintText: 'Enter city, town or area',
                hintStyle: const TextStyle(
                  color: AppPalette.muted,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.location_on_rounded,
                  color: darkPink,
                ),
                suffixIcon: IconButton(
                  tooltip: 'Clear location',
                  onPressed: () => _locationController.clear(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: rosePink,
                  ),
                ),
                filled: true,
                fillColor: AppPalette.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 17,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppPalette.outline,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppPalette.outline,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: darkPink,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 19),

            // Search button
            SizedBox(
              height: 55,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [darkPink, rosePink],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton.icon(
                  onPressed: _isSearching ? null : _searchCare,
                  icon: _isSearching
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.search_rounded, size: 22),
                  label: Text(
                    _isSearching
                        ? 'Opening Maps...'
                        : 'Search Accessible Care',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white70,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Accessibility information
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: AppPalette.outline),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: darkPink,
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Before you visit',
                          style: TextStyle(
                            color: AppPalette.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Results are provided by Google Maps and '
                          'may not confirm sign-language support. '
                          'Contact the provider to verify available '
                          'accessibility services before visiting.',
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

            const SizedBox(height: 13),

            // Inclusive care reminder
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: rosePink.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: rosePink.withValues(alpha: 0.18),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.sign_language_rounded,
                    color: darkPink,
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You can ask healthcare providers about sign '
                      'language interpretation, written communication '
                      'or other accommodations before your appointment.',
                      style: TextStyle(
                        color: AppPalette.muted,
                        fontSize: 12,
                        height: 1.55,
                      ),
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
}

class _FieldLabel extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FieldLabel({
    required this.icon,
    required this.text,
  });

  static const darkPink = Color(0xFF982E72);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: darkPink,
          size: 19,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppPalette.ink,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
