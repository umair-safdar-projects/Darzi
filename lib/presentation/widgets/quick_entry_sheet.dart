import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:darzis/core/theme/app_colors.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/notification_service.dart';
import 'package:darzis/data/services/home_widget_service.dart';
import 'package:darzis/data/services/image_compression_service.dart';
import 'package:darzis/presentation/widgets/order_reference_photos_section.dart';
import 'package:image_picker/image_picker.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/presentation/dashboard/controller/dashboard_controller.dart' as darzis_dashboard;

import 'package:darzis/l10n/app_strings.dart';

// Helper to get responsive sizes based on screen width
double _responsiveSize(BuildContext context, double small, double medium, double large) {
  final width = MediaQuery.of(context).size.width;
  if (width < 360) return small;
  if (width < 600) return medium;
  return large;
}

class QuickEntrySheet extends StatefulWidget {
  final OrderModel? clonedOrder;
  const QuickEntrySheet({super.key, this.clonedOrder});

  @override
  State<QuickEntrySheet> createState() => _QuickEntrySheetState();
}

class _QuickEntrySheetState extends State<QuickEntrySheet> {
  final _storage = Get.find<LocalStorageService>();
  final _compressionService = ImageCompressionService();
  final _picker = ImagePicker();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _advanceCtrl = TextEditingController();

