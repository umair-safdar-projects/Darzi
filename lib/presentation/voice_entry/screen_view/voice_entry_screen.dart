import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/l10n/app_strings.dart';
import 'package:darzis/presentation/voice_entry/controller/voice_entry_controller.dart';

class VoiceEntryScreen extends StatelessWidget {
  const VoiceEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VoiceEntryController>();
    return WillPopScope(
      onWillPop: controller.onWillPop,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textMain),
            onPressed: () async {
              if (await controller.onWillPop()) {
                Get.back();
              }
            },
          ),
        title: Text(
          S.voiceOrderTitle.tr,
          style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        switch (controller.mode.value) {
          case VoiceMode.recording:
            return _RecordingView(controller: controller);
          case VoiceMode.processing:
              return const _ProcessingView();
            case VoiceMode.review:
              return _ReviewView(controller: controller);
            case VoiceMode.idle:
            default:
              return _IdleView(controller: controller);
          }
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// IDLE VIEW — Instructions + Hold button
// ─────────────────────────────────────────────────────────────────────────────
class _IdleView extends StatelessWidget {
  final VoiceEntryController controller;
  const _IdleView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.accentGold.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.tips_and_updates_rounded,
                              color: AppColors.accentGold, size: 32),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          S.voiceIdleHeadline.tr,
                          style: TextStyle(
                            color: AppColors.textMain,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          S.voiceIdleSub.tr,
                          style: TextStyle(
                            color: AppColors.textMuted.withValues(alpha: 0.9),
                            fontSize: 13,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Example commands
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      S.voiceExamplesLabel.tr,
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.6),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...controller.exampleCommands.map((cmd) => _ExampleCard(text: cmd)),
                  const SizedBox(height: 20),
                  // What gets extracted
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.voiceAppWillHear.tr, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _FeatureChip(icon: Icons.person_outline, label: S.voiceChipName.tr),
                            _FeatureChip(icon: Icons.phone_outlined, label: S.voiceChipPhone.tr),
                            _FeatureChip(icon: Icons.checkroom_outlined, label: S.voiceChipSuit.tr),
                            _FeatureChip(icon: Icons.format_list_numbered, label: S.voiceChipCount.tr),
                            _FeatureChip(icon: Icons.payments_outlined, label: S.voiceChipAdvance.tr),
                            _FeatureChip(icon: Icons.calendar_today_outlined, label: S.voiceChipDelivery.tr),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          // Hold-to-record button
          _HoldToRecordButton(onHold: () {
            HapticFeedback.heavyImpact();
            controller.startRecording();
          }),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final String text;
  const _ExampleCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.accentGold.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded, color: AppColors.accentGold, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text.replaceAll('"', ''),
              style: const TextStyle(color: AppColors.textMain, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _HoldToRecordButton extends StatefulWidget {
  final VoidCallback onHold;
  const _HoldToRecordButton({required this.onHold});

  @override
  State<_HoldToRecordButton> createState() => _HoldToRecordButtonState();
}

class _HoldToRecordButtonState extends State<_HoldToRecordButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _scale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
        CurvedAnimation(parent: _anim, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        _anim.forward();
        widget.onHold();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        _anim.reverse();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        _anim.reverse();
      },
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.mic_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Text(
                  S.voiceTapSpeak.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// RECORDING VIEW — Live transcript + animated mic
// ─────────────────────────────────────────────────────────────────────────────
class _RecordingView extends StatelessWidget {
  final VoiceEntryController controller;
  const _RecordingView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _PulsingMic(),
                    const SizedBox(height: 32),
                    Text(
                      S.voiceListening.tr,
                      style: TextStyle(
                        color: AppColors.textMain,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Live transcript bubble
                    Obx(() {
                      final text = controller.liveTranscript.value;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 80),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          text.isEmpty ? S.voiceListeningPlaceholder.tr : text,
                          style: TextStyle(
                            color: text.isEmpty ? AppColors.textMuted : AppColors.textMain,
                            fontSize: 15,
                            height: 1.5,
                            fontStyle: text.isEmpty ? FontStyle.italic : FontStyle.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    Text(
                      S.voicePauseHint.tr,
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Stop button
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.heavyImpact();
                controller.stopRecording();
              },
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.5), width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.stop_rounded, color: Colors.red, size: 26),
                    const SizedBox(width: 10),
                    Text(S.voiceDoneProcess.tr,
                        style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w700,
                            fontSize: 16)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingMic extends StatefulWidget {
  const _PulsingMic();

  @override
  State<_PulsingMic> createState() => _PulsingMicState();
}

class _PulsingMicState extends State<_PulsingMic>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final scale = 1.0 + _anim.value * 0.15;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring
            Transform.scale(
              scale: scale * 1.4,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withValues(alpha: 0.08 * _anim.value),
                ),
              ),
            ),
            // Middle ring
            Transform.scale(
              scale: scale * 1.2,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.withValues(alpha: 0.12 * _anim.value),
                ),
              ),
            ),
            // Core button
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red,
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 52),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROCESSING VIEW — Loading indicator
// ─────────────────────────────────────────────────────────────────────────────
class _ProcessingView extends StatelessWidget {
  const _ProcessingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.accentGold),
          const SizedBox(height: 24),
          Text(
            S.voiceProcessing.tr,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.voiceProcessingSub.tr,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REVIEW VIEW — Editable confirmation card
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewView extends StatelessWidget {
  final VoiceEntryController controller;
  const _ReviewView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            // Transcript summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentGold.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.record_voice_over_rounded,
                      color: AppColors.accentGold, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '"${controller.liveTranscript.value}"',
                      style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Status banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: AppColors.success, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.voiceReviewBanner.tr,
                      style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Customer section
            _SectionCard(
              title: S.voiceSectionCustomer.tr,
              icon: Icons.person_outline,
              children: [
                _EditField(
                  label: S.voiceLabelName.tr,
                  controller: controller.nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return S.voiceNameRequired.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _EditField(
                  label: S.voiceLabelPhone.tr,
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.trim().length < 10) {
                      return S.voicePhoneInvalid.tr;
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            _SectionCard(
              title: S.voiceSectionOrder.tr,
              icon: Icons.checkroom_outlined,
              children: [
                _DropdownField(
                  label: S.suitType.tr,
                  value: controller.selectedSuitType,
                  options: const ['Shalwar Kameez', 'Pant Shirt', 'Sherwani', 'Coat Suit'],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _EditField(
                        label: S.voiceLabelCount.tr,
                        controller: controller.suitCountController,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || int.tryParse(value) == null || int.parse(value) < 1) {
                            return S.voiceMinOne.tr;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EditField(
                        label: S.voiceLabelTotal.tr,
                        controller: controller.totalController,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || double.tryParse(value) == null || double.parse(value) < 0) {
                            return S.voiceValidAmount.tr;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _EditField(
                  label: S.voiceLabelAdvance.tr,
                  controller: controller.advanceController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || double.tryParse(value) == null || double.parse(value) < 0) {
                      return S.voiceValidAmount.tr;
                    }
                    final totalVal = double.tryParse(controller.totalController.text) ?? 0;
                    final advVal = double.tryParse(value) ?? 0;
                    if (advVal > totalVal) {
                      return S.voiceAdvanceTooHigh.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _DeliveryDateField(controller: controller),
              ],
            ),
            const SizedBox(height: 28),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.retryRecording,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(S.voiceRetry.tr),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Obx(() => ElevatedButton.icon(
                    onPressed:
                        controller.isSaving.value ? null : controller.saveOrder,
                    icon: controller.isSaving.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.check_rounded, color: Colors.white),
                    label: Text(
                      controller.isSaving.value ? S.voiceSaving.tr : S.voiceSaveOrderBtn.tr,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  )),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: AppColors.accentGold),
            const SizedBox(width: 7),
            Text(title,
                style: const TextStyle(
                    color: AppColors.textMain,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
          ]),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _EditField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: AppColors.textMain, fontSize: 15),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.accentGold, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final RxString value;
  final List<String> options;
  const _DropdownField({required this.label, required this.value, required this.options});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Obx(() => DropdownButtonFormField<String>(
          value: value.value,
          items: options
              .map((o) => DropdownMenuItem(
                  value: o,
                  child: Text(o,
                      style: const TextStyle(
                          color: AppColors.textMain, fontSize: 15))))
              .toList(),
          onChanged: (v) { if (v != null) value.value = v; },
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
          dropdownColor: AppColors.surface,
        )),
      ],
    );
  }
}

class _DeliveryDateField extends StatelessWidget {
  final VoiceEntryController controller;
  const _DeliveryDateField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.deliveryDate.tr,
            style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Obx(() => InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate:
                  controller.deliveryDate.value ?? DateTime.now().add(const Duration(days: 7)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              builder: (ctx, child) => Theme(
                data: ThemeData.light().copyWith(
                  colorScheme: const ColorScheme.light(
                      primary: AppColors.primary,
                      onPrimary: Colors.white,
                      surface: AppColors.surface,
                      onSurface: AppColors.textPrimary),
                ),
                child: child!,
              ),
            );
            if (picked != null) controller.deliveryDate.value = picked;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: AppColors.accentGold),
                const SizedBox(width: 10),
                Text(
                  controller.formatDeliveryDate(controller.deliveryDate.value),
                  style: TextStyle(
                    color: controller.deliveryDate.value == null
                        ? AppColors.textMuted
                        : AppColors.textMain,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }
}
