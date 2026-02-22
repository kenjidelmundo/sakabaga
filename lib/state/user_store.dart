import 'package:flutter/foundation.dart';

enum UserRole { customer, station }

class CustomerProfile {
  final String email;
  final String password; // demo only (plain text)
  final String name;
  final String address;
  final String contact;

  CustomerProfile({
    required this.email,
    required this.password,
    required this.name,
    required this.address,
    required this.contact,
  });
}

class UserStore {
  // =========================
  // ROLES (your original code)
  // =========================
  static final Map<String, UserRole> _rolesByUser = {};

  static UserRole? getRole(String username) => _rolesByUser[username];

  static void setRole(String username, UserRole role) {
    _rolesByUser[username] = role;
  }

  static void clearRole(String username) {
    _rolesByUser.remove(username);
  }

  // =========================
  // CUSTOMER ACCOUNTS (NEW)
  // =========================
  static final Map<String, CustomerProfile> _customersByEmail = {};

  /// Returns false if email already exists
  static bool registerCustomer({
    required String email,
    required String password,
    required String name,
    required String address,
    required String contact,
  }) {
    final key = email.trim().toLowerCase();
    if (_customersByEmail.containsKey(key)) return false;

    _customersByEmail[key] = CustomerProfile(
      email: key,
      password: password,
      name: name.trim(),
      address: address.trim(),
      contact: contact.trim(),
    );

    // Optional: store role using email as key
    setRole(key, UserRole.customer);

    debugPrint("✅ Registered customer: $key");
    return true;
  }

  /// Returns profile if success, null if invalid
  static CustomerProfile? loginCustomer({
    required String email,
    required String password,
  }) {
    final key = email.trim().toLowerCase();
    final customer = _customersByEmail[key];
    if (customer == null) return null;
    if (customer.password != password) return null;
    return customer;
  }

  static CustomerProfile? getCustomerProfile(String email) {
    final key = email.trim().toLowerCase();
    return _customersByEmail[key];
  }
}
