import 'package:flutter/material.dart';
import 'order_details_page.dart';

class WaterStationsPage extends StatelessWidget {
  WaterStationsPage({super.key}); // ✅ not const

  static const Color skyBlue = Color(0xFF4FC3F7);

  @override
  Widget build(BuildContext context) {
    final stations = <_Station>[
      _Station(
        name: "AquaPure Water Refilling",
        address: "Brgy. San Roque, City Proper",
        distanceKm: 1.2,
        rating: 4.7,
        isOpen: true,
      ),
      _Station(
        name: "BlueDrop Water Station",
        address: "Near Public Market",
        distanceKm: 2.8,
        rating: 4.5,
        isOpen: true,
      ),
      _Station(
        name: "CrystalClear Water Hub",
        address: "Highway Road, Corner Storefront",
        distanceKm: 4.1,
        rating: 4.2,
        isOpen: false,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Nearby Water Stations"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Available stations in your area",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: stations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _StationCard(station: stations[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  final _Station station;
  const _StationCard({required this.station});

  static const Color skyBlue = Color(0xFF4FC3F7);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: skyBlue, width: 1.1),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: skyBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.water_drop, color: skyBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  station.address,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Pill(
                      icon: Icons.place,
                      text: "${station.distanceKm.toStringAsFixed(1)} km",
                    ),
                    _Pill(
                      icon: Icons.star,
                      text: station.rating.toStringAsFixed(1),
                    ),
                    _Pill(
                      icon: station.isOpen ? Icons.check_circle : Icons.cancel,
                      text: station.isOpen ? "Open" : "Closed",
                      iconColor: station.isOpen ? Colors.green : Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // ✅ ORDER button opens order page
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: skyBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderDetailsPage(
                    // ✅ not const
                    stationName: station.name,
                    stationAddress: station.address,
                  ),
                ),
              );
            },
            child: const Text(
              "Order",
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? iconColor;

  const _Pill({required this.icon, required this.text, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor ?? Colors.black54),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _Station {
  final String name;
  final String address;
  final double distanceKm;
  final double rating;
  final bool isOpen;

  _Station({
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.isOpen,
  });
}
