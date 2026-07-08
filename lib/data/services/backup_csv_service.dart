import 'package:darzis/core/utils/phone_utils.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';

enum BackupFormat { json, csv }

class BackupCsvService {
  static const customerHeaders = ['Name', 'Phone'];
  static const orderHeaders = [
    'OrderNumber',
    'CustomerName',
    'CustomerPhone',
    'Status',
    'TotalAmount',
    'AdvancePaid',
    'BalanceDue',
    'SuitType',
    'BookingDate',
    'DeliveryDate',
  ];

  static List<String> get measurementHeaders => [
        'CustomerName',
        'CustomerPhone',
        ...allMeasurementMatrixFields.map((f) => f.key),
        measurementNotesKey,
      ];

  static String buildCustomersCsv(List<CustomerModel> customers) {
    final rows = <String>[customerHeaders.join(',')];
    for (final c in customers) {
      rows.add([
        _escape(c.name),
        _escape(c.phone),
      ].join(','));
    }
    return '${rows.join('\n')}\n';
  }

  static String buildOrdersCsv(
    List<OrderModel> orders,
    Map<String, CustomerModel> customerById,
  ) {
    final rows = <String>[orderHeaders.join(',')];
    for (final o in orders) {
      final customer = customerById[o.customerId];
      rows.add([
        _escape(o.orderNumber),
        _escape(customer?.name ?? ''),
        _escape(customer?.phone ?? ''),
        _escape(o.status),
        o.totalAmount.toStringAsFixed(0),
        o.advancePaid.toStringAsFixed(0),
        o.balanceDue.toStringAsFixed(0),
        _escape(o.suitType ?? ''),
        _escape(o.bookingDate.toIso8601String()),
        _escape(o.deliveryDate?.toIso8601String() ?? ''),
      ].join(','));
    }
    return '${rows.join('\n')}\n';
  }

  static String buildMeasurementsCsv(
    List<MeasurementModel> measurements,
    Map<String, CustomerModel> customerById,
  ) {
    final rows = <String>[measurementHeaders.join(',')];
    for (final m in measurements) {
      final customer = customerById[m.customerId];
      final fields = m.displayFields;
      final values = <String>[
        _escape(customer?.name ?? ''),
        _escape(customer?.phone ?? ''),
        ...allMeasurementMatrixFields.map((f) {
          final canonical = matrixKeyForLegacy(f.key) ?? f.key;
          final value = fields[f.key] ?? fields[canonical] ?? '';
          for (final legacy in f.legacyKeys) {
            if (value.isEmpty && fields[legacy]?.isNotEmpty == true) {
              return _escape(fields[legacy]!);
            }
          }
          return _escape(value);
        }),
        _escape(fields[measurementNotesKey] ?? fields['Tafseel'] ?? ''),
      ];
      rows.add(values.join(','));
    }
    return '${rows.join('\n')}\n';
  }

  /// One CSV file with customers, orders, and measurements — ideal for WhatsApp share.
  static String buildCombinedShopCsv({
    required List<CustomerModel> customers,
    required List<OrderModel> orders,
    required List<MeasurementModel> measurements,
    required Map<String, CustomerModel> customerById,
  }) {
    final buffer = StringBuffer()
      ..writeln('Darzis Shop Export,${_exportDateLabel()}')
      ..writeln()
      ..writeln('--- CUSTOMERS ---')
      ..write(buildCustomersCsv(customers).trimRight())
      ..writeln()
      ..writeln()
      ..writeln('--- ORDERS ---')
      ..write(buildOrdersCsv(orders, customerById).trimRight())
      ..writeln()
      ..writeln()
      ..writeln('--- MEASUREMENTS ---')
      ..write(buildMeasurementsCsv(measurements, customerById).trimRight())
      ..writeln();
    return buffer.toString();
  }

