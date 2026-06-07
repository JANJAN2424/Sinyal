import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sinyal/Desktop/admin_desktop_navigation_panel.dart';
import 'package:sinyal/Desktop/desktop_admin_constants.dart';
import 'package:sinyal/widgets/app_background.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminMapCheckerScreen extends StatefulWidget {
  const AdminMapCheckerScreen({super.key});

  @override
  State<AdminMapCheckerScreen> createState() => _AdminMapCheckerScreenState();
}

class _AdminMapCheckerScreenState extends State<AdminMapCheckerScreen> {
  static const _defaultCenter = LatLng(9.07764, 126.18564);

  final MapController _mapController = MapController();
  final TextEditingController _coordinatesController = TextEditingController();

  LatLng? _checkedLocation;
  String? _errorText;
  bool _isResolvingIdentifier = false;
  bool _mapReady = false;

  @override
  void dispose() {
    _coordinatesController.dispose();
    super.dispose();
  }

  Future<void> _pasteCoordinates() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboardData?.text?.trim();
    if (text == null || text.isEmpty) {
      setState(() {
        _errorText = 'Clipboard does not contain coordinates.';
      });
      return;
    }

    _coordinatesController.text = text;
    await _checkCoordinates();
  }

  Future<void> _checkCoordinates() async {
    if (_isResolvingIdentifier) {
      return;
    }

    final parsedLocation = _parseCoordinates(_coordinatesController.text);
    if (parsedLocation == null) {
      final identifier = _gpsCoordinatesIdentifierFromInput(
        _coordinatesController.text,
      );
      if (identifier != null) {
        await _checkGpsCoordinatesIdentifier(identifier);
        return;
      }

      setState(() {
        _errorText = 'Paste a valid latitude and longitude.';
      });
      return;
    }

    setState(() {
      _checkedLocation = parsedLocation;
      _errorText = null;
    });
    _moveMap(parsedLocation);
  }

  Future<void> _checkGpsCoordinatesIdentifier(String identifier) async {
    setState(() {
      _isResolvingIdentifier = true;
      _errorText = null;
    });

    try {
      final location = await _fetchGpsCoordinatesIdentifier(identifier);
      if (!mounted) {
        return;
      }

      if (location == null) {
        setState(() {
          _errorText = 'GPS Coordinates API could not find that identifier.';
        });
        return;
      }

      _coordinatesController.text = _formatCoordinates(location);
      setState(() {
        _checkedLocation = location;
        _errorText = null;
      });
      _moveMap(location);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorText = 'GPS Coordinates API is unavailable right now.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isResolvingIdentifier = false;
        });
      }
    }
  }

  Future<LatLng?> _fetchGpsCoordinatesIdentifier(String identifier) async {
    final response = await NetworkAssetBundle(
      Uri.parse('https://www.gps-coordinates.net/api/'),
    ).loadString(identifier);
    final decoded = jsonDecode(response);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    if ('${decoded['responseCode']}' != '200') {
      return null;
    }

    final latitude = double.tryParse('${decoded['latitude']}');
    final longitude = double.tryParse('${decoded['longitude']}');
    if (latitude == null || longitude == null) {
      return null;
    }
    if (!_isValidCoordinatePair(latitude, longitude)) {
      return null;
    }

    return LatLng(latitude, longitude);
  }

  void _moveMap(LatLng location) {
    if (!_mapReady) {
      return;
    }
    _mapController.move(location, 17);
  }

  LatLng? _parseCoordinates(String input) {
    final matches = RegExp(
      r'[-+]?(?:\d+(?:\.\d*)?|\.\d+)',
    ).allMatches(input).toList();
    if (matches.length < 2) {
      return null;
    }

    final latitude = double.tryParse(matches[0].group(0)!);
    final longitude = double.tryParse(matches[1].group(0)!);
    if (latitude == null || longitude == null) {
      return null;
    }
    if (!_isValidCoordinatePair(latitude, longitude)) {
      return null;
    }

    return LatLng(latitude, longitude);
  }

  bool _isValidCoordinatePair(double latitude, double longitude) {
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  String? _gpsCoordinatesIdentifierFromInput(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null &&
        uri.host.replaceFirst('www.', '') == 'gps-coordinates.net') {
      final segments = uri.pathSegments.where((segment) {
        return segment.trim().isNotEmpty;
      }).toList();
      final apiIndex = segments.indexOf('api');
      final idIndex = segments.indexOf('id');
      final identifierIndex = apiIndex == -1 ? idIndex : apiIndex;
      if (identifierIndex != -1 && identifierIndex + 1 < segments.length) {
        return _normalizeGpsCoordinatesIdentifier(
          segments[identifierIndex + 1],
        );
      }
    }

    if (!RegExp(r'[a-zA-Z]').hasMatch(trimmed)) {
      return null;
    }

    return _normalizeGpsCoordinatesIdentifier(trimmed);
  }

  String _normalizeGpsCoordinatesIdentifier(String identifier) {
    return Uri.decodeComponent(identifier)
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '+');
  }

  String _formatCoordinates(LatLng location) {
    return '${location.latitude.toStringAsFixed(6)}, '
        '${location.longitude.toStringAsFixed(6)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.32,
        topColor: const Color(0xFF152131),
        bottomColor: desktopCanvas,
        child: SafeArea(
          child: AdminDesktopPageShell(
            currentSection: AdminDesktopSection.mapChecker,
            child: _MapCheckerContent(
              mapController: _mapController,
              coordinatesController: _coordinatesController,
              checkedLocation: _checkedLocation,
              errorText: _errorText,
              isResolvingIdentifier: _isResolvingIdentifier,
              onPaste: _pasteCoordinates,
              onCheck: _checkCoordinates,
              onMapReady: () {
                _mapReady = true;
                final checkedLocation = _checkedLocation;
                if (checkedLocation != null) {
                  _moveMap(checkedLocation);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MapCheckerContent extends StatelessWidget {
  const _MapCheckerContent({
    required this.mapController,
    required this.coordinatesController,
    required this.checkedLocation,
    required this.errorText,
    required this.isResolvingIdentifier,
    required this.onPaste,
    required this.onCheck,
    required this.onMapReady,
  });

  final MapController mapController;
  final TextEditingController coordinatesController;
  final LatLng? checkedLocation;
  final String? errorText;
  final bool isResolvingIdentifier;
  final Future<void> Function() onPaste;
  final Future<void> Function() onCheck;
  final VoidCallback onMapReady;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MapCheckerHeader(),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final isStacked = constraints.maxWidth < 980;
            final controls = _CoordinateControlPanel(
              controller: coordinatesController,
              checkedLocation: checkedLocation,
              errorText: errorText,
              isResolvingIdentifier: isResolvingIdentifier,
              onPaste: onPaste,
              onCheck: onCheck,
            );
            final map = _CoordinateMapPanel(
              mapController: mapController,
              checkedLocation: checkedLocation,
              onMapReady: onMapReady,
            );

            if (isStacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  controls,
                  const SizedBox(height: 18),
                  map,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: controls),
                const SizedBox(width: 18),
                Expanded(flex: 7, child: map),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MapCheckerHeader extends StatelessWidget {
  const _MapCheckerHeader();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 18,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Map Checker',
                style: TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Paste report coordinates or a GPS-coordinates.net identifier to verify the exact field location.',
                style: TextStyle(
                  color: desktopTextSecondary,
                  fontSize: 14,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.place_rounded, color: desktopAccentAmber, size: 20),
              SizedBox(width: 10),
              Text(
                'Latitude / Longitude Lookup',
                style: TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CoordinateControlPanel extends StatelessWidget {
  const _CoordinateControlPanel({
    required this.controller,
    required this.checkedLocation,
    required this.errorText,
    required this.isResolvingIdentifier,
    required this.onPaste,
    required this.onCheck,
  });

  final TextEditingController controller;
  final LatLng? checkedLocation;
  final String? errorText;
  final bool isResolvingIdentifier;
  final Future<void> Function() onPaste;
  final Future<void> Function() onCheck;

  @override
  Widget build(BuildContext context) {
    return _MapCheckerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Coordinate Lookup',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Paste copied report coordinates, an API identifier, or a GPS-coordinates.net location URL.',
            style: TextStyle(
              color: desktopTextSecondary,
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: controller,
            onSubmitted: (_) {
              onCheck();
            },
            style: const TextStyle(
              color: desktopTextPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: '9.07764, 126.18564 or eiffeltower',
              errorText: errorText,
              prefixIcon: const Icon(Icons.pin_drop_rounded),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: desktopAccentBlue),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: desktopAccentRose),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isResolvingIdentifier
                      ? null
                      : () {
                          onPaste();
                        },
                  icon: const Icon(Icons.content_paste_rounded),
                  label: const Text('Paste'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: desktopAccentMint,
                    side: BorderSide(
                      color: desktopAccentMint.withValues(alpha: 0.32),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: isResolvingIdentifier
                      ? null
                      : () {
                          onCheck();
                        },
                  icon: isResolvingIdentifier
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF07111D),
                            ),
                          ),
                        )
                      : const Icon(Icons.travel_explore_rounded),
                  label: Text(isResolvingIdentifier ? 'Checking' : 'Check'),
                  style: FilledButton.styleFrom(
                    backgroundColor: desktopAccentBlue,
                    foregroundColor: const Color(0xFF07111D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _LocationSummary(location: checkedLocation),
        ],
      ),
    );
  }
}

class _LocationSummary extends StatelessWidget {
  const _LocationSummary({required this.location});

  final LatLng? location;

  @override
  Widget build(BuildContext context) {
    final latitude = location?.latitude.toStringAsFixed(6) ?? '--';
    final longitude = location?.longitude.toStringAsFixed(6) ?? '--';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exact Location',
            style: TextStyle(
              color: desktopTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          _CoordinateLine(label: 'Latitude', value: latitude),
          const SizedBox(height: 10),
          _CoordinateLine(label: 'Longitude', value: longitude),
          if (location != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _openGpsCoordinatesLink(context, location!),
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Open GPS Coordinates'),
              style: FilledButton.styleFrom(
                backgroundColor: desktopAccentAmber,
                foregroundColor: const Color(0xFF07111D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _copyGpsCoordinatesLink(context, location!),
              icon: const Icon(Icons.link_rounded),
              label: const Text('Copy GPS Coordinates Link'),
              style: OutlinedButton.styleFrom(
                foregroundColor: desktopAccentBlue,
                side: BorderSide(
                  color: desktopAccentBlue.withValues(alpha: 0.32),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openGpsCoordinatesLink(
    BuildContext context,
    LatLng location,
  ) async {
    final uri = Uri.parse(_gpsCoordinatesSatelliteUrl(location));
    final didLaunch = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!context.mounted) {
      return;
    }

    if (!didLaunch) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not open GPS Coordinates.')),
        );
    }
  }

  Future<void> _copyGpsCoordinatesLink(
    BuildContext context,
    LatLng location,
  ) async {
    final url = _gpsCoordinatesSatelliteUrl(location);
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('GPS Coordinates link copied.')),
      );
  }

  String _gpsCoordinatesSatelliteUrl(LatLng location) {
    final latitude = location.latitude.toStringAsFixed(6);
    final longitude = location.longitude.toStringAsFixed(6);
    return 'https://www.gps-coordinates.net/latitude-longitude/'
        '$latitude/$longitude/19/satellite';
  }
}

class _CoordinateLine extends StatelessWidget {
  const _CoordinateLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: desktopTextSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: desktopTextPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CoordinateMapPanel extends StatelessWidget {
  const _CoordinateMapPanel({
    required this.mapController,
    required this.checkedLocation,
    required this.onMapReady,
  });

  final MapController mapController;
  final LatLng? checkedLocation;
  final VoidCallback onMapReady;

  @override
  Widget build(BuildContext context) {
    final center = checkedLocation ?? _AdminMapCheckerScreenState._defaultCenter;

    return _MapCheckerPanel(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          height: 560,
          child: Stack(
            children: [
              FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: checkedLocation == null ? 12 : 17,
                  keepAlive: true,
                  onMapReady: onMapReady,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.drag |
                        InteractiveFlag.flingAnimation |
                        InteractiveFlag.pinchMove |
                        InteractiveFlag.pinchZoom |
                        InteractiveFlag.doubleTapZoom |
                        InteractiveFlag.scrollWheelZoom,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                    userAgentPackageName: 'com.janjan.sinyal',
                    maxNativeZoom: 19,
                    maxZoom: 19,
                  ),
                  if (checkedLocation != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: checkedLocation!,
                          width: 142,
                          height: 96,
                          alignment: Alignment.bottomCenter,
                          child: const IgnorePointer(
                            child: _CheckedLocationMarker(),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              Positioned(
                top: 16,
                left: 16,
                child: _MapStatusBadge(
                  text: checkedLocation == null
                      ? 'Paste coordinates to place a marker'
                      : 'Marker placed at exact coordinates',
                  icon: checkedLocation == null
                      ? Icons.content_paste_search_rounded
                      : Icons.gps_fixed_rounded,
                  color: checkedLocation == null
                      ? desktopAccentAmber
                      : desktopAccentMint,
                ),
              ),
              const Positioned(
                right: 16,
                bottom: 16,
                child: _MapAttributionBadge(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckedLocationMarker extends StatelessWidget {
  const _CheckedLocationMarker();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 142,
      height: 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF07111D).withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: desktopAccentMint),
              ),
              child: const Text(
                'Exact Location',
                style: TextStyle(
                  color: desktopTextPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Image.asset(
              'assets/icons/location.png',
              width: 56,
              height: 56,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapStatusBadge extends StatelessWidget {
  const _MapStatusBadge({
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF07111D).withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: desktopTextPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapAttributionBadge extends StatelessWidget {
  const _MapAttributionBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF07111D).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        'Esri World Imagery',
        style: TextStyle(
          color: desktopTextSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MapCheckerPanel extends StatelessWidget {
  const _MapCheckerPanel({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 22, 22, 22),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: child,
    );
  }
}