  String _suitType = 'Shalwar Kameez';
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));
  bool _isSaving = false;
  final _formKey = GlobalKey<FormState>();
  final List<String> _photoPaths = [];

  final _suitTypes = ['Shalwar Kameez', 'Pant Shirt', 'Sherwani', 'Coat Suit'];

  @override
  void initState() {
    super.initState();
    final settings = _storage.shopSettings;

    if (widget.clonedOrder != null) {
      final order = widget.clonedOrder!;
      _suitType = order.suitType ?? 'Shalwar Kameez';
      _priceCtrl.text = order.totalAmount.toStringAsFixed(0);
      _advanceCtrl.text = '0'; // default advance to 0 on clone

      final existingCustomer = _storage.customersBox.values
          .where((c) => c.id == order.customerId)
          .cast<CustomerModel?>()
          .firstWhere((_) => true, orElse: () => null);
      if (existingCustomer != null) {
        _nameCtrl.text = existingCustomer.name;
        _phoneCtrl.text = existingCustomer.phone;
      }
    } else {
      _priceCtrl.text = settings.defaultKameezPrice.toStringAsFixed(0);
      _advanceCtrl.text = '0';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _priceCtrl.dispose();
    _advanceCtrl.dispose();
    super.dispose();
  }

  void _onSuitTypeChanged(String type) {
    final settings = _storage.shopSettings;
    setState(() {
      _suitType = type;
      switch (type) {
        case 'Pant Shirt':
          _priceCtrl.text = settings.defaultPantShirtPrice.toStringAsFixed(0);
          break;
        case 'Sherwani':
          _priceCtrl.text = settings.defaultSherwaniPrice.toStringAsFixed(0);
          break;
        case 'Coat Suit':
          _priceCtrl.text = settings.defaultCoatSuitPrice.toStringAsFixed(0);
          break;
        default:
          _priceCtrl.text = settings.defaultKameezPrice.toStringAsFixed(0);
      }
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final photo = await _picker.pickImage(source: source);
    if (photo == null) return;
    final path = await _compressionService.compressAndSaveImage(photo);
    if (path == null) return;
    setState(() => _photoPaths.add(path));
  }

  Future<void> _removePhoto(int index) async {
    setState(() => _photoPaths.removeAt(index));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    HapticFeedback.heavyImpact();

    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();

    // 1. Create or find customer
    final formattedPhone = PhoneUtils.formatPakistaniNumber(_phoneCtrl.text.trim());
    final existingCustomer = _storage.customersBox.values
        .where((c) => PhoneUtils.formatPakistaniNumber(c.phone.trim()) == formattedPhone && formattedPhone.isNotEmpty)
        .cast<CustomerModel?>()
        .firstWhere((_) => true, orElse: () => null);

    final String customerId;
    if (existingCustomer != null) {
      customerId = existingCustomer.id;
    } else {
      final customer = CustomerModel()
        ..id = id
        ..name = _nameCtrl.text.trim()
        ..phone = formattedPhone
        ..createdAt = now
        ..isSynced = false;
      _storage.customersBox.put(id, customer);
      customerId = id;
    }

    // 2. Create order
    final total = double.tryParse(_priceCtrl.text) ?? 0.0;
    final advance = double.tryParse(_advanceCtrl.text) ?? 0.0;
    final orderCount = _storage.ordersBox.length;

    final order = OrderModel()
      ..id = id
      ..orderNumber = 'ORD-${(orderCount + 1).toString().padLeft(4, '0')}'
      ..customerId = customerId
      ..status = 'Cutting'
      ..bookingDate = now
      ..totalAmount = total
      ..advancePaid = advance
      ..suitType = _suitType
      ..deliveryDate = _deliveryDate
      ..photoPaths = _photoPaths.isEmpty ? null : List<String>.from(_photoPaths)
      ..isSynced = false;
    _storage.ordersBox.add(order);

    if (Get.isRegistered<DigitalRegisterController>()) {
      Get.find<DigitalRegisterController>().fetchLocalOrders();
    }
    if (Get.isRegistered<darzis_dashboard.DashboardController>()) {
      Get.find<darzis_dashboard.DashboardController>().refreshAll();
    }
    CustomerListController.refreshIfRegistered();
    NotificationService.onOrdersChanged();
    HomeWidgetService.syncFromStorage();

    Get.back();
    AppNotifier.success(
      S.orderSaved.tr,
      '${_nameCtrl.text.trim()} • ${order.orderNumber}',
      const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: _responsiveSize(context, 18, 24, 30),
        right: _responsiveSize(context, 18, 24, 30),
        top: _responsiveSize(context, 12, 16, 20),
        bottom: _responsiveSize(context, 20, 24, 30),
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle
            Center(
              child: Container(
                width: _responsiveSize(context, 44, 48, 56),
                height: _responsiveSize(context, 4, 5, 6),
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(_responsiveSize(context, 3, 4, 5)),
                ),
              ),
            ),
            SizedBox(height: _responsiveSize(context, 18, 24, 30)),
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(_responsiveSize(context, 12, 14, 16)),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
                  ),
                  child: Icon(
                    Icons.note_add,
                    color: AppColors.primary,
                    size: _responsiveSize(context, 26, 28, 32),
                  ),
                ),
                SizedBox(width: _responsiveSize(context, 12, 16, 20)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.quickEntryTitle.tr,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: _responsiveSize(context, 18, 22, 24),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: _responsiveSize(context, 3, 4, 6)),
                      Text(
                        S.quickEntrySub.tr,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: _responsiveSize(context, 12, 13, 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: _responsiveSize(context, 24, 28, 32)),
            // Name field
            _buildField(
              context,
              controller: _nameCtrl,
              hint: S.customerName.tr,
              icon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return S.nameRequired.tr;
                }
                return null;
              },
            ),
            SizedBox(height: _responsiveSize(context, 10, 12, 16)),
            _buildField(
              context,
              controller: _phoneCtrl,
              hint: S.phoneNumberLabel.tr,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              maxLength: PhoneUtils.maxPakistaniDigits,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              hideCounter: true,
              validator: (v) => PhoneUtils.validatePakistaniPhone(
                v,
                requiredMessage: S.phoneRequired.tr,
              ),
            ),
            SizedBox(height: _responsiveSize(context, 18, 20, 24)),
            _buildSectionLabel(context, S.suitType.tr),
            SizedBox(height: _responsiveSize(context, 10, 12, 16)),
            Wrap(
              spacing: _responsiveSize(context, 8, 10, 12),
              runSpacing: _responsiveSize(context, 8, 10, 12),
              children: _suitTypes.map((type) {
                final isSelected = _suitType == type;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _onSuitTypeChanged(type);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: _responsiveSize(context, 16, 18, 20),
                      vertical: _responsiveSize(context, 8, 10, 12),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(_responsiveSize(context, 12, 14, 16)),
                      border: isSelected ? null : Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: _responsiveSize(context, 13, 14, 15),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: _responsiveSize(context, 18, 20, 24)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildField(
                    context,
                    controller: _priceCtrl,
                    hint: S.totalAmount.tr,
                    icon: Icons.payments_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Zaroori hai';
                      }
                      if (double.tryParse(v) == null || double.parse(v) < 0) {
                        return 'Sahi raqam likhein';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: _responsiveSize(context, 10, 12, 14)),
                Expanded(
                  child: _buildField(
                    context,
                    controller: _advanceCtrl,
                    hint: S.advancePaid.tr,
                    icon: Icons.account_balance_wallet_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Zaroori hai';
                      }
                      if (double.tryParse(v) == null || double.parse(v) < 0) {
                        return 'Sahi raqam likhein';
                      }
                      final priceVal = double.tryParse(_priceCtrl.text) ?? 0;
                      final advVal = double.tryParse(v) ?? 0;
                      if (advVal > priceVal) {
                        return 'Advance total se zyada hai';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: _responsiveSize(context, 18, 20, 24)),
            _buildSectionLabel(context, S.deliveryDate.tr),
            SizedBox(height: _responsiveSize(context, 10, 12, 16)),
            // Quick delivery buttons
            Wrap(
              spacing: _responsiveSize(context, 8, 10, 12),
              runSpacing: _responsiveSize(context, 8, 10, 12),
              children: [
                _buildQuickDeliveryButton(context, '1 Week', 7),
                _buildQuickDeliveryButton(context, '2 Weeks', 14),
                _buildQuickDeliveryButton(context, '1 Month', 30),
              ],
            ),
            SizedBox(height: _responsiveSize(context, 10, 12, 16)),
            // Manual date picker
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _deliveryDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  builder: (ctx, child) => Theme(
                    data: ThemeData.light().copyWith(
                      colorScheme: const ColorScheme.light(primary: AppColors.primary),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) setState(() => _deliveryDate = picked);
              },
              borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: _responsiveSize(context, 16, 18, 20),
                  vertical: _responsiveSize(context, 14, 16, 18),
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: AppColors.textSecondary,
                      size: _responsiveSize(context, 18, 20, 22),
                    ),
                    SizedBox(width: _responsiveSize(context, 10, 12, 14)),
                    Expanded(
                      child: Text(
                        '${_deliveryDate.day}/${_deliveryDate.month}/${_deliveryDate.year}',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: _responsiveSize(context, 14, 15, 16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _buildDeadlineBadge(context, _deliveryDate),
                  ],
                ),
              ),
            ),
            SizedBox(height: _responsiveSize(context, 20, 24, 28)),
            OrderReferencePhotosSection(
              photoPaths: _photoPaths,
              onPickPhoto: _pickPhoto,
              onRemovePhoto: _removePhoto,
            ),
            SizedBox(height: _responsiveSize(context, 28, 32, 36)),
            // Save button
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: Size(double.infinity, _responsiveSize(context, 52, 56, 60)),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_responsiveSize(context, 16, 18, 20)),
                ),
              ),
              child: _isSaving
                  ? SizedBox(
                      width: _responsiveSize(context, 20, 24, 28),
                      height: _responsiveSize(context, 20, 24, 28),
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Text(
                      S.saveOrder.tr,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: _responsiveSize(context, 15, 16, 17),
                        letterSpacing: 0.8,
                      ),
                    ),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: _responsiveSize(context, 11, 12, 14),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildQuickDeliveryButton(BuildContext context, String label, int days) {
    final targetDate = DateTime.now().add(Duration(days: days));
    final isSelected = _deliveryDate.day == targetDate.day &&
        _deliveryDate.month == targetDate.month &&
        _deliveryDate.year == targetDate.year;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _deliveryDate = DateTime.now().add(Duration(days: days));
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: _responsiveSize(context, 16, 18, 20),
          vertical: _responsiveSize(context, 8, 10, 12),
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(_responsiveSize(context, 12, 14, 16)),
          border: isSelected ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: _responsiveSize(context, 13, 14, 15),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    BuildContext context, {
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    bool hideCounter = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: _responsiveSize(context, 14, 15, 16),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textTertiary),
        counterText: hideCounter ? '' : null,
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: Icon(
          icon,
          color: AppColors.textSecondary,
          size: _responsiveSize(context, 18, 20, 22),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: _responsiveSize(context, 16, 18, 20),
          vertical: _responsiveSize(context, 14, 16, 18),
        ),
        errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
          borderSide: BorderSide(color: AppColors.primary, width: _responsiveSize(context, 1.2, 1.5, 2)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
          borderSide: const BorderSide(color: Colors.red, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_responsiveSize(context, 14, 16, 18)),
          borderSide: const BorderSide(color: Colors.red, width: 1.8),
        ),
      ),
    );
  }
}

Widget _buildDeadlineBadge(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final diff = date.difference(now).inDays;

  Color color;
  String label;

  if (diff < 0) {
    color = AppColors.danger;
    label = '${diff.abs()}d Late';
  } else if (diff <= 2) {
    color = AppColors.danger;
    label = '$diff Left 🔴';
  } else if (diff <= 5) {
    color = AppColors.warning;
    label = '$diff Left 🟡';
  } else {
    color = AppColors.success;
    label = '$diff Left 🟢';
  }

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: _responsiveSize(context, 8, 10, 12),
      vertical: _responsiveSize(context, 5, 6, 8),
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(_responsiveSize(context, 10, 12, 14)),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.w700,
        fontSize: _responsiveSize(context, 11, 12, 13),
      ),
    ),
  );
}
