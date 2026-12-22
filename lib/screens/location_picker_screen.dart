import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/widgets/custom_button.dart';
import 'package:latlong2/latlong.dart';

// A point the user dropped on the map.
class PickedLocation {
  final double latitude;
  final double longitude;

  const PickedLocation({
    required this.latitude,
    required this.longitude,
  });
}

// Simple map. The user taps once to drop a pin, then confirms.
class LocationPickerScreen extends StatefulWidget {
  final double? latitude;
  final double? longitude;

  const LocationPickerScreen({
    super.key,
    this.latitude,
    this.longitude,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  // Muscat, so the map opens on Oman when nothing is selected yet.
  static const LatLng muscat = LatLng(23.5880, 58.3829);
  LatLng? selected;
  String pinError = '';

  @override
  void initState() {
    super.initState();
    if (widget.latitude != null && widget.longitude != null) {
      selected = LatLng(widget.latitude!, widget.longitude!);
    }
  }

  @override
  Widget build(BuildContext context) {
    LatLng center = selected ?? muscat;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        title: const Text(
          'Select location',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Tap the map to drop a pin.',
              style: TextStyle(color: AppColors.textGrey, fontSize: 14),
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 12,
                onTap: (tapPosition, point) {
                  setState(() {
                    selected = point;
                    pinError = '';
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.homebite.app',
                ),
                if (selected != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selected!,
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.error,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Map data © OpenStreetMap',
              style: TextStyle(color: AppColors.textGrey, fontSize: 11),
            ),
          ),
          if (pinError.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                pinError,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: CustomButton(
              text: 'Use this location',
              onPressed: () {
                if (selected == null) {
                  setState(() {
                    pinError = 'Tap the map to drop a pin.';
                  });
                  return;
                }
                Navigator.pop(
                  context,
                  PickedLocation(
                    latitude: selected!.latitude,
                    longitude: selected!.longitude,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Looks like the other form fields, but opens the map instead of a keyboard.
class LocationButton extends StatelessWidget {
  final bool selected;
  final String emptyText;
  final String errorText;
  final VoidCallback onTap;

  const LocationButton({
    super.key,
    required this.selected,
    required this.emptyText,
    required this.onTap,
    this.errorText = '',
  });

  @override
  Widget build(BuildContext context) {
    bool hasError = errorText.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.fieldBorder,
              ),
            ),
            child: Text(
              selected ? 'Location selected' : emptyText,
              style: TextStyle(
                color: selected ? AppColors.textDark : const Color(0xFF9A9A9A),
                fontStyle: FontStyle.italic,
                fontSize: 14,
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
