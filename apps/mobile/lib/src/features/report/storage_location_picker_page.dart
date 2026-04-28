import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';

import '../../config/app_config.dart';
import '../../services/lost_card_api.dart';

class StorageLocationSelection {
  const StorageLocationSelection({
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
  });

  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
}

class StorageLocationPickerPage extends StatefulWidget {
  const StorageLocationPickerPage({super.key});

  @override
  State<StorageLocationPickerPage> createState() =>
      _StorageLocationPickerPageState();
}

class _StorageLocationPickerPageState extends State<StorageLocationPickerPage> {
  static const _initialPosition = NLatLng(37.5666102, 126.9783881);

  final _formKey = GlobalKey<FormState>();
  final _api = LostCardApi();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  late final NDefaultMyLocationTracker _locationTracker;
  NaverMapController? _mapController;
  NLatLng? _initialMapPosition;
  NLatLng? _selectedPosition;
  String? _selectedMarkerCaption;
  bool _isPreparingMap = AppConfig.hasNaverMapClientId;
  bool _isResolvingAddress = false;
  int _addressLookupRevision = 0;

  @override
  void initState() {
    super.initState();
    _locationTracker = NDefaultMyLocationTracker(
      onPermissionDenied: _showLocationPermissionMessage,
    )..bindAppLifecycleChange();
    _prepareInitialMapPosition();
  }

  @override
  void dispose() {
    _locationTracker
      ..disposeLocationService()
      ..unbindAppLifecycleChange();
    _api.close();
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: '뒤로',
                ),
                const SizedBox(width: 4),
                Text(
                  '보관 위치',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _StorageMapPicker(
              initialPosition: _initialMapPosition,
              isPreparingMap: _isPreparingMap,
              selectedPosition: _selectedPosition,
              onMapReady: _handleMapReady,
              onPositionSelected: _selectPosition,
              onSymbolSelected: _selectSymbol,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presetLocations.map((location) {
                return ActionChip(
                  avatar: const Icon(Icons.place, size: 18),
                  label: Text(location.name),
                  onPressed: () => Navigator.of(context).pop(location),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: '보관 장소',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '보관 장소를 입력하세요.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: '주소',
                      border: const OutlineInputBorder(),
                      suffixIcon: _isResolvingAddress
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: const Text('선택'),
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

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      StorageLocationSelection(
        name: _nameController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        latitude: _selectedPosition?.latitude,
        longitude: _selectedPosition?.longitude,
      ),
    );
  }

  Future<void> _prepareInitialMapPosition() async {
    if (!AppConfig.hasNaverMapClientId) {
      return;
    }

    NLatLng? currentPosition;
    try {
      currentPosition = await _locationTracker.startLocationService();
    } catch (exception) {
      debugPrint('Failed to load current location: $exception');
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _initialMapPosition =
          currentPosition ?? _StorageLocationPickerPageState._initialPosition;
      _isPreparingMap = false;
    });
  }

  Future<void> _selectPosition(NLatLng position) async {
    _mapController?.setLocationTrackingMode(NLocationTrackingMode.noFollow);
    setState(() {
      _selectedPosition = position;
      _selectedMarkerCaption = null;
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = '선택한 위치';
      }
      _addressController.clear();
    });

    await _showSelectedMarker(position);
    await _resolveAddress(position);
  }

  Future<void> _selectSymbol(NSymbolInfo symbolInfo) async {
    final caption = symbolInfo.caption.trim();
    final markerCaption = caption.isEmpty ? '보관 위치' : caption;

    _mapController?.setLocationTrackingMode(NLocationTrackingMode.noFollow);
    setState(() {
      _selectedPosition = symbolInfo.position;
      _selectedMarkerCaption = markerCaption;
      _nameController.text = markerCaption;
      _addressController.clear();
    });

    await _showSelectedMarker(symbolInfo.position, caption: markerCaption);
    await _resolveAddress(symbolInfo.position);
  }

  Future<void> _resolveAddress(NLatLng position) async {
    final revision = ++_addressLookupRevision;
    setState(() {
      _isResolvingAddress = true;
    });

    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await _api.reverseGeocode(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted || revision != _addressLookupRevision) {
        return;
      }

      setState(() {
        _addressController.text = result.address;
      });
    } on ApiException catch (error) {
      if (!mounted || revision != _addressLookupRevision) {
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted && revision == _addressLookupRevision) {
        setState(() {
          _isResolvingAddress = false;
        });
      }
    }
  }

