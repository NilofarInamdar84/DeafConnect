
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_theme.dart';

class FindDoctorsScreen extends StatefulWidget {
  const FindDoctorsScreen({super.key});

  @override
  State<FindDoctorsScreen> createState() =>
      _FindDoctorsScreenState();
}

class _FindDoctorsScreenState extends State<FindDoctorsScreen> {
  final TextEditingController _locationController =
      TextEditingController();

  bool _isOpeningMaps = false;

  static const deepPurple = Color(0xFF642D72);
  static const darkPink = Color(0xFF982E72);
  static const rosePink = Color(0xFFC64D79);

  Future<void> _searchDoctors() async {
    final location = _locationController.text.trim();

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a city or area.'),
        ),
      );
      return;
    }

    if (_isOpeningMaps) return;

    setState(() => _isOpeningMaps = true);

    final query = Uri.encodeComponent('doctors in $location');
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );

    try {
      final opened = await launchUrl(url);

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open doctor search.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open Google Maps.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isOpeningMaps = false);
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
        title: const Text('Find Doctors'),
        backgroundColor: AppPalette.surface,
        foregroundColor: darkPink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: ListView(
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.medical_services_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                      SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          'Find doctors near you',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Discover doctors, clinics and medical '
                    'specialists by searching your preferred area.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Search location',
              style: TextStyle(
                color: AppPalette.ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Enter a city or area to explore available doctors.',
              style: TextStyle(
                color: AppPalette.muted,
                fontSize: 13,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 16),

            // Location search field
            TextField(
              controller: _locationController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchDoctors(),
              decoration: InputDecoration(
                hintText: 'e.g. Pune, Pimpri, Nashik',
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
                    width: 1.6,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Search button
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
                ),
                child: ElevatedButton.icon(
                  onPressed:
                      _isOpeningMaps ? null : _searchDoctors,
                  icon: _isOpeningMaps
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.search_rounded),
                  label: Text(
                    _isOpeningMaps
                        ? 'Opening Maps...'
                        : 'Search Doctors',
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
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Search information
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: AppPalette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppPalette.outline,
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.medical_information_outlined,
                    color: darkPink,
                    size: 25,
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose the right healthcare provider',
                          style: TextStyle(
                            color: AppPalette.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Results open in Google Maps. Check the '
                          'doctor’s qualifications, specialty, '
                          'clinic address and availability before '
                          'booking an appointment.',
                          style: TextStyle(
                            color: AppPalette.muted,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Accessibility reminder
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
                    Icons.accessibility_new_rounded,
                    color: darkPink,
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'For accessible care, ask the clinic about '
                      'sign-language interpretation, written '
                      'communication or other accommodations '
                      'before your visit.',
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
          ],
        ),
      ),
    );
  }
}
