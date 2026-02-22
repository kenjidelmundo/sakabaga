import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

enum FulfillmentType { pickup, delivery }

enum OrderStatus { pending, accepted, completed }

class WaterOrder {
  final String id;
  final String customerName;

  // address (supports old + new)
  final String? purokNo;
  final String? cityMunicipality;
  final String? address;

  final String? contactNumber;
  final int gallons;

  final FulfillmentType fulfillmentType;
  OrderStatus status;

  // preferred schedule
  final DateTime? preferredDate;
  final TimeOfDay? preferredTime;

  WaterOrder({
    required this.id,
    required this.customerName,
    required this.gallons,
    required this.fulfillmentType,
    this.contactNumber,
    this.purokNo,
    this.cityMunicipality,
    this.address,
    this.preferredDate,
    this.preferredTime,
    this.status = OrderStatus.pending,
  });

  String get fullAddress {
    final p = (purokNo ?? "").trim();
    final c = (cityMunicipality ?? "").trim();
    final a = (address ?? "").trim();

    if (p.isNotEmpty && c.isNotEmpty) return "$p, $c";
    if (c.isNotEmpty) return c;
    if (p.isNotEmpty) return p;
    if (a.isNotEmpty) return a;
    return "N/A";
  }

  String get fulfillmentLabel =>
      fulfillmentType == FulfillmentType.pickup ? "Pick Up" : "Delivery";
}

class OrderStore {
  /// ✅ Total completed orders counter (pickup + delivery)
  static final ValueNotifier<int> totalOrders = ValueNotifier<int>(0);

  static final List<WaterOrder> _orders = [
    WaterOrder(
      id: "ORD-1001",
      customerName: "Juan Dela Cruz",
      gallons: 3,
      fulfillmentType: FulfillmentType.delivery,
      purokNo: "Purok 1",
      cityMunicipality: "Legazpi City, Albay",
      contactNumber: "09123456789",
      preferredDate: DateTime(2026, 2, 21),
      preferredTime: const TimeOfDay(hour: 15, minute: 30),
    ),
    WaterOrder(
      id: "ORD-1002",
      customerName: "Maria Santos",
      gallons: 5,
      fulfillmentType: FulfillmentType.pickup,
      address: "Daraga, Albay",
      preferredDate: DateTime(2026, 2, 22),
      preferredTime: const TimeOfDay(hour: 9, minute: 0),
    ),
    WaterOrder(
      id: "ORD-1003",
      customerName: "Pedro Reyes",
      gallons: 2,
      fulfillmentType: FulfillmentType.pickup,
      address: "Tabaco City, Albay",
      preferredDate: null,
      preferredTime: null,
    ),
  ];

  // =========================
  // LISTS
  // =========================
  static List<WaterOrder> pendingOrders() => _orders
      .where((o) => o.status == OrderStatus.pending)
      .toList(growable: false);

  static List<WaterOrder> pickupAcceptedOrders() => _orders
      .where(
        (o) =>
            o.status == OrderStatus.accepted &&
            o.fulfillmentType == FulfillmentType.pickup,
      )
      .toList(growable: false);

  static List<WaterOrder> deliveryAcceptedOrders() => _orders
      .where(
        (o) =>
            o.status == OrderStatus.accepted &&
            o.fulfillmentType == FulfillmentType.delivery,
      )
      .toList(growable: false);

  static List<WaterOrder> all() => List.unmodifiable(_orders);

  // =========================
  // ACTIONS
  // =========================
  static bool accept(String id) {
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx == -1) return false;

    final o = _orders[idx];
    if (o.status != OrderStatus.pending) return false;

    o.status = OrderStatus.accepted;
    debugPrint("✅ Accepted order: $id -> ${o.fulfillmentLabel}");
    return true;
  }

  /// ✅ Called by PickUpPage + DeliveryPage DONE buttons
  /// Adds +1 to totalOrders every successful completion
  static bool completeAndRemove(String id) {
    final idx = _orders.indexWhere((o) => o.id == id);
    if (idx == -1) return false;

    _orders[idx].status = OrderStatus.completed;
    _orders.removeAt(idx);

    // ✅ increment total on every completed pickup/delivery
    totalOrders.value = totalOrders.value + 1;

    debugPrint("✅ Completed and removed: $id | Total: ${totalOrders.value}");
    return true;
  }

  static void addOrder({
    required String customerName,
    required int gallons,
    required FulfillmentType fulfillmentType,
    String? contactNumber,
    String? purokNo,
    String? cityMunicipality,
    String? address,
    DateTime? preferredDate,
    TimeOfDay? preferredTime,
  }) {
    final id = "ORD-${1000 + _orders.length + 1}";
    _orders.insert(
      0,
      WaterOrder(
        id: id,
        customerName: customerName,
        gallons: gallons,
        fulfillmentType: fulfillmentType,
        contactNumber: contactNumber,
        purokNo: purokNo,
        cityMunicipality: cityMunicipality,
        address: address,
        preferredDate: preferredDate,
        preferredTime: preferredTime,
      ),
    );
    debugPrint("✅ New order added: $id");
  }

  static void resetTotalOrders() {
    totalOrders.value = 0;
  }
}
