import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../state/order_store.dart';

class DeliveryMapPage extends StatefulWidget {
  final WaterOrder order;
  const DeliveryMapPage({super.key, required this.order});

  @override
  State<DeliveryMapPage> createState() => _DeliveryMapPageState();
}

class _DeliveryMapPageState extends State<DeliveryMapPage> {
  static const Color skyBlue = Color(0xFF4FC3F7);

  GoogleMapController? _map;

  // Station (demo)
  static const LatLng stationLatLng = LatLng(13.1394, 123.7438);

  // Customer (demo for now)
  static const LatLng demoCustomerLatLng = LatLng(13.1469, 123.7496);

  late final Set<Marker> _markers;

  bool get _isDesktop {
    // Web is NOT desktop for this check
    if (kIsWeb) return false;

    // Real desktop platforms
    return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  }

  @override
  void initState() {
    super.initState();
    _markers = {
      const Marker(
        markerId: MarkerId("station"),
        position: stationLatLng,
        infoWindow: InfoWindow(title: "Water Station"),
      ),
      Marker(
        markerId: const MarkerId("customer"),
        position: demoCustomerLatLng,
        infoWindow: InfoWindow(title: "Customer"),
      ),
    };
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  Future<void> _fitBoth() async {
    final controller = _map;
    if (controller == null) return;

    final swLat = stationLatLng.latitude < demoCustomerLatLng.latitude
        ? stationLatLng.latitude
        : demoCustomerLatLng.latitude;
    final swLng = stationLatLng.longitude < demoCustomerLatLng.longitude
        ? stationLatLng.longitude
        : demoCustomerLatLng.longitude;

    final neLat = stationLatLng.latitude > demoCustomerLatLng.latitude
        ? stationLatLng.latitude
        : demoCustomerLatLng.latitude;
    final neLng = stationLatLng.longitude > demoCustomerLatLng.longitude
        ? stationLatLng.longitude
        : demoCustomerLatLng.longitude;

    final bounds = LatLngBounds(
      southwest: LatLng(swLat, swLng),
      northeast: LatLng(neLat, neLng),
    );

    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.order.customerName;
    final addr = widget.order.fullAddress;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Map"),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text("Address: $addr"),
                const SizedBox(height: 6),
                Text(
                  _isDesktop
                      ? "Windows/macOS/Linux cannot render Google Map.\nRun on Android or Chrome (web) to see the real map."
                      : "Live map loaded.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withOpacity(0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isDesktop
                ? _DesktopPlaceholder()
                : GoogleMap(
                    initialCameraPosition: const CameraPosition(
                      target: stationLatLng,
                      zoom: 14,
                    ),
                    markers: _markers,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    onMapCreated: (c) async {
                      _map = c;
                      await Future.delayed(const Duration(milliseconds: 250));
                      await _fitBoth();
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _isDesktop
          ? null
          : FloatingActionButton(
              backgroundColor: skyBlue,
              foregroundColor: Colors.white,
              onPressed: _fitBoth,
              child: const Icon(Icons.center_focus_strong),
            ),
    );
  }
}

class _DesktopPlaceholder extends StatelessWidget {
  static const Color skyBlue = Color(0xFF4FC3F7);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: skyBlue, width: 1.2),
        color: skyBlue.withOpacity(0.08),
      ),
      child: const Center(
        child: Text(
          "MAP PLACEHOLDER (DESKTOP)\n\nRun on Android / Chrome to see Google Map.",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
