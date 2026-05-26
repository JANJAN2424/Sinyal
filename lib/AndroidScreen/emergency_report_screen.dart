import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

class EmergencyReportScreen extends StatefulWidget {
  const EmergencyReportScreen({super.key});

  @override
  State<EmergencyReportScreen> createState() => _EmergencyReportScreenState();
}

class _EmergencyReportScreenState extends State<EmergencyReportScreen> {
  static const _panelColor = Color(0xFF1B2431);
  static const _panelBorder = Color(0xFF283547);
  static const _textPrimary = Color(0xFFF3F6FB);
  static const _textSecondary = Color(0xFF9CACBE);
  static const _dangerTop = Color(0xFFFF5C46);
  static const _dangerBottom = Color(0xFFDC2C22);

  final List<_EmergencyTypeOption> _options = const [
    _EmergencyTypeOption(
      type: EmergencyType.fire,
      label: 'FIRE',
      icon: Icons.local_fire_department_rounded,
    ),
    _EmergencyTypeOption(
      type: EmergencyType.flood,
      label: 'FLOOD',
      icon: Icons.flood_rounded,
    ),
    _EmergencyTypeOption(
      type: EmergencyType.accident,
      label: 'ACCIDENT',
      icon: Icons.car_crash_rounded,
    ),
    _EmergencyTypeOption(
      type: EmergencyType.earthquake,
      label: 'EARTHQUAKE',
      icon: Icons.public_rounded,
    ),
  ];

  EmergencyType? _selectedType;
  bool _isLocating = true;
  bool _isSubmitting = false;
  String _locationLabel = 'Auto detecting...';
  bool _locationReady = false;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _detectLocation();
  }

  Future<void> _detectLocation() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocating = true;
      _locationReady = false;
      _locationLabel = 'Auto detecting...';
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setLocationUnavailable('Location service is off');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _setLocationUnavailable('Location permission needed');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isLocating = false;
        _locationReady = true;
        _currentPosition = position;
        _locationLabel =
            '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      });
    } catch (_) {
      _setLocationUnavailable('Location unavailable');
    }
  }

  void _setLocationUnavailable(String label) {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocating = false;
      _locationReady = false;
      _currentPosition = null;
      _locationLabel = label;
    });
  }

  Future<void> _submitReport() async {
    final selectedType = _selectedType;
    if (selectedType == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Select an emergency type first.')),
        );
      return;
    }

    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final reportLabel = _typeLabel(selectedType);
    try {
      final reportId = await FirebaseService().saveFieldReport(
        category: 'emergency',
        type: reportLabel.toLowerCase(),
        title: reportLabel,
        description: '$reportLabel emergency reported from the mobile app.',
        locationLabel: _locationLabel,
        locationAvailable: _locationReady,
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
      );

      if (!mounted) {
        return;
      }

      if (reportId == null) {
        throw Exception('Failed to save report');
      }

      setState(() {
        _selectedType = null;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '$reportLabel emergency was sent to the desktop command center.',
            ),
          ),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Emergency report failed. Please try again.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _typeLabel(EmergencyType type) {
    return _options.firstWhere((option) => option.type == type).label;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.38,
        topColor: const Color(0xFF16202D),
        bottomColor: const Color(0xFF101722),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: _textPrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        label: const Text(
                          'BACK',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.24),
                            blurRadius: 24,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: _dangerTop,
                                size: 28,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'EMERGENCY REPORT',
                                  style: TextStyle(
                                    color: _textPrimary,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Select Emergency Type:',
                            style: TextStyle(
                              color: _textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _options.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1.65,
                                ),
                            itemBuilder: (context, index) {
                              final option = _options[index];
                              final isSelected = _selectedType == option.type;

                              return _EmergencyTypeCard(
                                option: option,
                                isSelected: isSelected,
                                onTap: () {
                                  setState(() {
                                    _selectedType = option.type;
                                  });
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: _panelColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _panelBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF2A3647,
                                    ).withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: _isLocating
                                      ? const Padding(
                                          padding: EdgeInsets.all(10),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  _dangerTop,
                                                ),
                                          ),
                                        )
                                      : Icon(
                                          _locationReady
                                              ? Icons.location_on_rounded
                                              : Icons.location_off_rounded,
                                          color: _locationReady
                                              ? const Color(0xFF18A05E)
                                              : const Color(0xFFFF8C7D),
                                          size: 20,
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Location',
                                        style: TextStyle(
                                          color: _textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _locationLabel,
                                        style: const TextStyle(
                                          color: _textSecondary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: _detectLocation,
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    color: _textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [_dangerTop, _dangerBottom],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _dangerBottom.withValues(alpha: 0.34),
                                  blurRadius: 18,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _isSubmitting ? null : _submitReport,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.transparent,
                                disabledForegroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.3,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : const Text(
                                      'SEND EMERGENCY',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmergencyTypeCard extends StatelessWidget {
  const _EmergencyTypeCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _EmergencyTypeOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isSelected
                  ? const [Color(0xFFFF5C46), Color(0xFFDC2C22)]
                  : const [Color(0xFF2C394A), Color(0xFF1D2734)],
            ),
            border: Border.all(
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.18)
                  : const Color(0xFF2D3A4A),
            ),
            boxShadow: [
              BoxShadow(
                color: (isSelected ? const Color(0xFFDC2C22) : Colors.black)
                    .withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(option.icon, color: Colors.white, size: 26),
                const SizedBox(height: 8),
                Text(
                  option.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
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

enum EmergencyType { fire, flood, accident, earthquake }

class _EmergencyTypeOption {
  const _EmergencyTypeOption({
    required this.type,
    required this.label,
    required this.icon,
  });

  final EmergencyType type;
  final String label;
  final IconData icon;
}
