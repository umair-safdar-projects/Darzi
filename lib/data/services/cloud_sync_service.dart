import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:darzis/data/providers/local_storage_service.dart';

class CloudSyncService extends GetxService {
  final LocalStorageService _storage = Get.find<LocalStorageService>();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  Future<CloudSyncService> init() async {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (!results.contains(ConnectivityResult.none)) {
        _syncPendingData();
      }
    });
    return this;
  }

  Future<void> _syncPendingData() async {
    try {
      final firestore = FirebaseFirestore.instance;

      // Sync Customers
      final unsyncedCustomers = _storage.customersBox.values.where((c) => !c.isSynced).toList();
      for (var customer in unsyncedCustomers) {
        await firestore.collection('customers').doc(customer.id).set({
          'name': customer.name,
          'phone': customer.phone,
          'isVip': customer.isVip,
        });
        customer.isSynced = true;
        customer.save();
      }

      // Sync Orders
      final unsyncedOrders = _storage.ordersBox.values.where((o) => !o.isSynced).toList();
      for (var order in unsyncedOrders) {
        await firestore.collection('orders').doc(order.id).set({
          'customerId': order.customerId,
          'status': order.status,
          'bookingDate': order.bookingDate.toIso8601String(),
          'totalAmount': order.totalAmount,
        });
        order.isSynced = true;
        order.save();
      }

      debugPrint('Cloud Sync completed successfully for ${unsyncedCustomers.length} customers and ${unsyncedOrders.length} orders.');
    } catch (e) {
      debugPrint('Failed to sync to Firebase. It might not be fully configured yet. Error: $e');
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
