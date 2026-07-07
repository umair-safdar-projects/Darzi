import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/presentation/widgets/whatsapp_template_sheet.dart';
import 'package:darzis/presentation/widgets/add_customer_sheet.dart';

class CustomerListController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  var allCustomers = <CustomerModel>[].obs;
  var filteredCustomers = <CustomerModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllCustomersFromLocalDB();
  }

  void fetchAllCustomersFromLocalDB() {
    final customers = _storage.customersBox.values.toList();
    // Sort by name alphabetically
    customers.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    
    allCustomers.value = customers;
    filteredCustomers.value = customers;
  }

  /// Reloads the list when customers are created elsewhere (orders, voice entry, etc.).
  static void refreshIfRegistered() {
    if (Get.isRegistered<CustomerListController>()) {
      Get.find<CustomerListController>().fetchAllCustomersFromLocalDB();
    }
  }

  void searchCustomers(String query) {
    if (query.trim().isEmpty) {
      filteredCustomers.value = allCustomers;
      return;
    }
    
    final lowerQuery = query.toLowerCase();
    filteredCustomers.value = allCustomers.where((c) {
      return c.name.toLowerCase().contains(lowerQuery) || c.phone.contains(query);
    }).toList();
  }

  void deleteCustomerProfile(String customerId) {
    _storage.customersBox.delete(customerId);
    fetchAllCustomersFromLocalDB();
    AppNotifier.success('Deleted', 'Customer profile removed successfully.');
  }

  void openCustomerProfile(String customerId) {
    Get.toNamed(
      AppRoutes.CUSTOMER_PROFILE,
      arguments: {'customerId': customerId},
    );
  }

  void launchWhatsApp(CustomerModel customer) {
    Get.bottomSheet(
      WhatsAppTemplateSheet(customer: customer),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  /// Calculates VIP status. Returns true if the customer has 3 or more orders.
  bool isVipCustomer(String customerId) {
    final orderCount = _storage.ordersBox.values.where((o) => o.customerId == customerId).length;
    return orderCount >= 3;
  }

  void showAddCustomerSheet() {
    Get.bottomSheet(
      const AddCustomerSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
