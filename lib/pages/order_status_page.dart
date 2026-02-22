import 'package:flutter/material.dart';

class OrderStatusPage extends StatelessWidget {
  OrderStatusPage({super.key});

  static const Color skyBlue = Color(0xFF4FC3F7);

  // ✅ MOCK orders (replace later with DB)
  final List<_OrderItem> orders = [
    _OrderItem(
      orderNo: "ORD-1001",
      stationName: "AquaPure Water Refilling",
      service: "Delivery",
      gallons: 3,
      schedule: "2026-02-19 10:30 AM",
      isCompleted: false, // gray
    ),
    _OrderItem(
      orderNo: "ORD-1002",
      stationName: "BlueDrop Water Station",
      service: "Pickup",
      gallons: 2,
      schedule: "2026-02-19 02:00 PM",
      isCompleted: true, // green
    ),
    _OrderItem(
      orderNo: "ORD-1003",
      stationName: "CrystalClear Water Hub",
      service: "Delivery",
      gallons: 5,
      schedule: "2026-02-20 09:00 AM",
      isCompleted: false, // gray
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Order Status"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.separated(
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _OrderCard(order: orders[i]),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final _OrderItem order;
  const _OrderCard({required this.order});

  static const Color skyBlue = Color(0xFF4FC3F7);

  @override
  Widget build(BuildContext context) {
    final isDone = order.isCompleted;
    final checkColor = isDone ? Colors.green : Colors.grey;

    final serviceText = order.service == "Pickup"
        ? (isDone ? "Picked up" : "Not picked up")
        : (isDone ? "Delivered" : "Not delivered");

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
          Icon(Icons.check_circle, size: 30, color: checkColor),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.orderNo,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (isDone ? Colors.green : Colors.grey)
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isDone ? "Completed" : "Pending",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: isDone ? Colors.green : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Text(
                  order.stationName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _MiniPill(icon: Icons.local_shipping, text: order.service),
                    _MiniPill(
                      icon: Icons.water_drop,
                      text: "${order.gallons} gallon(s)",
                    ),
                    _MiniPill(icon: Icons.schedule, text: order.schedule),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(Icons.check, color: checkColor, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      serviceText,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: checkColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MiniPill({required this.icon, required this.text});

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
          Icon(icon, size: 16, color: Colors.black54),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItem {
  final String orderNo;
  final String stationName;
  final String service; // Pickup / Delivery
  final int gallons;
  final String schedule;
  final bool isCompleted;

  _OrderItem({
    required this.orderNo,
    required this.stationName,
    required this.service,
    required this.gallons,
    required this.schedule,
    required this.isCompleted,
  });
}
