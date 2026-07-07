import 'package:intl/intl.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';

/// Builds a WhatsApp work sheet for karigars (cutting / stitching workers).
class WorkerOrderShareService {
  static String buildWorkSheet({
    required OrderModel order,
    required String shopName,
    CustomerModel? customer,
    MeasurementModel? measurement,
  }) {
    final buffer = StringBuffer();
    final customerName = customer?.name.trim().isNotEmpty == true
        ? customer!.name.trim()
        : 'Customer';
    final suitType = order.suitType?.trim().isNotEmpty == true
        ? order.suitType!.trim()
        : 'Shalwar Kameez';
    final delivery = order.deliveryDate != null
        ? DateFormat('d/M/y').format(order.deliveryDate!)
        : '—';
    final booking = DateFormat('d/M/y').format(order.bookingDate);

    buffer.writeln('🔧 *Karigar Order Sheet*');
    buffer.writeln('🏪 $shopName');
    buffer.writeln('');
    buffer.writeln('📋 *Order:* ${order.orderNumber}');
    buffer.writeln('👤 *Customer:* $customerName');
    if (customer?.phone.isNotEmpty == true) {
      buffer.writeln('📞 *Phone:* ${customer!.phone}');
    }
    buffer.writeln('👔 *Suit:* $suitType');
    buffer.writeln('📊 *Status:* ${_statusLabel(order.status)}');
    buffer.writeln('📅 *Booking:* $booking');
    buffer.writeln('🎯 *Delivery:* $delivery');
    buffer.writeln('');

    final measurementBlock = _formatMeasurements(measurement);
    if (measurementBlock.isNotEmpty) {
      buffer.writeln('📏 *Naap (Measurements):*');
      buffer.writeln(measurementBlock);
      buffer.writeln('');
    }

    final instructions = order.instructions?.trim();
    if (instructions != null && instructions.isNotEmpty) {
      buffer.writeln('📝 *Hidayat / Notes:*');
      buffer.writeln(instructions);
      buffer.writeln('');
    }

    final photoCount = order.photoPaths?.length ?? 0;
    if (photoCount > 0) {
      buffer.writeln('📷 *Reference Photos:* $photoCount photo(s) — darzi app mein dekhein');
      buffer.writeln('');
    }

    buffer.writeln('━━━━━━━━━━━━━━━━');
    buffer.writeln('*Sham tak status reply karein:*');
    buffer.writeln('▸ Kataai / Silaai / Tayyar');
    buffer.writeln('');
    buffer.writeln('Format: `${order.orderNumber} [Status]`');
    buffer.writeln('Example: `${order.orderNumber} Silaai`');
    buffer.writeln('');
    buffer.writeln('— $shopName (Darzis App)');

    return buffer.toString().trim();
  }

  static String _statusLabel(String status) {
    switch (status.trim().toLowerCase()) {
      case 'cutting':
        return 'Kataai';
      case 'stitching':
        return 'Silaai';
      case 'ready':
        return 'Tayyar';
      case 'delivered':
        return 'Delivered';
      case 'overdue':
        return 'Overdue';
      default:
        return status;
    }
  }

  static String _formatMeasurements(MeasurementModel? measurement) {
    if (measurement == null) return '';

    final fields = measurement.displayFields;
    final numeric = measurementNumericFields(fields);
    final notes = measurementNotesValue(fields);

    if (numeric.isEmpty && notes == null) return '';

    final lines = <String>[];

    for (final category in measurementMatrixCategories) {
      final categoryLines = <String>[];
      for (final field in category.fields) {
        final value = _fieldValue(fields, field);
        if (value != null && value.isNotEmpty) {
          categoryLines.add('  ▸ ${field.labelUrdu} (${field.labelRoman}): $value');
        }
      }
      if (categoryLines.isNotEmpty) {
        lines.add('*${category.titleUrdu}*');
        lines.addAll(categoryLines);
      }
    }

    // Custom keys not in matrix
    for (final entry in numeric.entries) {
      if (matrixKeyForLegacy(entry.key) != null ||
          allMeasurementMatrixFields.any((f) => f.key == entry.key)) {
        continue;
      }
      lines.add('  ▸ ${measurementDisplayLabelUrdu(entry.key)}: ${entry.value}');
    }

    if (notes != null) {
      lines.add('*تفصیل:*');
      lines.add(notes);
    }

    return lines.join('\n');
  }

  static String? _fieldValue(Map<String, String> fields, MeasurementMatrixField field) {
    if (fields[field.key]?.isNotEmpty == true) return fields[field.key];
    for (final legacy in field.legacyKeys) {
      if (fields[legacy]?.isNotEmpty == true) return fields[legacy];
    }
    return null;
  }
}
