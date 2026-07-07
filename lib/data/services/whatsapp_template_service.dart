import 'package:url_launcher/url_launcher.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:get/get.dart';

enum WhatsAppTemplateType {
  booking,
  ready,
  overdue,
  payment,
  delivery,
}

/// Generates pre-written Urdu/English WhatsApp message templates
/// for common order lifecycle events. Order details are always appended
/// automatically — shop owners can only edit the greeting/closing message.
class WhatsAppTemplateService {
  static const customPlaceholders = [
    '[CustomerName]',
    '[SuitType]',
    '[ShopName]',
  ];

  static const orderDetailPlaceholders = [
    '[OrderNumber]',
    '[DeliveryDate]',
    '[TotalAmount]',
    '[Advance]',
    '[Balance]',
  ];

  static const String _defaultBookingMessage =
      'Assalam o Alaikum [CustomerName] Sahab! 🙏\n\n'
      'Aapka order register ho gaya. JazakAllah!\n\n'
      'Koi sawaal ho toh zaroor batain. 😊\n'
      '— [ShopName]';

  static const String _defaultReadyMessage =
      'Assalam o Alaikum [CustomerName] Sahab! 🌟\n\n'
      'Khush khabri! Aapka *[SuitType]* tayyar ho gaya hai.\n\n'
      'Aaj ya kal collect kar lein. Bahut intezaar raha aapka! 🙏\n'
      '— [ShopName]';

  static const String _defaultOverdueMessage =
      'Assalam o Alaikum [CustomerName] Sahab! 🙏\n\n'
      'Jab fursaat mile, collect kar lain. Hum intezaar kar rahein hain. 😊\n'
      '— [ShopName]';

  static const String _defaultPaymentMessage =
      'Assalam o Alaikum [CustomerName] Sahab! 🤝\n\n'
      'Aapki suvidha anusar payment karwa dein. Shukriya! 🙏\n'
      '— [ShopName]';

  static const String _defaultDeliveryMessage =
      'Assalam o Alaikum [CustomerName] Sahab! ⭐\n\n'
      'Jab bhi aayein, hum haazirhain! 🙏\n'
      '— [ShopName]';

  static const String _bookingOrderDetails =
      '📋 *Order Details:*\n'
      '▸ Order No: *[OrderNumber]*\n'
      '▸ Suit: *[SuitType]*\n'
      '▸ Delivery: *[DeliveryDate]*\n\n'
      '💰 *Payment:*\n'
      '▸ Kul Rakam: Rs. [TotalAmount]\n'
      '▸ Advance: Rs. [Advance]\n'
      '▸ Baki: *Rs. [Balance]*';

  static const String _readyOrderDetails =
      '✅ Order: *[OrderNumber]*\n'
      '💳 Baki Rakam: *Rs. [Balance]*';

  static const String _overdueOrderDetails =
      'Aapka suit *[OrderNumber]* kaafi dino se ready pada hai.\n\n'
      '💳 Baki Rakam: *Rs. [Balance]*';

  static const String _paymentOrderDetails =
      'Order *[OrderNumber]* ka thoda hisaab baaki hai:\n\n'
      '💰 Baki Rakam: *Rs. [Balance]*';

  static const String _deliveryOrderDetails =
      'Aapke *[SuitType]* (Order *[OrderNumber]*) ki delivery aaj ki thi.';

  static String orderDetailsBlock(WhatsAppTemplateType type) {
    switch (type) {
      case WhatsAppTemplateType.booking:
        return _bookingOrderDetails;
      case WhatsAppTemplateType.ready:
        return _readyOrderDetails;
      case WhatsAppTemplateType.overdue:
        return _overdueOrderDetails;
      case WhatsAppTemplateType.payment:
        return _paymentOrderDetails;
      case WhatsAppTemplateType.delivery:
        return _deliveryOrderDetails;
    }
  }

  static String defaultCustomMessage(WhatsAppTemplateType type) {
    switch (type) {
      case WhatsAppTemplateType.booking:
        return _defaultBookingMessage;
      case WhatsAppTemplateType.ready:
        return _defaultReadyMessage;
      case WhatsAppTemplateType.overdue:
        return _defaultOverdueMessage;
      case WhatsAppTemplateType.payment:
        return _defaultPaymentMessage;
      case WhatsAppTemplateType.delivery:
        return _defaultDeliveryMessage;
    }
  }

  static String composeMessage(
    WhatsAppTemplateType type,
    String customMessage, {
    required String customerName,
    required String orderNumber,
    required String suitType,
    required double totalAmount,
    required double advance,
    required double balance,
    required DateTime? deliveryDate,
  }) {
    final trimmed = customMessage.trim();
    final block = orderDetailsBlock(type);
    final fullMessage = trimmed.isEmpty ? block : '$trimmed\n\n$block';
    return _parseTemplate(
      fullMessage,
      customerName: customerName,
      orderNumber: orderNumber,
      suitType: suitType,
      totalAmount: totalAmount,
      advance: advance,
      balance: balance,
      deliveryDate: deliveryDate,
    );
  }

