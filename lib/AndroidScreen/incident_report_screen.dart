import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

class IncidentReportScreen extends StatefulWidget {
  const IncidentReportScreen({super.key});

  @override
  State<IncidentReportScreen> createState() => _IncidentReportScreenState();
}

class _IncidentReportScreenState extends State<IncidentReportScreen> {
  static const _panelColor = Color(0xFF1B2431);
  static const _panelBorder = Color(0xFF283547);
  static const _textPrimary = Color(0xFFF3F6FB);
  static const _textSecondary = Color(0xFF9CACBE);
  static const _fieldColor = Color(0xFF111923);
  static const _accentBlue = Color(0xFF4A90FF);
  static const _accentRed = Color(0xFFFF5C46);
  static const _dangerBottom = Color(0xFFDC2C22);

  final TextEditingController _descriptionController = TextEditingController();

  final List<_IncidentTypeOption> _options = const [
    _IncidentTypeOption(
      type: IncidentType.flood,
      label: 'Flood',
      icon: Icons.flood_rounded,
      color: _accentBlue,
    ),
    _IncidentTypeOption(
      type: IncidentType.fire,
      label: 'Fire',
      icon: Icons.local_fire_department_rounded,
      color: _accentRed,
    ),
    _IncidentTypeOption(
      type: IncidentType.earthquake,
      label: 'Earthquake',
      icon: Icons.vibration_rounded,
      color: Color(0xFFF0C057),
    ),
    _IncidentTypeOption(
      type: IncidentType.accident,
      label: 'Accident',
      icon: Icons.car_crash_rounded,
      color: Color(0xFFB2C0D0),
    ),
  ];

  IncidentType? _selectedType;
  bool _isLocating = true;
  bool _isSubmitting = false;
  bool _locationReady = false;
  String _locationLabel = 'Auto Detected';
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _detectLocation();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _detectLocation() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocating = true;
      _locationReady = false;
      _locationLabel = 'Auto Detecting...';
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setLocationState('Location service off');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _setLocationState('Location permission needed');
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
            'Auto Detected (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
      });
    } catch (_) {
      _setLocationState('Location unavailable');
    }
  }

  void _setLocationState(String label) {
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

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label is ready for the next step.')),
      );
  }

  Future<void> _submitIncident() async {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Select an incident type first.')),
        );
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Describe the situation before submitting.'),
          ),
        );
      return;
    }

    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final selected = _options.firstWhere((item) => item.type == _selectedType);
    final description = _descriptionController.text.trim();

    try {
      final reportId = await FirebaseService().saveFieldReport(
        category: 'incident',
        type: selected.label.toLowerCase(),
        title: selected.label,
        description: description,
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
        _descriptionController.clear();
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${selected.label} incident was sent to the desktop command center.',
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
            content: Text('Incident report failed. Please try again.'),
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
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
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
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: _textPrimary,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Report Incident',
                              style: TextStyle(
                                color: _textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Select Incident Type',
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isCompactScreen = constraints.maxWidth < 390;
                          final crossAxisCount = isCompactScreen ? 2 : 4;
                          final childAspectRatio = isCompactScreen ? 2.1 : 0.9;

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _options.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: childAspectRatio,
                                ),
                            itemBuilder: (context, index) {
                              final option = _options[index];
                              final isSelected = _selectedType == option.type;

                              return _IncidentTypeCard(
                                option: option,
                                isSelected: isSelected,
                                compactLayout: isCompactScreen,
                                onTap: () {
                                  setState(() {
                                    _selectedType = option.type;
                                  });
                                },
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Describe the Situation...',
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 4,
                        style: const TextStyle(color: _textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Briefly explain what happened...',
                          hintStyle: const TextStyle(color: _textSecondary),
                          filled: true,
                          fillColor: _fieldColor,
                          contentPadding: const EdgeInsets.all(14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _panelBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _panelBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: _accentBlue),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Add Photos',
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _PhotoActionButton(
                              icon: Icons.photo_camera_back_rounded,
                              label: 'Take Photo',
                              onPressed: () => _showComingSoon('Take Photo'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PhotoActionButton(
                              icon: Icons.upload_file_rounded,
                              label: 'Upload Image',
                              onPressed: () => _showComingSoon('Upload Image'),
                            ),
                          ),
                        ],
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
                          children: [
                            const Text(
                              'Location : ',
                              style: TextStyle(
                                color: _textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                _locationLabel,
                                style: const TextStyle(
                                  color: _textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (_isLocating)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.1,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _accentBlue,
                                  ),
                                ),
                              )
                            else
                              Icon(
                                _locationReady
                                    ? Icons.check_rounded
                                    : Icons.refresh_rounded,
                                color: _locationReady
                                    ? const Color(0xFF28C57A)
                                    : _textPrimary,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_accentRed, _dangerBottom],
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
                          onPressed: _isSubmitting ? null : _submitIncident,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.transparent,
                            disabledForegroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'SUBMIT REPORT',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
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

class _IncidentTypeCard extends StatelessWidget {
  const _IncidentTypeCard({
    required this.option,
    required this.isSelected,
    required this.compactLayout,
    required this.onTap,
  });

  final _IncidentTypeOption option;
  final bool isSelected;
  final bool compactLayout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconSize = compactLayout ? 22.0 : 24.0;
    final fontSize = compactLayout ? 13.0 : 11.0;
    final spacing = compactLayout ? 10.0 : 8.0;
    final padding = compactLayout
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 12)
        : const EdgeInsets.symmetric(horizontal: 6, vertical: 10);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected
                ? option.color.withValues(alpha: 0.18)
                : _IncidentReportScreenState._panelColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? option.color
                  : _IncidentReportScreenState._panelBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: padding,
            child: compactLayout
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(option.icon, color: option.color, size: iconSize),
                      SizedBox(width: spacing),
                      Flexible(
                        child: Text(
                          option.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _IncidentReportScreenState._textPrimary,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(option.icon, color: option.color, size: iconSize),
                      SizedBox(height: spacing),
                      Text(
                        option.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _IncidentReportScreenState._textPrimary,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w700,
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

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: _IncidentReportScreenState._panelColor,
        foregroundColor: _IncidentReportScreenState._textPrimary,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(
            color: _IncidentReportScreenState._panelBorder,
          ),
        ),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}

enum IncidentType { flood, fire, earthquake, accident }

class _IncidentTypeOption {
  const _IncidentTypeOption({
    required this.type,
    required this.label,
    required this.icon,
    required this.color,
  });

  final IncidentType type;
  final String label;
  final IconData icon;
  final Color color;
}