  Future<void> _handleMapReady(NaverMapController controller) async {
    _mapController = controller;
    controller.setMyLocationTracker(_locationTracker);
    controller.getLocationOverlay().setIsVisible(true);

    final selectedPosition = _selectedPosition;
    if (selectedPosition != null) {
      await _showSelectedMarker(
        selectedPosition,
        caption: _selectedMarkerCaption ?? '보관 위치',
      );
      return;
    }

    controller.setLocationTrackingMode(NLocationTrackingMode.follow);
  }

  void _showLocationPermissionMessage(bool isForeverDenied) {
    if (!mounted) {
      return;
    }

    final message = isForeverDenied
        ? '설정에서 위치 권한을 허용하면 현재 위치를 지도에 표시할 수 있습니다.'
        : '위치 권한을 허용하면 현재 위치를 중심으로 지도를 볼 수 있습니다.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showSelectedMarker(
    NLatLng position, {
    String caption = '보관 위치',
  }) async {
    final controller = _mapController;
    if (controller == null) {
      return;
    }

    await controller.clearOverlays(type: NOverlayType.marker);
    await controller.addOverlay(
      NMarker(
        id: 'selected_storage_location',
        position: position,
        caption: NOverlayCaption(text: caption),
      ),
    );

    final cameraUpdate = NCameraUpdate.scrollAndZoomTo(
      target: position,
      zoom: 16,
    );
    cameraUpdate.setAnimation(duration: const Duration(milliseconds: 350));
    await controller.updateCamera(cameraUpdate);
  }
}

class _StorageMapPicker extends StatelessWidget {
  const _StorageMapPicker({
    required this.initialPosition,
    required this.isPreparingMap,
    required this.selectedPosition,
    required this.onMapReady,
    required this.onPositionSelected,
    required this.onSymbolSelected,
  });

  final NLatLng? initialPosition;
  final bool isPreparingMap;
  final NLatLng? selectedPosition;
  final ValueChanged<NaverMapController> onMapReady;
  final ValueChanged<NLatLng> onPositionSelected;
  final ValueChanged<NSymbolInfo> onSymbolSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(8);

    if (!AppConfig.hasNaverMapClientId) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: borderRadius,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.map_outlined, size: 56, color: colorScheme.outline),
              const SizedBox(height: 8),
              Text(
                '네이버 지도 Client ID가 필요합니다.',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    if (isPreparingMap) {
      return Container(
        height: 240,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: borderRadius,
        ),
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final mapPosition =
        selectedPosition ??
        initialPosition ??
        _StorageLocationPickerPageState._initialPosition;

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: 240,
        child: NaverMap(
          forceGesture: true,
          options: NaverMapViewOptions(
            initialCameraPosition: NCameraPosition(
              target: mapPosition,
              zoom: selectedPosition == null ? 13 : 16,
            ),
            locationButtonEnable: true,
            scaleBarEnable: false,
            logoAlign: NLogoAlign.rightBottom,
            logoMargin: const EdgeInsets.fromLTRB(0, 0, 12, 12),
          ),
          onMapReady: onMapReady,
          onMapTapped: (_, latLng) => onPositionSelected(latLng),
          onSymbolTapped: onSymbolSelected,
        ),
      ),
    );
  }
}

const _presetLocations = [
  StorageLocationSelection(
    name: '가까운 경찰서',
    address: '관할 경찰서 민원실',
  ),
  StorageLocationSelection(
    name: '지하철 유실물센터',
    address: '역무실 또는 유실물센터',
  ),
  StorageLocationSelection(
    name: '매장 카운터',
    address: '습득 장소 매장 카운터',
  ),
];
