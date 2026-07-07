import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/measurement_wizard_controller.dart';
import 'widgets/measurement_dashboard_matrix.dart';
import 'widgets/asset_camera_preview.dart';

class MeasurementWizardScreen extends GetView<MeasurementWizardController> {
  const MeasurementWizardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.wizardTitle.tr,
            style: const TextStyle(color: AppColors.textPrimary)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          children: [
            _buildProgressBar(),
            Expanded(
              child: Obx(() {
                if (controller.currentStep.value == 0) {
                  return _buildMeasurementsStep();
                }
                return _buildAttachmentsStep();
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomTray(),
    );
  }

  Widget _buildProgressBar() {
    return Obx(() {
      final step = controller.currentStep.value;
      return Row(
        children: [
          _buildStepIndicator(S.stepSizes.tr, step >= 0),
          _buildDivider(),
          _buildStepIndicator(S.stepPhotos.tr, step >= 1),
        ],
      );
    });
  }

  Widget _buildStepIndicator(String text, bool isActive) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Icon(Icons.arrow_right_alt, color: AppColors.textSecondary),
    );
  }

  Widget _buildMeasurementsStep() {
    return MeasurementDashboardMatrix(
      valueControllers: controller.matrixControllers,
      focusNodes: controller.matrixFocusNodes,
      notesController: controller.notesController,
      notesFocusNode: controller.notesFocusNode,
    );
  }

  Widget _buildAttachmentsStep() {
    return ListView(
      children: [
        Text(
          S.stepPhotos.tr,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 12),
        Obx(() => AssetCameraPreview(
              title: S.fabricPhoto.tr,
              imagePath: controller.fabricImagePath.value,
              onCapture: controller.captureFabricPhoto,
              onClear: controller.clearFabricPhoto,
            )),
        const SizedBox(height: 16),
        Obx(() => AssetCameraPreview(
              title: S.designPhoto.tr,
              imagePath: controller.designImagePath.value,
              onCapture: controller.captureDesignPhoto,
              onClear: controller.clearDesignPhoto,
            )),
      ],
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
      child: Obx(() {
        final onLastStep = controller.currentStep.value == 1;

        return Row(
          children: [
            if (controller.currentStep.value > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: controller.previousStep,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.primary, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                  ),
                  child: Text(S.backBtn.tr,
                      style: const TextStyle(color: AppColors.primary)),
                ),
              ),
            if (controller.currentStep.value > 0) const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: onLastStep ? controller.saveMeasurements : controller.nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
                child: Text(
                  onLastStep ? S.saveBtn.tr : S.nextBtn.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