  /// Converts older full templates (with order details inside) to custom-only text.
  static String migrateToCustomMessage(String saved, WhatsAppTemplateType type) {
    final trimmed = saved.trim();
    if (trimmed.isEmpty) return defaultCustomMessage(type);

    final hasOrderDetails = orderDetailPlaceholders.any(trimmed.contains);
    if (!hasOrderDetails) return trimmed;

    var result = trimmed;
    for (final line in orderDetailsBlock(type).split('\n')) {
      result = result.replaceAll(line, '');
    }

    result = result
        .replaceAll(_legacyFullTemplate(type), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    return result.isEmpty ? defaultCustomMessage(type) : result;
  }

  static String sanitizeCustomMessage(String message) {
    var result = message;
    for (final placeholder in orderDetailPlaceholders) {
      result = result.replaceAll(placeholder, '');
    }
    return result.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  static String? validateCustomMessage(String message) {
    for (final placeholder in orderDetailPlaceholders) {
      if (message.contains(placeholder)) {
        return 'Order details like $placeholder are added automatically and cannot be edited manually.';
      }
    }
    return null;
  }

  static String _legacyFullTemplate(WhatsAppTemplateType type) {
    switch (type) {
      case WhatsAppTemplateType.booking:
        return 'Assalam o Alaikum [CustomerName] Sahab! 🙏\n\n'
            'Aapka order register ho gaya. JazakAllah!\n\n'
            '$_bookingOrderDetails\n\n'
            'Koi sawaal ho toh zaroor batain. 😊\n'
            '— [ShopName]';
      case WhatsAppTemplateType.ready:
        return 'Assalam o Alaikum [CustomerName] Sahab! 🌟\n\n'
            'Khush khabri! Aapka *[SuitType]* tayyar ho gaya hai.\n\n'
            '$_readyOrderDetails\n\n'
            'Aaj ya kal collect kar lein. Bahut intezaar raha aapka! 🙏\n'
            '— [ShopName]';
      case WhatsAppTemplateType.overdue:
        return 'Assalam o Alaikum [CustomerName] Sahab! 🙏\n\n'
            '$_overdueOrderDetails\n\n'
            'Jab fursaat mile, collect kar lain. Hum intezaar kar rahein hain. 😊\n'
            '— [ShopName]';
      case WhatsAppTemplateType.payment:
        return 'Assalam o Alaikum [CustomerName] Sahab! 🤝\n\n'
            '$_paymentOrderDetails\n\n'
            'Aapki suvidha anusar payment karwa dein. Shukriya! 🙏\n'
            '— [ShopName]';
      case WhatsAppTemplateType.delivery:
        return 'Assalam o Alaikum [CustomerName] Sahab! ⭐\n\n'
            '$_deliveryOrderDetails\n\n'
            'Jab bhi aayein, hum haazirhain! 🙏\n'
            '— [ShopName]';
    }
  }

  static String _parseTemplate(
    String template, {
    required String customerName,
    required String orderNumber,
    required String suitType,
    required double totalAmount,
    required double advance,
    required double balance,
    required DateTime? deliveryDate,
  }) {
    final storage = Get.find<LocalStorageService>();
    final shopName = storage.shopSettings.shopName;

    String dateStr = '';
    if (deliveryDate != null) {
      final day = deliveryDate.day;
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      dateStr = '$day ${months[deliveryDate.month - 1]} ${deliveryDate.year}';
    }

    String result = template
        .replaceAll('[CustomerName]', customerName)
        .replaceAll('[OrderNumber]', orderNumber)
        .replaceAll('[SuitType]', suitType)
        .replaceAll('[DeliveryDate]', dateStr)
        .replaceAll('[TotalAmount]', totalAmount.toStringAsFixed(0))
        .replaceAll('[Advance]', advance.toStringAsFixed(0))
        .replaceAll('[Balance]', balance.toStringAsFixed(0))
        .replaceAll('[ShopName]', shopName);

    if (balance <= 0) {
      result = result.replaceAll(RegExp(r'.*Rs\. 0.*\n?'), '');
    }

    return result;
  }

  static String _savedCustomMessage(String saved, WhatsAppTemplateType type) {
    final source = saved.trim().isNotEmpty ? saved : defaultCustomMessage(type);
    return migrateToCustomMessage(source, type);
  }

  static String bookingConfirmed({
    required String customerName,
    required String orderNumber,
    required String suitType,
    required DateTime deliveryDate,
    required double totalAmount,
    required double advance,
  }) {
    final storage = Get.find<LocalStorageService>();
    final message = _savedCustomMessage(storage.shopSettings.bookingTemplate, WhatsAppTemplateType.booking);

    return composeMessage(
      WhatsAppTemplateType.booking,
      message,
      customerName: customerName,
      orderNumber: orderNumber,
      suitType: suitType,
      totalAmount: totalAmount,
      advance: advance,
      balance: totalAmount - advance,
      deliveryDate: deliveryDate,
    );
  }

  static String readyForPickup({
    required String customerName,
    required String orderNumber,
    required String suitType,
    required double balance,
  }) {
    final storage = Get.find<LocalStorageService>();
    final message = _savedCustomMessage(storage.shopSettings.readyTemplate, WhatsAppTemplateType.ready);

    return composeMessage(
      WhatsAppTemplateType.ready,
      message,
      customerName: customerName,
      orderNumber: orderNumber,
      suitType: suitType,
      totalAmount: 0,
      advance: 0,
      balance: balance,
      deliveryDate: null,
    );
  }

  static String overdueFollowUp({
    required String customerName,
    required String orderNumber,
    required double balance,
  }) {
    final storage = Get.find<LocalStorageService>();
    final message = _savedCustomMessage(storage.shopSettings.overdueTemplate, WhatsAppTemplateType.overdue);

    return composeMessage(
      WhatsAppTemplateType.overdue,
      message,
      customerName: customerName,
      orderNumber: orderNumber,
      suitType: '',
      totalAmount: 0,
      advance: 0,
      balance: balance,
      deliveryDate: null,
    );
  }

  static String paymentReminder({
    required String customerName,
    required String orderNumber,
    required double balance,
  }) {
    final storage = Get.find<LocalStorageService>();
    final message = _savedCustomMessage(storage.shopSettings.paymentTemplate, WhatsAppTemplateType.payment);

    return composeMessage(
      WhatsAppTemplateType.payment,
      message,
      customerName: customerName,
      orderNumber: orderNumber,
      suitType: '',
      totalAmount: 0,
      advance: 0,
      balance: balance,
      deliveryDate: null,
    );
  }

  static String deliveryToday({
    required String customerName,
    required String orderNumber,
    required String suitType,
  }) {
    final storage = Get.find<LocalStorageService>();
    final message = _savedCustomMessage(storage.shopSettings.deliveryTemplate, WhatsAppTemplateType.delivery);

    return composeMessage(
      WhatsAppTemplateType.delivery,
      message,
      customerName: customerName,
      orderNumber: orderNumber,
      suitType: suitType,
      totalAmount: 0,
      advance: 0,
      balance: 0,
      deliveryDate: null,
    );
  }

  static Future<void> launch(String phone, String message) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.isEmpty) {
      await launchSharePicker(message);
      return;
    }
    String formattedPhone = cleanPhone;
    if (!formattedPhone.startsWith('92') && !formattedPhone.startsWith('+92')) {
      if (formattedPhone.startsWith('0') && formattedPhone.length >= 10) {
        formattedPhone = '92${formattedPhone.substring(1)}';
      } else if (formattedPhone.length >= 10) {
        formattedPhone = '92$formattedPhone';
      }
    } else if (formattedPhone.startsWith('+92')) {
      formattedPhone = '92${formattedPhone.substring(3)}';
    }

    final encoded = Uri.encodeComponent(message);
    final webUrl = 'https://wa.me/$formattedPhone?text=$encoded';
    final uri = Uri.parse(webUrl);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  /// Opens WhatsApp so the tailor can pick a worker contact (no phone required).
  static Future<void> launchSharePicker(String message) async {
    final encoded = Uri.encodeComponent(message);
    final uris = [
      Uri.parse('whatsapp://send?text=$encoded'),
      Uri.parse('https://wa.me/?text=$encoded'),
    ];

    for (final uri in uris) {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}
    }
  }

  static String smartTemplateForOrder({
    required OrderModel order,
    required String customerName,
  }) {
    switch (order.status.toLowerCase()) {
      case 'ready':
        return readyForPickup(
          customerName: customerName,
          orderNumber: order.orderNumber,
          suitType: order.suitType ?? 'Shalwar Kameez',
          balance: order.balanceDue,
        );
      case 'overdue':
        return overdueFollowUp(
          customerName: customerName,
          orderNumber: order.orderNumber,
          balance: order.balanceDue,
        );
      default:
        return paymentReminder(
          customerName: customerName,
          orderNumber: order.orderNumber,
          balance: order.balanceDue,
        );
    }
  }

  // Backward-compatible getters used by the settings screen.
  static String get defaultBooking => defaultCustomMessage(WhatsAppTemplateType.booking);
  static String get defaultReady => defaultCustomMessage(WhatsAppTemplateType.ready);
  static String get defaultOverdue => defaultCustomMessage(WhatsAppTemplateType.overdue);
  static String get defaultPayment => defaultCustomMessage(WhatsAppTemplateType.payment);
  static String get defaultDelivery => defaultCustomMessage(WhatsAppTemplateType.delivery);
}