  static const _monthLabels = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];

  /// e.g. 08jul2026
  static String exportDateStamp() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = _monthLabels[now.month - 1];
    return '$day$month${now.year}';
  }

  /// e.g. darzis_shop_08jul2026.csv
  static String exportFileName({required String kind, required String extension}) {
    return 'darzis_${kind}_${exportDateStamp()}.$extension';
  }

  static String _exportDateLabel() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = _monthLabels[now.month - 1];
    return '$day $month ${now.year}';
  }

  /// Parses a customer CSV (Excel export). Returns rows of [name, phone].
  static List<List<String>> parseCustomerRows(String content) {
    final lines = content
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) return [];

    final header = _parseLine(lines.first).map((h) => h.toLowerCase()).toList();
    final nameIdx = _columnIndex(header, ['name', 'naam', 'customer name', 'customer']);
    final phoneIdx = _columnIndex(header, ['phone', 'mobile', 'number', 'contact', 'whatsapp']);

    final startRow = (nameIdx >= 0 || phoneIdx >= 0) ? 1 : 0;
    final resolvedNameIdx = nameIdx >= 0 ? nameIdx : 0;
    final resolvedPhoneIdx = phoneIdx >= 0 ? phoneIdx : 1;

    final rows = <List<String>>[];
    for (var i = startRow; i < lines.length; i++) {
      final cols = _parseLine(lines[i]);
      if (cols.isEmpty) continue;
      final name = cols.length > resolvedNameIdx ? cols[resolvedNameIdx].trim() : '';
      final phone = cols.length > resolvedPhoneIdx ? cols[resolvedPhoneIdx].trim() : '';
      if (name.isEmpty && phone.isEmpty) continue;
      rows.add([name, phone]);
    }
    return rows;
  }

  static int _columnIndex(List<String> header, List<String> aliases) {
    for (var i = 0; i < header.length; i++) {
      final h = header[i].trim();
      if (aliases.any((a) => h == a || h.contains(a))) return i;
    }
    return -1;
  }

  static List<String> _parseLine(String line) {
    final result = <String>[];
    final buffer = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        result.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    result.add(buffer.toString());
    return result;
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Merge parsed CSV rows into existing customers (match by phone).
  static CustomerCsvImportResult mergeCustomersFromRows(
    List<List<String>> rows,
    Iterable<CustomerModel> existing,
  ) {
    var added = 0;
    var updated = 0;
    var skipped = 0;

    final byPhone = <String, CustomerModel>{};
    for (final c in existing) {
      final key = PhoneUtils.formatPakistaniNumber(c.phone.trim());
      if (key.isNotEmpty) byPhone[key] = c;
    }

    final newCustomers = <CustomerModel>[];

    for (final row in rows) {
      final name = row.isNotEmpty ? row[0].trim() : '';
      final rawPhone = row.length > 1 ? row[1].trim() : '';
      if (name.isEmpty) {
        skipped++;
        continue;
      }

      final phone = rawPhone.isEmpty ? '' : PhoneUtils.formatPakistaniNumber(rawPhone);
      if (phone.isNotEmpty && byPhone.containsKey(phone)) {
        final existingCustomer = byPhone[phone]!;
        if (existingCustomer.name != name) {
          existingCustomer.name = name;
          existingCustomer.save();
          updated++;
        } else {
          skipped++;
        }
        continue;
      }

      final id = DateTime.now().millisecondsSinceEpoch.toString() + added.toString();
      final customer = CustomerModel()
        ..id = id
        ..name = name
        ..phone = phone
        ..createdAt = DateTime.now()
        ..isSynced = false;

      newCustomers.add(customer);
      if (phone.isNotEmpty) byPhone[phone] = customer;
      added++;
    }

    return CustomerCsvImportResult(
      newCustomers: newCustomers,
      added: added,
      updated: updated,
      skipped: skipped,
    );
  }
}

class CustomerCsvImportResult {
  const CustomerCsvImportResult({
    required this.newCustomers,
    required this.added,
    required this.updated,
    required this.skipped,
  });

  final List<CustomerModel> newCustomers;
  final int added;
  final int updated;
  final int skipped;
}
