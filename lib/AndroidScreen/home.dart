import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:sinyal/models/recent_update.dart';
import 'package:sinyal/services/firebase_service.dart';
import 'package:sinyal/widgets/app_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const _panelColor = Color(0xFF1B2431);
  static const _panelBorder = Color(0xFF283547);
  static const _success = Color(0xFF18A05E);
  static const _textPrimary = Color(0xFFF3F6FB);
  static const _textSecondary = Color(0xFF9CACBE);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _mapInteractionActive = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageOpacity: 0.38,
        topColor: const Color(0xFF16202D),
        bottomColor: const Color(0xFF101722),
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SingleChildScrollView(
                physics: _mapInteractionActive
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _BrandHeader(),
                    const SizedBox(height: 18),
                    _ActionButton(
                      label: 'REPORT EMERGENCY',
                      colors: const [Color(0xFFFF5C46), Color(0xFFDC2C22)],
                      onPressed: () {
                        Navigator.of(context).pushNamed('/emergency-report');
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionButton(
                            label: 'REPORT INCIDENT',
                            colors: const [
                              Color(0xFF303C4D),
                              Color(0xFF202A38),
                            ],
                            onPressed: () {
                              Navigator.of(context).pushNamed('/incident-report');
                            },
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ActionButton(
                            label: 'VIEW ALERTS',
                            colors: const [
                              Color(0xFF28C57A),
                              HomeScreen._success,
                            ],
                            onPressed: () => _showMessage(
                              context,
                              'Alerts view is ready for the next step.',
                            ),
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _LiveMapCard(
                      onInteractionChanged: _setMapInteractionActive,
                    ),
                    const SizedBox(height: 12),
                    const _RecentUpdatesSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setMapInteractionActive(bool isActive) {
    if (_mapInteractionActive == isActive || !mounted) {
      return;
    }

    setState(() {
      _mapInteractionActive = isActive;
    });
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService().currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email ?? 'SINYAL User';
    final photoUrl = user?.photoURL;

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: SizedBox(
        height: 116,
        child: Row(
          children: [
            const SizedBox(width: 52),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Image.asset(
                    'assets/icons/logo.png',
                    height: 104,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 52,
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _ProfileShortcut(
                    displayName: displayName,
                    photoUrl: photoUrl,
                    onTap: () {
                      Navigator.of(context).pushNamed('/profile');
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileShortcut extends StatelessWidget {
  const _ProfileShortcut({
    required this.displayName,
    required this.photoUrl,
    required this.onTap,
  });

  final String displayName;
  final String? photoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;
    final fallbackLetter = displayName.trim().isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : 'U';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF202A38).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Hero(
            tag: 'profile-avatar',
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE0E4EA),
              foregroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
              child: hasPhoto
                  ? null
                  : Text(
                      fallbackLetter,
                      style: const TextStyle(
                        color: Color(0xFF475261),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.colors,
    required this.onPressed,
    this.compact = false,
  });

  final String label;
  final List<Color> colors;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(compact ? 12 : 14),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.3),
            blurRadius: compact ? 14 : 18,
            offset: const Offset(0, 8),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: compact ? 14 : 19),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(compact ? 12 : 14),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 13 : 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}

class _LiveMapCard extends StatefulWidget {
  const _LiveMapCard({
    required this.onInteractionChanged,
  });

  final ValueChanged<bool> onInteractionChanged;

  @override
  State<_LiveMapCard> createState() => _LiveMapCardState();
}

class _LiveMapCardState extends State<_LiveMapCard> {
  static const _defaultCenter = LatLng(7.0731, 125.6128);
  static const List<_NamedMapLocation> _namedLocations = [
    _NamedMapLocation(
      name: 'Downtown',
      point: LatLng(7.0707, 125.6095),
    ),
    _NamedMapLocation(
      name: 'Obrero',
      point: LatLng(7.0837, 125.6177),
    ),
    _NamedMapLocation(
      name: 'Bajada',
      point: LatLng(7.0985, 125.6138),
    ),
    _NamedMapLocation(
      name: 'Matina',
      point: LatLng(7.0636, 125.5983),
    ),
    _NamedMapLocation(
      name: 'Ecoland',
      point: LatLng(7.0518, 125.5967),
    ),
  ];

  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSubscription;
  Timer? _interactionReleaseTimer;

  LatLng? _userLocation;
  bool _isLocating = true;
  bool _mapReady = false;
  bool _canOpenAppSettings = false;
  bool _canOpenLocationSettings = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _interactionReleaseTimer?.cancel();
    widget.onInteractionChanged(false);
    super.dispose();
  }

  Future<void> _initializeLocation() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocating = true;
      _statusMessage = null;
      _canOpenAppSettings = false;
      _canOpenLocationSettings = false;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setMapError(
          message: 'Turn on location services to show your live position.',
          canOpenLocationSettings: true,
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _setMapError(
          message: 'Allow location permission so the map can center on you.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _setMapError(
          message: 'Location permission is permanently denied. Open app settings to continue.',
          canOpenAppSettings: true,
        );
        return;
      }

      final lastKnownPosition = await Geolocator.getLastKnownPosition();
      if (lastKnownPosition != null) {
        _updateUserLocation(lastKnownPosition, moveCamera: false);
      }

      final currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      _updateUserLocation(currentPosition);
      _startLocationStream();
    } catch (_) {
      _setMapError(
        message: 'We could not read your location yet. Try again in a moment.',
      );
    }
  }

  void _startLocationStream() {
    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      ),
    ).listen(
      (position) => _updateUserLocation(position),
      onError: (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _statusMessage ??= 'Location updates paused. Tap the target button to refresh.';
        });
      },
    );
  }

  void _updateUserLocation(Position position, {bool moveCamera = true}) {
    final nextLocation = LatLng(position.latitude, position.longitude);

    if (!mounted) {
      return;
    }

    setState(() {
      _userLocation = nextLocation;
      _isLocating = false;
      _statusMessage = null;
      _canOpenAppSettings = false;
      _canOpenLocationSettings = false;
    });

    if (_mapReady && moveCamera) {
      _mapController.move(nextLocation, 16);
    }
  }

  void _setMapError({
    required String message,
    bool canOpenAppSettings = false,
    bool canOpenLocationSettings = false,
  }) {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocating = false;
      _statusMessage = message;
      _canOpenAppSettings = canOpenAppSettings;
      _canOpenLocationSettings = canOpenLocationSettings;
    });
  }

  Future<void> _openAppSettings() async {
    await Geolocator.openAppSettings();
    if (!mounted) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await _initializeLocation();
  }

  Future<void> _openLocationSettings() async {
    await Geolocator.openLocationSettings();
    if (!mounted) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await _initializeLocation();
  }

  void _handleMapPointerDown(PointerDownEvent _, LatLng point) {
    _interactionReleaseTimer?.cancel();
    widget.onInteractionChanged(true);
  }

  void _handleMapPointerUp(PointerUpEvent _, LatLng point) {
    _scheduleInteractionRelease();
  }

  void _handleMapPointerCancel(PointerCancelEvent _, LatLng point) {
    _scheduleInteractionRelease();
  }

  void _scheduleInteractionRelease() {
    _interactionReleaseTimer?.cancel();
    _interactionReleaseTimer = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) {
        return;
      }
      widget.onInteractionChanged(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentCenter = _userLocation ?? _defaultCenter;
    String? actionLabel;
    Future<void> Function()? actionHandler;

    if (_canOpenLocationSettings) {
      actionLabel = 'Open Location';
      actionHandler = _openLocationSettings;
    } else if (_canOpenAppSettings) {
      actionLabel = 'App Settings';
      actionHandler = _openAppSettings;
    } else if (_statusMessage != null && !_isLocating) {
      actionLabel = 'Retry';
      actionHandler = _initializeLocation;
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: HomeScreen._panelBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 1.75,
        child: Stack(
          children: [
            Positioned.fill(
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: currentCenter,
                  initialZoom: _userLocation == null ? 12.8 : 16,
                  keepAlive: true,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.drag |
                        InteractiveFlag.flingAnimation |
                        InteractiveFlag.pinchMove |
                        InteractiveFlag.pinchZoom |
                        InteractiveFlag.doubleTapZoom,
                  ),
                  onPointerDown: _handleMapPointerDown,
                  onPointerUp: _handleMapPointerUp,
                  onPointerCancel: _handleMapPointerCancel,
                  onMapReady: () {
                    _mapReady = true;
                    final userLocation = _userLocation;
                    if (userLocation != null) {
                      _mapController.move(userLocation, 16);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://services.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                    userAgentPackageName: 'com.janjan.sinyal',
                    maxZoom: 19,
                  ),
                  MarkerLayer(
                    markers: [
                      ..._namedLocations.map(
                        (location) => Marker(
                          point: location.point,
                          width: 118,
                          height: 56,
                          alignment: Alignment.bottomCenter,
                          child: IgnorePointer(
                            child: _NamedLocationMarker(name: location.name),
                          ),
                        ),
                      ),
                      if (_userLocation != null)
                        Marker(
                          point: _userLocation!,
                          width: 118,
                          height: 92,
                          alignment: Alignment.bottomCenter,
                          child: const IgnorePointer(
                            child: _UserLocationMarker(),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: _MapActionButton(
                icon: Icons.gps_fixed_rounded,
                onPressed: _initializeLocation,
              ),
            ),
            if (_isLocating || _statusMessage != null)
              Positioned(
                left: 12,
                top: 12,
                child: _MapStatusCard(
                  isLoading: _isLocating,
                  message: _statusMessage ?? 'Finding your location...',
                  actionLabel: actionLabel,
                  onAction: actionHandler,
                ),
              ),
            const Positioned(
              right: 12,
              bottom: 12,
              child: _MapAttributionTag(),
            ),
            if (_userLocation != null && _statusMessage != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 42,
                child: _MapStatusBanner(message: _statusMessage!),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, color: const Color(0xFF243040), size: 20),
        ),
      ),
    );
  }
}

class _MapStatusCard extends StatelessWidget {
  const _MapStatusCard({
    required this.isLoading,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final bool isLoading;
  final String message;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 210),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF16212E).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isLoading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFFF5C46),
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.location_off_rounded,
                      color: Color(0xFFFF8C7D),
                      size: 16,
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFFF8C7D),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      actionLabel!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MapAttributionTag extends StatelessWidget {
  const _MapAttributionTag();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          '(C) Esri World Imagery',
          style: TextStyle(
            color: Color(0xFF243040),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MapStatusBanner extends StatelessWidget {
  const _MapStatusBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF1B2431).withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF16212E).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Text(
            'Your Location',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF3C96FF).withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFF3C96FF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NamedLocationMarker extends StatelessWidget {
  const _NamedLocationMarker({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFDAE0E8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            name,
            style: const TextStyle(
              color: Color(0xFF243040),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFFFF5C46),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ],
    );
  }
}

class _NamedMapLocation {
  const _NamedMapLocation({
    required this.name,
    required this.point,
  });

  final String name;
  final LatLng point;
}

class _RecentUpdatesSection extends StatelessWidget {
  const _RecentUpdatesSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Recent Updates',
            style: TextStyle(
              color: HomeScreen._textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),
        StreamBuilder<List<RecentUpdate>>(
          stream: FirebaseService().getRecentUpdates(limit: 5),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _UpdateStatusTile(
                icon: Icons.cloud_off_rounded,
                title: 'Updates unavailable',
                message: 'Recent updates could not be loaded right now.',
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const _UpdateStatusTile(
                icon: Icons.sync_rounded,
                title: 'Loading updates',
                message: 'Checking for the latest announcements.',
              );
            }

            final updates = snapshot.data ?? const <RecentUpdate>[];
            if (updates.isEmpty) {
              return const _UpdateStatusTile(
                icon: Icons.campaign_outlined,
                title: 'No updates yet',
                message: 'The admin desk has not posted any recent updates.',
              );
            }

            return Column(
              children: [
                for (var index = 0; index < updates.length; index++) ...[
                  _UpdateTile(
                    title: updates[index].title,
                    details: updates[index].details,
                    timeLabel: _formatRelativeUpdateTime(updates[index].updatedAt),
                    onTap: updates[index].hasDetails
                        ? () => _showUpdateDetailsSheet(context, updates[index])
                        : null,
                  ),
                  if (index < updates.length - 1) const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _UpdateTile extends StatelessWidget {
  const _UpdateTile({
    required this.title,
    required this.details,
    required this.timeLabel,
    this.onTap,
  });

  final String title;
  final String details;
  final String timeLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HomeScreen._panelColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HomeScreen._panelBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7C28).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: Color(0xFFFF9A3D),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: HomeScreen._textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (details.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          details.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HomeScreen._textSecondary,
                            fontSize: 12.5,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        timeLabel,
                        style: const TextStyle(
                          color: HomeScreen._textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: HomeScreen._textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateStatusTile extends StatelessWidget {
  const _UpdateStatusTile({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: HomeScreen._panelColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HomeScreen._panelBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF85C6FF), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: HomeScreen._textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: HomeScreen._textSecondary,
                    fontSize: 12.5,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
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

void _showUpdateDetailsSheet(BuildContext context, RecentUpdate update) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF192331),
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                update.title,
                style: const TextStyle(
                  color: HomeScreen._textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _formatDetailedUpdateTime(update.updatedAt),
                style: const TextStyle(
                  color: HomeScreen._textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (update.hasDetails) ...[
                const SizedBox(height: 16),
                Text(
                  update.details,
                  style: const TextStyle(
                    color: HomeScreen._textPrimary,
                    fontSize: 14,
                    height: 1.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

String _formatRelativeUpdateTime(DateTime date) {
  final difference = DateTime.now().difference(date);

  if (difference.inMinutes < 1) {
    return 'Just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours} hr ago';
  }
  if (difference.inDays < 7) {
    return '${difference.inDays} day ago';
  }
  return _formatDetailedUpdateTime(date);
}

String _formatDetailedUpdateTime(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${months[date.month - 1]} ${date.day}, ${date.year}  $hour:$minute $period';
}
