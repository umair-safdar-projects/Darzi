import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';
import 'package:flutter/material.dart';

class CustomerIdentificationController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  /// Live-filtered list of existing customers for autocomplete.
  var suggestions = <CustomerModel>[].obs;
  CustomerModel? _selectedCustomer;

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  /// Called on every keystroke in the name field.
  void onNameChanged(String query) {
    _selectedCustomer = null;
    if (query.trim().length < 2) {
      suggestions.clear();
      return;
    }
    final q = query.toLowerCase();
    suggestions.value = _storage.customersBox.values
        .where((c) => c.name.toLowerCase().contains(q))
        .take(5)
        .toList();
  }

  /// User tapped an autocomplete suggestion.
  void selectSuggestion(CustomerModel customer) {
    _selectedCustomer = customer;
    nameController.text = customer.name;
    phoneController.text = customer.phone;
    suggestions.clear();
  }

  /// Confirm button — find or create customer, then pass customerId to wizard.
  void confirmAndProceed() {
    if (!formKey.currentState!.validate()) return;

    String customerId;

    if (_selectedCustomer != null) {
      // Returning client — use existing record.
      customerId = _selectedCustomer!.id;
    } else {
      // New client — check by phone first to avoid duplicates.
      final phone = phoneController.text.trim();
      final existing = _storage.customersBox.values
          .where((c) => c.phone == phone)
          .toList();

      if (existing.isNotEmpty) {
        customerId = existing.first.id;
      } else {
        // Create fresh customer entry.
        final newCustomer = CustomerModel()
          ..id = DateTime.now().millisecondsSinceEpoch.toString()
          ..name = nameController.text.trim()
          ..phone = phone
          ..createdAt = DateTime.now()
          ..isSynced = false;
        _storage.customersBox.add(newCustomer);
        customerId = newCustomer.id;
        CustomerListController.refreshIfRegistered();
      }
    }

    Get.toNamed(
      AppRoutes.MEASUREMENT_WIZARD,
      arguments: {'customerId': customerId},
    );
  }
}
