import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/data/services/notification_service.dart';
import 'package:darzis/data/services/home_widget_service.dart';
import 'package:darzis/presentation/digital_register/controller/digital_register_controller.dart';
import 'package:darzis/presentation/dashboard/controller/dashboard_controller.dart';
import 'package:darzis/presentation/customer_list/controller/customer_list_controller.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_notifier.dart';
import '../../../l10n/app_strings.dart';

/// The result of parsing a free-form voice command.
class VoiceOrderDraft {
  String? customerName;
  String? phone;
  String? suitType;
  int suitCount;
  double? totalAmount;
  double? advancePaid;
  DateTime? deliveryDate;

  VoiceOrderDraft({
    this.customerName,
    this.phone,
    this.suitType,
    this.suitCount = 1,
    this.totalAmount,
    this.advancePaid,
    this.deliveryDate,
  });
}

enum VoiceMode { idle, recording, processing, review }

class VoiceEntryController extends GetxController {
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  final LocalStorageService _storage = Get.find<LocalStorageService>();

  // ── Reactive State ──────────────────────────────────────────────────────────
  final mode = VoiceMode.idle.obs;
  final liveTranscript = ''.obs;
  final isSaving = false.obs;
  final formKey = GlobalKey<FormState>();

  // Accumulates transcript across auto-restart sessions
  String _fullTranscript = '';
  bool _manualStop = false;

  // ── Parsed Draft ────────────────────────────────────────────────────────────
  final draft = Rxn<VoiceOrderDraft>();

  // ── Review controllers (for manual edits) ──────────────────────────────────
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final totalController = TextEditingController();
  final advanceController = TextEditingController();
  final suitCountController = TextEditingController(text: '1');
  final selectedSuitType = 'Shalwar Kameez'.obs;
  final deliveryDate = Rxn<DateTime>();

  // ── Examples carousel for the idle screen ──────────────────────────────────
  List<String> get exampleCommands => [
    S.voiceExample1.tr,
    S.voiceExample2.tr,
    S.voiceExample4.tr,
  ];

