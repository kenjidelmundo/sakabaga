import 'package:flutter/material.dart';
import '../state/order_store.dart';
import 'delivery_map_page.dart';

class DeliveryPage extends StatefulWidget {
  const DeliveryPage({super.key});

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {
  static const Color skyBlue = Color(0xFF4FC3F7);

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  String _formatPreferredSchedule(BuildContext context, WaterOrder o) {
    final d = o.preferredDate;
    final t = o.preferredTime;

    if (d == null && t == null) return "Not set";

    String dateStr = "";
    if (d != null) {
      const months = [
        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec",
      ];
      dateStr = "${months[d.month - 1]} ${d.day}, ${d.year}";
    }

    String timeStr = "";
    if (t != null) timeStr = t.format(context);

    if (dateStr.isNotEmpty && timeStr.isNotEmpty) return "$dateStr • $timeStr";
    if (dateStr.isNotEmpty) return dateStr;
    return timeStr.isNotEmpty ? timeStr : "Not set";
  }

  @override
  Widget build(BuildContext context) {
    final orders = OrderStore.deliveryAcceptedOrders();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Delivery (Accepted)"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: orders.isEmpty
            ? const Center(child: Text("No delivery orders yet."))
            : ListView.separated(
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final o = orders[i];
                  final sched = _formatPreferredSchedule(context, o);
                  final cn = (o.contactNumber ?? "").trim();

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: skyBlue, width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.id,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Name: ${o.customerName}",
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text("Address: ${o.fullAddress}"),
                        if (cn.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text("Contact: $cn"),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          "Gallons: ${o.gallons}",
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: skyBlue.withOpacity(0.7)),
                            color: skyBlue.withOpacity(0.08),
                          ),
                          child: Text(
                            "Preferred Schedule: $sched",
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ✅ REAL MAP BUTTON
                        SizedBox(
                          height: 44,
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DeliveryMapPage(order: o),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: skyBlue,
                              side: const BorderSide(
                                color: skyBlue,
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.map),
                            label: const Text(
                              "SHOW MAP",
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        SizedBox(
                          height: 44,
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final ok = OrderStore.completeAndRemove(o.id);
                              if (ok) {
                                setState(() {});
                                _toast("Marked as Delivered!");
                              } else {
                                _toast("Unable to update order.");
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: skyBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              "MARK AS DELIVERED",
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
