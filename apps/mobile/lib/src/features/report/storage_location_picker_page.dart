import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';

import '../../config/app_config.dart';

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
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  NaverMapController? _mapController;
  NLatLng? _selectedPosition;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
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
              selectedPosition: _selectedPosition,
              onMapReady: (controller) {
                _mapController = controller;
                final selectedPosition = _selectedPosition;
                if (selectedPosition != null) {
                  _showSelectedMarker(selectedPosition);
                }
              },
              onPositionSelected: _selectPosition,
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
                    decoration: const InputDecoration(
                      labelText: '주소',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latitudeController,
                          decoration: const InputDecoration(
                            labelText: '위도',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _longitudeController,
                          decoration: const InputDecoration(
                            labelText: '경도',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                        ),
                      ),
                    ],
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
        latitude: double.tryParse(_latitudeController.text.trim()),
        longitude: double.tryParse(_longitudeController.text.trim()),
      ),
    );
  }

  Future<void> _selectPosition(NLatLng position) async {
    setState(() {
      _selectedPosition = position;
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = '선택한 위치';
      }
      _latitudeController.text = position.latitude.toStringAsFixed(6);
      _longitudeController.text = position.longitude.toStringAsFixed(6);
    });

    await _showSelectedMarker(position);
  }

  Future<void> _showSelectedMarker(NLatLng position) async {
    final controller = _mapController;
    if (controller == null) {
      return;
    }

    await controller.clearOverlays(type: NOverlayType.marker);
    await controller.addOverlay(
      NMarker(
        id: 'selected_storage_location',
        position: position,
        caption: const NOverlayCaption(text: '보관 위치'),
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
    required this.selectedPosition,
    required this.onMapReady,
    required this.onPositionSelected,
  });

  final NLatLng? selectedPosition;
  final ValueChanged<NaverMapController> onMapReady;
  final ValueChanged<NLatLng> onPositionSelected;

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

    final initialPosition =
        selectedPosition ?? _StorageLocationPickerPageState._initialPosition;

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: 240,
        child: NaverMap(
          forceGesture: true,
          options: NaverMapViewOptions(
            initialCameraPosition: NCameraPosition(
              target: initialPosition,
              zoom: selectedPosition == null ? 13 : 16,
            ),
            scaleBarEnable: false,
            logoAlign: NLogoAlign.rightBottom,
            logoMargin: const EdgeInsets.fromLTRB(0, 0, 12, 12),
          ),
          onMapReady: onMapReady,
          onMapTapped: (_, latLng) => onPositionSelected(latLng),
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