  @override
  void onInit() {
    super.onInit();
    _initTts();
    _initSpeech();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    totalController.dispose();
    advanceController.dispose();
    suitCountController.dispose();
    _flutterTts.stop();
    _speechToText.stop();
    super.onClose();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('ur-PK');
    await _flutterTts.setSpeechRate(0.55);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _initSpeech() async {
    await _speechToText.initialize(
      onStatus: (status) {
        debugPrint('[Voice] STT Status: $status');
        if ((status == 'notListening' || status == 'done') && mode.value == VoiceMode.recording) {
          if (_manualStop) {
            // User explicitly stopped — process what we have
            _onRecordingStopped();
          } else {
            // Engine paused due to silence — restart seamlessly
            _restartListening();
          }
        }
      },
      onError: (error) {
        debugPrint('[Voice] STT Error: $error');
        mode.value = VoiceMode.idle;
      },
    );
  }

  // ── Recording ───────────────────────────────────────────────────────────────

  Future<void> startRecording() async {
    _fullTranscript = '';
    _manualStop = false;
    liveTranscript.value = '';
    draft.value = null;
    mode.value = VoiceMode.recording;

    final available = await _speechToText.initialize();
    if (!available) {
      mode.value = VoiceMode.idle;
      AppNotifier.error(S.voiceErrorTitle.tr, S.voiceErrorSub.tr);
      return;
    }

    _startListeningSession();
  }

  void _startListeningSession() {
    _speechToText.listen(
      onResult: (result) {
        // Merge session result with accumulated transcript
        final sessionText = result.recognizedWords;
        if (sessionText.isNotEmpty) {
          liveTranscript.value = _fullTranscript.isEmpty
              ? sessionText
              : '$_fullTranscript $sessionText';
        }
      },
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 4),
        localeId: 'ur-PK',
        partialResults: true,
      ),
    );
  }

  void _restartListening() {
    if (mode.value != VoiceMode.recording) return;
    // Snapshot the current transcript before restarting
    final current = liveTranscript.value.trim();
    if (current.isNotEmpty) {
      _fullTranscript = current;
    }
    // Short delay then restart
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mode.value == VoiceMode.recording && !_manualStop) {
        _startListeningSession();
      }
    });
  }

  Future<void> stopRecording() async {
    _manualStop = true;
    await _speechToText.stop();
    _onRecordingStopped();
  }

  void _onRecordingStopped() {
    if (mode.value != VoiceMode.recording) return;
    final text = liveTranscript.value.trim();
    if (text.isEmpty) {
      mode.value = VoiceMode.idle;
      return;
    }
    mode.value = VoiceMode.processing;
    _parseAndShowReview(text);
  }

  // ── Parsing ─────────────────────────────────────────────────────────────────

  Future<bool> onWillPop() async {
    if (mode.value == VoiceMode.recording || mode.value == VoiceMode.processing || mode.value == VoiceMode.review) {
      final shouldPop = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(S.voiceUnsavedTitle.tr, style: const TextStyle(color: AppColors.textMain)),
          content: Text(S.voiceUnsavedContent.tr, style: const TextStyle(color: AppColors.textSecondary)),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(S.voiceKeepWorking.tr, style: const TextStyle(color: AppColors.primary)),
            ),
            TextButton(
              onPressed: () {
                _speechToText.stop();
                Get.back(result: true);
              },
              child: Text(S.voiceDiscard.tr, style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      return shouldPop ?? false;
    }
    return true;
  }


  void _parseAndShowReview(String transcript) {
    final parsed = _parseTranscript(transcript.toLowerCase());
    draft.value = parsed;

    // Pre-fill review controllers
    nameController.text = parsed.customerName ?? '';
    phoneController.text = parsed.phone ?? '';
    totalController.text = parsed.totalAmount?.toStringAsFixed(0) ?? '';
    advanceController.text = parsed.advancePaid?.toStringAsFixed(0) ?? '';
    suitCountController.text = parsed.suitCount.toString();
    selectedSuitType.value = parsed.suitType ?? 'Shalwar Kameez';
    deliveryDate.value = parsed.deliveryDate;

    mode.value = VoiceMode.review;
  }

  VoiceOrderDraft _parseTranscript(String text) {
    final d = VoiceOrderDraft();

    // ── Customer Name ─────────────────────────────────────────────────────────
    final nameKaRegex = RegExp(r'^([a-z\s]+?)\s+ka\b');
    final nameKaMatch = nameKaRegex.firstMatch(text);
    if (nameKaMatch != null) {
      d.customerName = _titleCase(nameKaMatch.group(1)!.trim());
    } else {
      final words = text.split(' ');
      if (words.isNotEmpty) {
        final stopWords = {
          'order', 'ka', 'ki', 'ke', 'phone', 'bhai', 'sahib', 'jan',
          'ek', 'do', 'teen', 'char', 'paanch', 'shalwar', 'pant', 'sherwani'
        };
        final nameParts = <String>[];
        for (final w in words.take(3)) {
          if (stopWords.contains(w) || RegExp(r'\d').hasMatch(w)) break;
          nameParts.add(w);
        }
        if (nameParts.isNotEmpty) d.customerName = _titleCase(nameParts.join(' '));
      }
    }

    // ── Phone Number ──────────────────────────────────────────────────────────
    // Convert any spoken Urdu single digits into numbers first
    String textWithNumericPhone = text;
    final digitWords = {
      'sifar': '0', 'zero': '0', 'shunya': '0',
      'ek': '1', 'one': '1',
      'do': '2', 'two': '2',
      'teen': '3', 'tin': '3', 'three': '3',
      'char': '4', 'chaar': '4', 'four': '4',
      'paanch': '5', 'panch': '5', 'five': '5',
      'chhe': '6', 'chhai': '6', 'six': '6',
      'sat': '7', 'saat': '7', 'seven': '7',
      'aath': '8', 'ath': '8', 'eight': '8',
      'nau': '9', 'no': '9', 'nine': '9',
    };
    digitWords.forEach((word, digit) {
      // replace whole words only
      textWithNumericPhone = textWithNumericPhone.replaceAll(RegExp('\\b$word\\b'), digit);
    });
    // Remove spaces between numbers to help regex
    textWithNumericPhone = textWithNumericPhone.replaceAll(RegExp(r'(?<=\d)\s+(?=\d)'), '');

    final phoneRegex = RegExp(r'(\d{10,13})');
    final phoneMatch = phoneRegex.firstMatch(textWithNumericPhone);
    if (phoneMatch != null) {
      d.phone = phoneMatch.group(1)!;
    } else {
      // fallback to old regex on original text just in case
      final fallbackRegex = RegExp(r'(\d[\d\s]{8,12}\d)');
      final fallbackMatch = fallbackRegex.firstMatch(text);
      if (fallbackMatch != null) {
        d.phone = fallbackMatch.group(1)!.replaceAll(' ', '');
      }
    }

    // ── Suit Type ─────────────────────────────────────────────────────────────
    if (text.contains('sherwani')) {
      d.suitType = 'Sherwani';
    } else if (text.contains('coat suit') || text.contains('coat')) {
      d.suitType = 'Coat Suit';
    } else if (text.contains('pant shirt') || text.contains('pant-shirt') ||
        text.contains('pant')) {
      d.suitType = 'Pant Shirt';
    } else {
      d.suitType = 'Shalwar Kameez';
    }

    // ── Suit Count ────────────────────────────────────────────────────────────
    // e.g. "2 shalwar kameez", "teen suit", "ek"
    final countMap = {'ek': 1, 'do': 2, 'teen': 3, 'tin': 3, 'char': 4, 'chaar': 4, 'paanch': 5, 'panch': 5};
    final countRegex = RegExp(r'(\d+)\s*(shalwar|suit|pant|sherwani|coat|jora)');
    final countMatch = countRegex.firstMatch(text);
    if (countMatch != null) {
      d.suitCount = int.tryParse(countMatch.group(1)!) ?? 1;
    } else {
      for (final entry in countMap.entries) {
        if (text.contains(entry.key)) {
          d.suitCount = entry.value;
          break;
        }
      }
    }

    // ── Amounts ───────────────────────────────────────────────────────────────
    d.advancePaid = _extractAmountNearKeyword(text, ['advance', 'peshgi', 'bayana']);
    d.totalAmount = _extractAmountNearKeyword(text, ['total', 'qeemat', 'bill', 'rupay', 'rs', 'rupees']);
    if (d.totalAmount != null && d.totalAmount == d.advancePaid) d.totalAmount = null;

    // ── Delivery Date ─────────────────────────────────────────────────────────
    d.deliveryDate = _extractDeliveryDate(text);

    return d;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // COMPREHENSIVE URDU NUMBER ENGINE
  // Covers: ones, irregular compounds (21-99), tens, hundreds, thousands
  // Handles STT output like "teen sau pachaas" → 350, "do hazar" → 2000
  // ─────────────────────────────────────────────────────────────────────────────

  static const Map<String, int> _ones = {
    'ek': 1, 'do': 2, 'teen': 3, 'tin': 3, 'char': 4, 'chaar': 4,
    'paanch': 5, 'panch': 5, 'chhe': 6, 'chhai': 6,
    'sat': 7, 'saat': 7, 'aath': 8, 'ath': 8, 'nau': 9, 'das': 10,
    'gyarah': 11, 'bara': 12, 'tera': 13, 'choda': 14, 'chaudah': 14,
    'pandrah': 15, 'solah': 16, 'satra': 17, 'attara': 18, 'unnis': 19,
  };

  static const Map<String, int> _tens = {
    'bees': 20, 'bis': 20, 'tees': 30, 'tis': 30,
    'chalis': 40, 'chalees': 40, 'pachaas': 50, 'pachas': 50,
    'saath': 60, 'saathi': 60, 'sattar': 70,
    'assi': 80, 'ashi': 80, 'nabbe': 90, 'nabe': 90,
  };

  static const Map<String, int> _compounds = {
    'ikees': 21, 'ikkees': 21, 'baees': 22, 'baayees': 22, 'teis': 23,
    'chaubees': 24, 'pachees': 25, 'chhabbees': 26, 'sattaees': 27,
    'atthaees': 28, 'untees': 29, 'ikatees': 31, 'battees': 32,
    'taintees': 33, 'chauties': 34, 'paintees': 35, 'chhattees': 36,
    'saintees': 37, 'artees': 38, 'untaalis': 39, 'iktaalis': 41,
    'bayaalis': 42, 'taintaalis': 43, 'chavalis': 44, 'paintaalis': 45,
    'chhiyaalis': 46, 'saintaalis': 47, 'artaalis': 48, 'unchaas': 49,
    'ikyaavan': 51, 'baaavan': 52, 'tirpan': 53, 'chauvan': 54,
    'pachpan': 55, 'chhappan': 56, 'sattavan': 57, 'athavan': 58,
    'unsath': 59, 'iksath': 61, 'basath': 62, 'tirsath': 63,
    'chaunsath': 64, 'painsath': 65, 'chhiyasath': 66, 'sarsath': 67,
    'arsath': 68, 'unattar': 69, 'ikhattar': 71, 'bahattar': 72,
    'tihattar': 73, 'chauhattar': 74, 'pachhattar': 75, 'chhihattar': 76,
    'satahattar': 77, 'atahattar': 78, 'unyasi': 79, 'ikyasi': 81,
    'bayasi': 82, 'tirasi': 83, 'chaurasi': 84, 'pachasi': 85,
    'chhiyasi': 86, 'sattasi': 87, 'athasi': 88, 'navasi': 89,
    'ikyanbe': 91, 'byanbe': 92, 'tiryanbe': 93, 'chauranbe': 94,
    'pachanbe': 95, 'chhiyanbe': 96, 'sattanbe': 97, 'atthanbe': 98,
    'ninanbe': 99,
  };

  static const Map<String, int> _hundreds = {
    'nau sau': 900, 'aath sau': 800, 'ath sau': 800,
    'saat sau': 700, 'sat sau': 700, 'chhe sau': 600, 'chhai sau': 600,
    'paanch sau': 500, 'panch sau': 500, 'char sau': 400, 'chaar sau': 400,
    'teen sau': 300, 'tin sau': 300, 'do sau': 200, 'do so': 200,
    'sau': 100, 'so': 100,
  };

  static const Map<String, int> _thousands = {
    'das hazar': 10000, 'nau hazar': 9000,
    'aath hazar': 8000, 'ath hazar': 8000,
    'saat hazar': 7000, 'sat hazar': 7000,
    'chhe hazar': 6000, 'chhai hazar': 6000,
    'paanch hazar': 5000, 'panch hazar': 5000,
    'char hazar': 4000, 'chaar hazar': 4000,
    'teen hazar': 3000, 'tin hazar': 3000,
    'dhai hazar': 2500,
    'do hazar': 2000,
    'dedh hazar': 1500, 'dairh hazar': 1500,
    'ek hazar': 1000, 'ik hazar': 1000,
  };

  /// Parse a free-form Urdu number phrase → integer.
  /// e.g. "teen sau pachaas" → 350, "do hazar paanch sau" → 2500
  int? _urduPhraseToInt(String phrase) {
    phrase = phrase.trim();
    if (phrase.isEmpty) return null;

    for (final entry in _thousands.entries) {
      if (phrase.contains(entry.key)) {
        final remainder = phrase.replaceFirst(entry.key, '').trim();
        final extra = _urduPhraseToInt(remainder) ?? 0;
        return entry.value + extra;
      }
    }
    for (final entry in _hundreds.entries) {
      if (phrase.contains(entry.key)) {
        final remainder = phrase.replaceFirst(entry.key, '').trim();
        final extra = _urduPhraseToInt(remainder) ?? 0;
        return entry.value + extra;
      }
    }
    for (final entry in _compounds.entries) {
      if (phrase.contains(entry.key)) return entry.value;
    }
    for (final entry in _tens.entries) {
      if (phrase.contains(entry.key)) {
        final remainder = phrase.replaceFirst(entry.key, '').trim();
        return entry.value + (_ones[remainder] ?? 0);
      }
    }
    return _ones[phrase];
  }

  int? _urduWordToInt(String word) => _ones[word.trim()];

  /// Scan ±6 words around each keyword for a number (digit or Urdu phrase).
  double? _extractAmountNearKeyword(String text, List<String> keywords) {
    final words = text.split(RegExp(r'\s+'));
    for (int i = 0; i < words.length; i++) {
      if (!keywords.contains(words[i])) continue;

      final start = (i - 6).clamp(0, words.length);
      final end = (i + 7).clamp(0, words.length);
      final windowWords = words.sublist(start, end);
      final windowText = windowWords.join(' ');

      // 1. Digit first
      final digitMatch = RegExp(r'(\d[\d,]*)').firstMatch(windowText);
      if (digitMatch != null) {
        return double.tryParse(digitMatch.group(1)!.replaceAll(',', ''));
      }
      // 2. Urdu sub-phrase scan (longest match first)
      for (int len = windowWords.length; len >= 1; len--) {
        for (int j = 0; j <= windowWords.length - len; j++) {
          final phrase = windowWords.sublist(j, j + len).join(' ');
          final val = _urduPhraseToInt(phrase);
          if (val != null && val > 0) return val.toDouble();
        }
      }
    }
    return null;
  }

  DateTime? _extractDeliveryDate(String text) {
    final now = DateTime.now();
    if (text.contains('aaj')) return now;
    if (text.contains('kal')) return now.add(const Duration(days: 1));
    if (text.contains('parson')) return now.add(const Duration(days: 2));
    if (text.contains('aglay hafte') || text.contains('agle hafte') ||
        text.contains('aglay week')) return now.add(const Duration(days: 7));
    if (text.contains('do hafte') || text.contains('2 hafte')) return now.add(const Duration(days: 14));
    if (text.contains('teen hafte') || text.contains('3 hafte')) return now.add(const Duration(days: 21));
    if (text.contains('ek mahine') || text.contains('ek mahina') ||
        text.contains('mahine baad')) return now.add(const Duration(days: 30));
    if (text.contains('do mahine')) return now.add(const Duration(days: 60));

    // "15 tarikh", "15 july"
    final dateRegex = RegExp(
        r'(\d{1,2})\s*(?:tarikh|taarikh|jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|'
        r'apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|'
        r'oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)?');
    final dateMatch = dateRegex.firstMatch(text);
    if (dateMatch != null) {
      final day = int.tryParse(dateMatch.group(1)!);
      if (day != null && day >= 1 && day <= 31) {
        var t = DateTime(now.year, now.month, day);
        if (t.isBefore(now)) t = DateTime(now.year, now.month + 1, day);
        return t;
      }
    }

    // Urdu day: "pandrah tarikh" → 15
    final allNums = <String, int>{..._ones, ..._compounds, ..._tens};
    for (final entry in allNums.entries) {
      if (text.contains('${entry.key} tarikh') || text.contains('${entry.key} ko')) {
        final day = entry.value;
        if (day >= 1 && day <= 31) {
          var t = DateTime(now.year, now.month, day);
          if (t.isBefore(now)) t = DateTime(now.year, now.month + 1, day);
          return t;
        }
      }
    }
    return null;
  }

  // Legacy alias kept for compatibility
  double? _urduAmountFromText(String text, List<String> keywords) =>
      _extractAmountNearKeyword(text, keywords);


  // ── Review & Save ───────────────────────────────────────────────────────────

  void retryRecording() {
    liveTranscript.value = '';
    draft.value = null;
    mode.value = VoiceMode.idle;
  }

  void saveOrder() async {
    if (formKey.currentState == null || !formKey.currentState!.validate()) {
      return;
    }

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final totalText = totalController.text.trim();
    final advanceText = advanceController.text.trim();
    final countText = suitCountController.text.trim();
    
    // ── Validations ──
    if (name.isEmpty) {
      AppNotifier.error('Error', 'Customer name is required');
      return;
    }
    if (phone.isNotEmpty && phone.length < 10) {
      AppNotifier.error('Error', 'Please enter a valid phone number');
      return;
    }
    final count = int.tryParse(countText) ?? 1;
    if (count < 1) {
      AppNotifier.error('Error', 'Suit count must be at least 1');
      return;
    }
    final total = double.tryParse(totalText) ?? 0.0;
    final advance = double.tryParse(advanceText) ?? 0.0;
    if (total < 0 || advance < 0) {
      AppNotifier.error('Error', 'Amounts cannot be negative');
      return;
    }
    if (advance > total && total > 0) {
      AppNotifier.error('Error', 'Advance cannot be greater than total');
      return;
    }

    isSaving.value = true;
    try {
      final suit = selectedSuitType.value;
      final delivery = deliveryDate.value ?? DateTime.now().add(const Duration(days: 7));

      // Find or create customer
      String customerId;
      if (name.isNotEmpty) {
        final existing = _storage.customersBox.values.where((c) =>
          c.name.toLowerCase() == name.toLowerCase() ||
          (phone.isNotEmpty && c.phone == phone)).toList();
        if (existing.isNotEmpty) {
          customerId = existing.first.id;
        } else {
          final newCustomer = CustomerModel()
            ..id = DateTime.now().millisecondsSinceEpoch.toString()
            ..name = name
            ..phone = phone
            ..createdAt = DateTime.now()
            ..isSynced = false;
          _storage.customersBox.add(newCustomer);
          customerId = newCustomer.id;
        }
      } else {
        customerId = 'walk_in';
      }

      final now = DateTime.now();
      for (int i = 0; i < count; i++) {
        final order = OrderModel()
          ..id = '${now.millisecondsSinceEpoch}$i'
          ..orderNumber = 'VC-${(_storage.ordersBox.length + 1).toString().padLeft(4, '0')}'
          ..customerId = customerId
          ..status = 'Cutting'
          ..bookingDate = now
          ..totalAmount = total > 0 ? total : advance
          ..advancePaid = i == 0 ? advance : 0
          ..suitType = suit
          ..deliveryDate = delivery
          ..isSynced = false;
        _storage.ordersBox.add(order);
      }

      // Refresh other controllers
      if (Get.isRegistered<DigitalRegisterController>()) {
        Get.find<DigitalRegisterController>().fetchLocalOrders();
      }
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().refreshAll();
      }
      CustomerListController.refreshIfRegistered();
      NotificationService.onOrdersChanged();
      HomeWidgetService.syncFromStorage();

      await _flutterTts.speak('Order save ho gaya');
      Get.back();
      AppNotifier.success(
        'Order Darj Ho Gaya!',
        '$count $suit order${count > 1 ? "s" : ""} saved for ${name.isNotEmpty ? name : "Walk-In"}',
        const Duration(seconds: 3),
      );
    } catch (e) {
      debugPrint('[Voice] Save error: $e');
      AppNotifier.error('Error', 'Could not save order: $e');
    } finally {
      isSaving.value = false;
    }
  }

  // ── Utils ───────────────────────────────────────────────────────────────────
  String _titleCase(String s) {
    if (s.isEmpty) return s;
    return s.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  String formatDeliveryDate(DateTime? d) {
    if (d == null) return 'Not Set';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
