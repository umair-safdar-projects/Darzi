import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';
import 'package:darzis/presentation/customer_profile/controller/customer_profile_controller.dart';
import 'package:darzis/l10n/app_strings.dart';

class MeasurementWizardController extends GetxController {
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  late final String customerId;

  final matrixControllers = <String, TextEditingController>{};
  final matrixFocusNodes = <FocusNode>[];
  final notesController = TextEditingController();
  final notesFocusNode = FocusNode();

  bool isEditing = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;

    isEditing = args != null && args['isEditing'] == true;

    customerId = (args is Map && args['customerId'] != null)
        ? args['customerId'] as String
        : 'unknown';

    _initMatrixFields();
    _loadExistingMeasurements();
  }

  void _initMatrixFields() {
    for (final field in allMeasurementMatrixFields) {
      matrixControllers[field.key] = TextEditingController();
      matrixFocusNodes.add(FocusNode());
    }
  }

  void _loadExistingMeasurements() {
    final existing =
        _storage.measurementsBox.values.where((m) => m.customerId == customerId).toList();
    if (existing.isEmpty) return;

    existing.sort((a, b) {
      final aTime = a.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    _applySavedFields(existing.first.displayFields);
  }

  void _applySavedFields(Map<String, String> saved) {
    for (final entry in saved.entries) {
      final key = entry.key;
      final value = entry.value;

      if (key == measurementNotesKey ||
          key == 'Tafseel' ||
          key == 'Tafseil' ||
          key == 'Notes') {
        notesController.text = value;
        continue;
      }

      final matrixKey = matrixKeyForLegacy(key) ?? key;
      final controller = matrixControllers[matrixKey];
      if (controller == null) continue;

      MeasurementMatrixField? fieldDef;
      for (final field in allMeasurementMatrixFields) {
        if (field.key == matrixKey) {
          fieldDef = field;
          break;
        }
      }

      if (fieldDef?.kind == MeasurementFieldKind.toggle) {
        controller.text = isToggleFieldValueTrue(value) ? toggleYesValue : '';
      } else {
        controller.text = value;
      }
    }
  }

  Map<String, String> _collectCustomFields() {
    final result = <String, String>{};
    for (final field in allMeasurementMatrixFields) {
      final raw = matrixControllers[field.key]?.text.trim() ?? '';
      if (raw.isEmpty) continue;
      if (field.kind == MeasurementFieldKind.toggle && !isToggleFieldValueTrue(raw)) {
        continue;
      }
      result[field.key] =
          field.kind == MeasurementFieldKind.toggle ? toggleYesValue : raw;
    }
    final notes = notesController.text.trim();
    if (notes.isNotEmpty) {
      result[measurementNotesKey] = notes;
    }
    return result;
  }

  @override
  void onClose() {
    for (final controller in matrixControllers.values) {
      controller.dispose();
    }
    for (final node in matrixFocusNodes) {
      node.dispose();
    }
    notesController.dispose();
    notesFocusNode.dispose();
    super.onClose();
  }

  bool _hasAnyEntry() {
    final fields = _collectCustomFields();
    return fields.entries.any(
      (e) => e.key != measurementNotesKey && e.value.isNotEmpty,
    );
  }

  void _persistMeasurement(Map<String, String> customFields) {
    final now = DateTime.now();
    final existing = _storage.measurementsBox.values
        .where((m) => m.customerId == customerId)
        .toList();

    if (existing.isNotEmpty) {
      existing.sort((a, b) {
        final aTime = a.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      final measurement = existing.first;
      measurement.customFields = customFields;
      measurement.lastUpdated = now;
      measurement.save();
      return;
    }

    final id = now.millisecondsSinceEpoch.toString();
    _storage.measurementsBox.add(MeasurementModel()
      ..id = id
      ..customerId = customerId
      ..customFields = customFields
      ..lastUpdated = now
      ..isSynced = false);
  }

  void _notifyProfileRefresh() {
    if (Get.isRegistered<CustomerProfileController>()) {
      Get.find<CustomerProfileController>().refreshData();
    }
  }

  void saveMeasurements() {
    final customFields = _collectCustomFields();
    if (!_hasAnyEntry()) {
      AppNotifier.error(
        S.addMeasurementsTitle.tr,
        S.addMeasurementsSub.tr,
      );
      return;
    }

    _persistMeasurement(customFields);
    _notifyProfileRefresh();

    if (isEditing || Get.previousRoute == AppRoutes.CUSTOMER_PROFILE) {
      Get.back(result: true);
      AppNotifier.success(S.sizesUpdated.tr, S.sizesUpdatedSub.tr);
      return;
    }

    Get.offNamed(
      AppRoutes.CUSTOMER_PROFILE,
      arguments: {'customerId': customerId},
    );
    AppNotifier.success(S.sizesUpdated.tr, S.sizesUpdatedSub.tr);
  }
}
