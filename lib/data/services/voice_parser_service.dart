import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VoiceParserService extends GetxService {
  Map<String, dynamic> parseOrderText(String transcript) {
    debugPrint('[Parser] Starting to parse: "$transcript"');
    final original = transcript.trim();
    final lower = original.toLowerCase();
    final result = <String, dynamic>{};

    // ── 1. Extract Measurements (Lambaai, Chaati, Teera, Aasteen, etc.) ────────
    final measurements = _extractMeasurements(lower);
    result.addAll(measurements);
    debugPrint('[Parser] Extracted measurements: $measurements');

    // ── 2. Advance / Total Amount ─────────────────────────────────────────
    final amountFromWords = _parseUrduNumber(lower);
    if (amountFromWords != null) {
      result['advance'] = amountFromWords;
      debugPrint('[Parser] Extracted advance from words: $amountFromWords');
    } else {
      final amountRegex = RegExp(r'(?:advance|rupay|rupees|rs\.?|paisa|paid)\s*[=: ]?\s*(\d+)');
      final amountMatch = amountRegex.firstMatch(lower);
      if (amountMatch != null) {
        result['advance'] = double.tryParse(amountMatch.group(1) ?? '0') ?? 0.0;
        debugPrint('[Parser] Extracted advance from regex: ${result['advance']}');
      } else {
        // Last resort: any standalone number that looks like a price (>= 100)
        final standalone = RegExp(r'\b(\d{3,5})\b');
        for (final m in standalone.allMatches(lower)) {
          final val = double.tryParse(m.group(1)!);
          if (val != null && val >= 100 && val <= 50000) {
            result['advance'] = val;
            debugPrint('[Parser] Extracted advance (standalone): $val');
            break;
          }
        }
      }
    }

    // ── 3. Suit / Dress Type ──────────────────────────────────────────────
    if (lower.contains('shalwar kameez') || lower.contains('shalwar qameez')) {
      result['dressType'] = 'Shalwar Kameez';
      debugPrint('[Parser] Extracted dressType: Shalwar Kameez');
    } else if (lower.contains('pant shirt') || lower.contains('pant-shirt')) {
      result['dressType'] = 'Pant Shirt';
      debugPrint('[Parser] Extracted dressType: Pant Shirt');
    } else if (lower.contains('sherwani')) {
      result['dressType'] = 'Sherwani';
      debugPrint('[Parser] Extracted dressType: Sherwani');
    } else if (lower.contains('coat suit') || lower.contains('coat-suit')) {
      result['dressType'] = 'Coat Suit';
      debugPrint('[Parser] Extracted dressType: Coat Suit');
    } else if (lower.contains('kameez') || lower.contains('qameez')) {
      result['dressType'] = 'Shalwar Kameez';
      debugPrint('[Parser] Extracted dressType (kameez): Shalwar Kameez');
    } else if (lower.contains('shalwar')) {
      result['dressType'] = 'Shalwar Kameez';
      debugPrint('[Parser] Extracted dressType (shalwar): Shalwar Kameez');
    } else if (lower.contains('suit')) {
      result['dressType'] = 'Shalwar Kameez';
      debugPrint('[Parser] Extracted dressType (suit): Shalwar Kameez');
    }

    // ── 4. Phone Number ───────────────────────────────────────────────────
    final phoneRegex = RegExp(r'(?:number|num|no\.?|phone)?\s*(\d{10,11})');
    final phoneMatch = phoneRegex.firstMatch(lower);
    if (phoneMatch != null) {
      result['phone'] = phoneMatch.group(1);
      debugPrint('[Parser] Extracted phone: ${result['phone']}');
    }

    // ── 5. Customer Name ─────────────────────────────────────────────────
    // Extract name: text appearing BEFORE common trigger keywords
    final nameRegex = RegExp(
      r'^([a-zA-Z\u0600-\u06FF]+(?:\s+[a-zA-Z\u0600-\u06FF]+)?)'
      r'\s+(?:ka|ki|ke|ne|ko|kameez|qameez|shalwar|suit|sherwani|pant|order|advance|lambaai|chaati|teera|aasteen)',
    );
    final nameMatch = nameRegex.firstMatch(lower);
    if (nameMatch != null) {
      final raw = nameMatch.group(1)?.trim() ?? '';
      if (raw.isNotEmpty && !_isKeyword(raw)) {
        result['customerName'] = _titleCase(raw);
        debugPrint('[Parser] Extracted customerName (regex): ${result['customerName']}');
      }
    }

    // If still no name, try first 1-2 words before any number or keyword
    if (!result.containsKey('customerName')) {
      final firstWords = lower.split(RegExp(r'\s+'));
      if (firstWords.isNotEmpty) {
        final candidate = firstWords.first.trim();
        if (candidate.isNotEmpty &&
            !_isKeyword(candidate) &&
            !RegExp(r'\d').hasMatch(candidate)) {
          result['customerName'] = _titleCase(candidate);
          debugPrint('[Parser] Extracted customerName (fallback): ${result['customerName']}');
        }
      }
    }

    // ── 6. Delivery Date ─────────────────────────────────────────────────
    final now = DateTime.now();

    // Numeric date: "15 tarikh", "15 ko"
    final dateNumRegex = RegExp(r'(\d{1,2})\s*(?:tarikh|ko|tak)');
    final dateNumMatch = dateNumRegex.firstMatch(lower);
    if (dateNumMatch != null) {
      final day = int.tryParse(dateNumMatch.group(1) ?? '');
      if (day != null && day >= 1 && day <= 31) {
        var target = DateTime(now.year, now.month, day);
        if (target.isBefore(now)) {
          target = DateTime(now.year, now.month + 1, day);
        }
        result['deliveryDate'] = target;
        debugPrint('[Parser] Extracted deliveryDate (numeric): $target');
      }
    }

    if (!result.containsKey('deliveryDate')) {
      if (lower.contains('kal') || lower.contains('aane wale kal')) {
        result['deliveryDate'] = now.add(const Duration(days: 1));
        debugPrint('[Parser] Extracted deliveryDate (kal): ${result['deliveryDate']}');
      } else if (lower.contains('parson')) {
        result['deliveryDate'] = now.add(const Duration(days: 2));
        debugPrint('[Parser] Extracted deliveryDate (parson): ${result['deliveryDate']}');
      } else if (lower.contains('eid')) {
        result['deliveryDate'] = now.add(const Duration(days: 10));
        debugPrint('[Parser] Extracted deliveryDate (eid): ${result['deliveryDate']}');
      } else if (lower.contains('jumma') || lower.contains('juma')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.friday);
        debugPrint('[Parser] Extracted deliveryDate (jumma): ${result['deliveryDate']}');
      } else if (lower.contains('somwar') || lower.contains('monday')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.monday);
        debugPrint('[Parser] Extracted deliveryDate (somwar): ${result['deliveryDate']}');
      } else if (lower.contains('mangal') || lower.contains('tuesday')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.tuesday);
        debugPrint('[Parser] Extracted deliveryDate (mangal): ${result['deliveryDate']}');
      } else if (lower.contains('budh') || lower.contains('wednesday')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.wednesday);
        debugPrint('[Parser] Extracted deliveryDate (budh): ${result['deliveryDate']}');
      } else if (lower.contains('jumeraat') || lower.contains('thursday')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.thursday);
        debugPrint('[Parser] Extracted deliveryDate (jumeraat): ${result['deliveryDate']}');
      } else if (lower.contains('hafta') || lower.contains('saturday')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.saturday);
        debugPrint('[Parser] Extracted deliveryDate (hafta): ${result['deliveryDate']}');
      } else if (lower.contains('itwar') || lower.contains('sunday')) {
        result['deliveryDate'] = _getNextWeekday(DateTime.sunday);
        debugPrint('[Parser] Extracted deliveryDate (itwar): ${result['deliveryDate']}');
      } else if (lower.contains('aglay hafte') || lower.contains('aglay haftay')) {
        result['deliveryDate'] = now.add(const Duration(days: 7));
        debugPrint('[Parser] Extracted deliveryDate (aglay hafte): ${result['deliveryDate']}');
      } else if (lower.contains('do hafte') || lower.contains('2 hafte')) {
        result['deliveryDate'] = now.add(const Duration(days: 14));
        debugPrint('[Parser] Extracted deliveryDate (do hafte): ${result['deliveryDate']}');
      } else if (lower.contains('teen hafte') || lower.contains('3 hafte')) {
        result['deliveryDate'] = now.add(const Duration(days: 21));
        debugPrint('[Parser] Extracted deliveryDate (teen hafte): ${result['deliveryDate']}');
      }
    }

    // ── 7. Total amount (separate from advance) ───────────────────────────
    final totalRegex = RegExp(r'(?:total|kul|poora|pura)\s*[=: ]?\s*(\d+)');
    final totalMatch = totalRegex.firstMatch(lower);
    if (totalMatch != null) {
      result['totalAmount'] = double.tryParse(totalMatch.group(1) ?? '0') ?? 0.0;
      debugPrint('[Parser] Extracted totalAmount: ${result['totalAmount']}');
    }

    debugPrint('[Parser] Final parsed result: $result');
    return result;
  }

  Map<String, dynamic> _extractMeasurements(String lower) {
    final measurements = <String, dynamic>{};

    // Patterns for measurements (number followed by keyword, or keyword followed by number)
    final patterns = [
      // Lambaai (Length)
      {
        'keywords': ['lambaai', 'lambai', 'length'],
        'key': 'length',
      },
      // Chaati (Chest)
      {
        'keywords': ['chaati', 'chati', 'chest'],
        'key': 'chest',
      },
      // Teera (Shoulder)
      {
        'keywords': ['teera', 'tera', 'shoulder'],
        'key': 'shoulder',
      },
      // Aasteen (Sleeves)
      {
        'keywords': ['aasteen', 'asteen', 'sleeves'],
        'key': 'sleeves',
      },
      // Kamar (Waist)
      {
        'keywords': ['kamar', 'waist'],
        'key': 'waist',
      },
      // Gala/Collar
      {
        'keywords': ['gala', 'collar'],
        'key': 'collar',
      },
      // Gheera/Daman
      {
        'keywords': ['gheera', 'daman'],
        'key': 'gheera',
      },
      // Shalwar Length
      {
        'keywords': ['shalwar lambaai', 'shalwar lambai'],
        'key': 'shalwarLength',
      },
      // Shalwar Mori
      {
        'keywords': ['shalwar mori', 'mori'],
        'key': 'shalwarMori',
      },
    ];

    for (final pattern in patterns) {
      final keywords = pattern['keywords'] as List<String>;
      final key = pattern['key'] as String;

      for (final keyword in keywords) {
        // Look for "keyword number" or "number keyword"
        final regex1 = RegExp('$keyword\\s*(\\d+(?:\\.\\d+)?)');
        final regex2 = RegExp('(\\d+(?:\\.\\d+)?)\\s*$keyword');

        final match1 = regex1.firstMatch(lower);
        final match2 = regex2.firstMatch(lower);

        if (match1 != null) {
          measurements[key] = double.tryParse(match1.group(1) ?? '');
          debugPrint('[Parser] Extracted $key (regex1): ${measurements[key]}');
          break;
        } else if (match2 != null) {
          measurements[key] = double.tryParse(match2.group(1) ?? '');
          debugPrint('[Parser] Extracted $key (regex2): ${measurements[key]}');
          break;
        }
      }
    }

    return measurements;
  }

  // ── Urdu number word parser ──────────────────────────────────────────────
  double? _parseUrduNumber(String text) {
    if (text.contains('paanch sau') || text.contains('panch sau')) return 500;
    if (text.contains('chhe sau') || text.contains('chheh sau')) return 600;
    if (text.contains('saat sau')) return 700;
    if (text.contains('aath sau')) return 800;
    if (text.contains('nau sau')) return 900;
    if (text.contains('dedh hazar') || text.contains('dairh hazar')) return 1500;
    if (text.contains('dhai hazar') || text.contains('dhair hazar')) return 2500;
    if (text.contains('ek hazar')) return 1000;
    if (text.contains('do hazar')) return 2000;
    if (text.contains('teen hazar') || text.contains('tin hazar')) return 3000;
    if (text.contains('chaar hazar') || text.contains('char hazar')) return 4000;
    if (text.contains('paanch hazar')) return 5000;
    return null;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────
  DateTime _getNextWeekday(int targetWeekday) {
    final now = DateTime.now();
    final currentWeekday = now.weekday;
    int daysToAdd = (targetWeekday - currentWeekday + 7) % 7;
    if (daysToAdd == 0) daysToAdd = 7;
    return now.add(Duration(days: daysToAdd));
  }

  bool _isKeyword(String word) {
    const keywords = {
      'ka',
      'ki',
      'ke',
      'ne',
      'ko',
      'advance',
      'rupay',
      'rupees',
      'rs',
      'kameez',
      'qameez',
      'shalwar',
      'suit',
      'sherwani',
      'pant',
      'order',
      'delivery',
      'din',
      'hafte',
      'kal',
      'aaj',
      'eid',
      'jumma',
      'juma',
      'somwar',
      'total',
      'lambaai',
      'chaati',
      'teera',
      'aasteen',
      'kamar',
      'gala',
      'gheera'
    };
    return keywords.contains(word);
  }

  String _titleCase(String s) {
    if (s.isEmpty) return s;
    return s.split(' ').map((w) {
      if (w.isEmpty) return w;
      return w[0].toUpperCase() + w.substring(1);
    }).join(' ');
  }
}
