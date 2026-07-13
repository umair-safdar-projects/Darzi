import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/measurement_wizard_controller.dart';
import 'widgets/measurement_dashboard_matrix.dart';

class MeasurementWizardScreen extends GetView<MeasurementWizardController> {
  const MeasurementWizardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.wizardTitle.tr,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: MeasurementDashboardMatrix(
          valueControllers: controller.matrixControllers,
          focusNodes: controller.matrixFocusNodes,
          notesController: controller.notesController,
          notesFocusNode: controller.notesFocusNode,
        ),
      ),
      bottomNavigationBar: _buildBottomTray(),
    );
  }

  Widget _buildBottomTray() {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceVariant,
        border: Border(top: BorderSide(color: AppColors.border, width: 1.0)),
      ),
      child: ElevatedButton(
        onPressed: controller.saveMeasurements,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.bentoRadius),
          ),
        ),
        child: Text(
          S.saveBtn.tr,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
