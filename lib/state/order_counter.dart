import 'package:flutter/foundation.dart';

class OrderCounter {
  // total orders = completed pickup + completed delivery
  static final ValueNotifier<int> totalOrders = ValueNotifier<int>(0);

  static void addCompleted() {
    totalOrders.value = totalOrders.value + 1;
  }

  static void reset() {
    totalOrders.value = 0;
  }
}
