import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:darzis/data/models/customer_model.dart';
import 'package:darzis/data/models/measurement_model.dart';
import 'package:darzis/data/models/order_model.dart';
import 'package:darzis/presentation/measurement_wizard/model/measurement_matrix_config.dart';
import 'package:darzis/presentation/order_wizard/model/order_style_config.dart';

/// Off-screen ledger-style karigar receipt for WhatsApp image sharing.
class KarigarReceiptTemplate extends StatelessWidget {
  const KarigarReceiptTemplate({
    super.key,
    required this.order,
    required this.shopName,
    this.customer,
    this.measurement,
  });

  final OrderModel order;
  final String shopName;
  final CustomerModel? customer;
  final MeasurementModel? measurement;

  /// Wide canvas — crisp numbers at 4.5× pixel ratio (~4050px PNG width).
  static const receiptWidth = 900.0;
  static const referencePhotoHeight = 280.0;
  static const _gridColumns = 4;
  static const _cellPadding = EdgeInsets.all(8.0);
  static const _tableBorder = TableBorder(
    top: BorderSide(color: Colors.black, width: 1.2),
    bottom: BorderSide(color: Colors.black, width: 1.2),
    left: BorderSide(color: Colors.black, width: 1.2),
    right: BorderSide(color: Colors.black, width: 1.2),
    horizontalInside: BorderSide(color: Colors.black, width: 1.2),
    verticalInside: BorderSide(color: Colors.black, width: 1.2),
  );

  static TextStyle get _labelStyle => TextStyle(
        color: Colors.grey[800],
        fontSize: 34,
        fontWeight: FontWeight.bold,
        height: 1.1,
      );

  static const _valueStyle = TextStyle(
    color: Colors.black,
    fontSize: 32,
    fontWeight: FontWeight.w900,
    height: 1.05,
  );

  /// Builds the receipt widget tree for screenshot capture (content-sized height).
  static Widget buildKarigarReceiptTemplate({
    required OrderModel order,
    required String shopName,
    CustomerModel? customer,
    MeasurementModel? measurement,
  }) {
    return Material(
      color: Colors.white,
      child: Align(
        alignment: Alignment.topCenter,
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox(
          width: receiptWidth,
          child: KarigarReceiptTemplate(
            order: order,
            shopName: shopName,
            customer: customer,
            measurement: measurement,
          ),
        ),
      ),
    );
  }

  /// Max layout height for off-screen capture — content Column stays min-sized.
  static const captureLayoutHeight = 20000.0;

  static List<({MeasurementMatrixField field, String value})> _categoryItems(
    Map<String, String> fields,
    String categoryId,
  ) {
    final category =
        measurementMatrixCategories.firstWhere((c) => c.id == categoryId);
    final items = <({MeasurementMatrixField field, String value})>[];
    for (final field in category.fields) {
      final value = _fieldValueForMatrix(fields, field);
      if (value != null && value.isNotEmpty) {
        items.add((field: field, value: value));
      }
    }
    return items;
  }

  static List<MapEntry<String, String>> _orderStylingRows(OrderModel order) {
    return order.stylingFields.entries.toList();
  }

  static List<MapEntry<String, String>> _physicalDetailRows(
    Map<String, String> fields,
  ) {
    const physicalKeys = [
      'Cuff Length',
      'Cuff Width',
      'Pocket Length',
      'Pocket Width',
    ];
    final rows = <MapEntry<String, String>>[];
    for (final key in physicalKeys) {
      final value = _lookupSpecValue(fields, key);
      if (value != null) {
        rows.add(MapEntry(key, value));
      }
    }
    return rows;
  }

  static String? _lookupSpecValue(Map<String, String> fields, String key) {
    for (final field in allMeasurementMatrixFields) {
      if (field.key == key) return _fieldValueForMatrix(fields, field);
    }
    final value = fields[key];
    return value != null && value.isNotEmpty ? value : null;
  }

  static String? _fieldValueForMatrix(
    Map<String, String> fields,
    MeasurementMatrixField field,
  ) {
    if (fields[field.key]?.isNotEmpty == true) return fields[field.key];
    for (final legacy in field.legacyKeys) {
      if (fields[legacy]?.isNotEmpty == true) return fields[legacy];
    }
    return null;
  }

  static List<String> validReferencePhotoPaths(List<String>? paths) {
    if (paths == null || paths.isEmpty) return [];
    return paths.where((path) {
      try {
        return File(path).existsSync();
      } catch (_) {
        return false;
      }
    }).toList();
  }

  static int _rowCount(int itemCount, int columns) =>
      itemCount <= 0 ? 0 : ((itemCount + columns - 1) / columns).ceil();

  static Map<int, TableColumnWidth> _flexColumnWidths(int columns) => {
        for (var i = 0; i < columns; i++) i: const FlexColumnWidth(),
      };

  static List<TableRow> _tableRowsForItems(
    List<({MeasurementMatrixField field, String value})> items, {
    required int columns,
    int extraEmptyRows = 0,
  }) {
    final rows = <TableRow>[];
    final completeCount = (items.length ~/ columns) * columns;

    for (var i = 0; i < completeCount; i += columns) {
      final chunk = items.sublist(i, i + columns);
      rows.add(
        TableRow(
          children: [
            for (final item in chunk)
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.middle,
                child: _measurementCell(item.field, item.value),
              ),
          ],
        ),
      );
    }

    for (var r = 0; r < extraEmptyRows; r++) {
      rows.add(
        TableRow(
          children: [
            for (var j = 0; j < columns; j++)
              const TableCell(
                verticalAlignment: TableCellVerticalAlignment.middle,
                child: SizedBox(height: 1),
              ),
          ],
        ),
      );
    }

    return rows;
  }

  static List<({MeasurementMatrixField field, String value})> _tailItems(
    List<({MeasurementMatrixField field, String value})> items,
    int columns,
  ) {
    final completeCount = (items.length ~/ columns) * columns;
    if (completeCount >= items.length) return const [];
    return items.sublist(completeCount);
  }

  static Widget _tailRowCell(
    List<({MeasurementMatrixField field, String value})> tailItems,
    int columns,
  ) {
    if (tailItems.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: Colors.black, width: 1.2),
          right: BorderSide(color: Colors.black, width: 1.2),
          bottom: BorderSide(color: Colors.black, width: 1.2),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < columns; i++)
            Expanded(
              child: i < tailItems.length
                  ? _measurementCell(tailItems[i].field, tailItems[i].value)
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }

  static Widget _measurementCell(MeasurementMatrixField field, String value) {
    return Padding(
      padding: _cellPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            field.labelUrdu,
            style: _labelStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            field.labelRoman,
            style: _labelStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(value, style: _valueStyle),
        ],
      ),
    );
  }

  static Widget _sectionHeader(String titleUrdu, String titleRoman) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Colors.black,
      child: Text(
        '$titleUrdu  ·  $titleRoman',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  static Widget _measurementTableSection({
    required String titleUrdu,
    required String titleRoman,
    required List<({MeasurementMatrixField field, String value})> items,
    required int columns,
    int extraEmptyRows = 0,
  }) {
    final tail = _tailItems(items, columns);
    final tableRows = _tableRowsForItems(
      items,
      columns: columns,
      extraEmptyRows: extraEmptyRows,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _sectionHeader(titleUrdu, titleRoman),
        if (tableRows.isNotEmpty)
          Table(
            border: _tableBorder,
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: _flexColumnWidths(columns),
            children: tableRows,
          ),
        if (tail.isNotEmpty) _tailRowCell(tail, columns),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fields = measurement?.displayFields ?? {};
    final delivery = order.deliveryDate != null
        ? DateFormat('d/M/y').format(order.deliveryDate!)
        : '—';
    final customerName = customer?.name.trim().isNotEmpty == true
        ? customer!.name.trim()
        : 'Customer';
    final suitType = order.suitType?.trim().isNotEmpty == true
        ? order.suitType!.trim()
        : 'Shalwar Kameez';
    final shirtStyle = order.shirtStyle?.trim();
    final referencePhotos = validReferencePhotoPaths(order.photoPaths);
    final notes = measurementNotesValue(fields);
    final instructions = order.instructions?.trim();

    final coatItems = _categoryItems(fields, 'coat');
    final shirtItems = _categoryItems(fields, 'qamis');
    final pajamaItems = _categoryItems(fields, 'shalwar');
    final designItems = _categoryItems(fields, 'design_specs');
    final orderStyleRows = _orderStylingRows(order);
    final physicalDetailRows = _physicalDetailRows(fields);

    return Container(
      width: receiptWidth,
      color: Colors.white,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeaderBlock(
            orderNumber: order.orderNumber,
            customerName: customerName,
            delivery: delivery,
            suitType: suitType,
            shirtStyle: shirtStyle,
            shopName: shopName,
            phone: customer?.phone,
            status: _statusLabel(order.status),
          ),
          const SizedBox(height: 10),
          if (coatItems.isNotEmpty) ...[
            _measurementTableSection(
              titleUrdu: 'واسکٹ / کوٹ / شیروانی',
              titleRoman: 'Coat & Sherwani',
              items: coatItems,
              columns: _gridColumns,
            ),
            const SizedBox(height: 8),
          ],
          if (shirtItems.isNotEmpty || pajamaItems.isNotEmpty) ...[
            _buildShirtPajamaPair(shirtItems, pajamaItems),
            const SizedBox(height: 8),
          ],
          if (designItems.isNotEmpty) _designSpecsTable(designItems),
          if (orderStyleRows.isNotEmpty) ...[
            const SizedBox(height: 8),
            _orderStylingTable(orderStyleRows),
          ],
          if (physicalDetailRows.isNotEmpty) ...[
            const SizedBox(height: 8),
            _pocketsDetailsTable(physicalDetailRows),
          ],
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            _amplifiedNotesBlock(
              title: 'Naap Notes / ناپ نوٹ',
              body: notes,
            ),
          ],
          if (instructions != null && instructions.isNotEmpty) ...[
            const SizedBox(height: 10),
            _amplifiedNotesBlock(
              title: 'Hidayat / Special Instructions',
              body: instructions,
            ),
          ],
          if (referencePhotos.isNotEmpty) ...[
            const SizedBox(height: 10),
            _referencePhotosRow(referencePhotos),
          ],
          const SizedBox(height: 12),
          const Divider(color: Colors.black, thickness: 1.2),
          const SizedBox(height: 6),
          const Text(
            'Sham tak status reply: Kataai / Silaai / Tayyar',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShirtPajamaPair(
    List<({MeasurementMatrixField field, String value})> shirtItems,
    List<({MeasurementMatrixField field, String value})> pajamaItems,
  ) {
    const columns = 2;
    const shirtUrdu = 'قمیض / شرٹ';
    const shirtRoman = 'Shirt';
    const pajamaUrdu = 'شلوار / پاجامہ';
    const pajamaRoman = 'Pajama';

    final shirtRows = _rowCount(shirtItems.length, columns);
    final pajamaRows = _rowCount(pajamaItems.length, columns);
    final maxRows = math.max(shirtRows, pajamaRows);
    final shirtPad = maxRows - shirtRows;
    final pajamaPad = maxRows - pajamaRows;

    if (shirtItems.isNotEmpty && pajamaItems.isNotEmpty) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _measurementTableSection(
                titleUrdu: shirtUrdu,
                titleRoman: shirtRoman,
                items: shirtItems,
                columns: columns,
                extraEmptyRows: shirtPad,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _measurementTableSection(
                titleUrdu: pajamaUrdu,
                titleRoman: pajamaRoman,
                items: pajamaItems,
                columns: columns,
                extraEmptyRows: pajamaPad,
              ),
            ),
          ],
        ),
      );
    }

    if (shirtItems.isNotEmpty) {
      return _measurementTableSection(
        titleUrdu: shirtUrdu,
        titleRoman: shirtRoman,
        items: shirtItems,
        columns: columns,
      );
    }

    return _measurementTableSection(
      titleUrdu: pajamaUrdu,
      titleRoman: pajamaRoman,
      items: pajamaItems,
      columns: columns,
    );
  }

  Widget _designSpecsTable(
    List<({MeasurementMatrixField field, String value})> items,
  ) {
    const columns = 3;
    final tail = _tailItems(items, columns);
    final tableRows = _tableRowsForItems(items, columns: columns);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _sectionHeader('ڈیزائن تفصیلات', 'Design Specs'),
        if (tableRows.isNotEmpty)
          Table(
            border: _tableBorder,
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: _flexColumnWidths(columns),
            children: tableRows,
          ),
        if (tail.isNotEmpty) _tailRowCell(tail, columns),
      ],
    );
  }

  Widget _buildHeaderBlock({
    required String orderNumber,
    required String customerName,
    required String delivery,
    required String suitType,
    String? shirtStyle,
    required String shopName,
    String? phone,
    required String status,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            shopName.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _headerCell('آرڈر / Order', orderNumber, huge: true),
                ),
                Container(width: 1.2, color: Colors.black),
                Expanded(
                  child: _headerCell('کسٹمر / Customer', customerName, huge: true),
                ),
                Container(width: 1.2, color: Colors.black),
                Expanded(
                  child: _headerCell('واپسی / Delivery', delivery, huge: true),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.black, thickness: 1.2, height: 16),
          Row(
            children: [
              Expanded(child: _headerCell('سوٹ / Suit', suitType)),
              if (shirtStyle != null && shirtStyle.isNotEmpty)
                Expanded(child: _headerCell('قمیض / Style', shirtStyle)),
              Expanded(child: _headerCell('حالت / Status', status)),
              if (phone != null && phone.isNotEmpty)
                Expanded(child: _headerCell('فون / Phone', phone)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String label, String value, {bool huge = false}) {
    return Padding(
      padding: _cellPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: _labelStyle),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: huge ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.black,
              fontSize: huge ? 34 : 22,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderStylingTable(List<MapEntry<String, String>> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _sectionHeader('آرڈر سٹائل / تفصیل', 'Order Styling Specs'),
        Table(
          border: _tableBorder,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(3),
          },
          children: [
            for (final row in rows)
              TableRow(
                children: [
                  TableCell(
                    verticalAlignment: TableCellVerticalAlignment.middle,
                    child: Padding(
                      padding: _cellPadding,
                      child: Text(
                        _orderStyleLabel(row.key),
                        style: _labelStyle,
                      ),
                    ),
                  ),
                  TableCell(
                    verticalAlignment: TableCellVerticalAlignment.middle,
                    child: Padding(
                      padding: _cellPadding,
                      child: Text(row.value, style: _valueStyle),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  String _orderStyleLabel(String key) {
    final labels = orderStyleDisplayLabels[key];
    if (labels != null) return '${labels.$1} / ${labels.$2}';
    return _detailLabel(key);
  }

  Widget _pocketsDetailsTable(List<MapEntry<String, String>> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _sectionHeader('ناپ تفصیلات', 'Measurement Details'),
        Table(
          border: _tableBorder,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(3),
          },
          children: [
            for (final row in rows)
              TableRow(
                children: [
                  TableCell(
                    verticalAlignment: TableCellVerticalAlignment.middle,
                    child: Padding(
                      padding: _cellPadding,
                      child: Text(
                        _detailLabel(row.key),
                        style: _labelStyle,
                      ),
                    ),
                  ),
                  TableCell(
                    verticalAlignment: TableCellVerticalAlignment.middle,
                    child: Padding(
                      padding: _cellPadding,
                      child: Text(row.value, style: _valueStyle),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  String _detailLabel(String key) {
    for (final field in allMeasurementMatrixFields) {
      if (field.key == key) return '${field.labelUrdu} / ${field.labelRoman}';
    }
    return key;
  }

  Widget _amplifiedNotesBlock({required String title, required String body}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _referencePhotosRow(List<String> paths) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _sectionHeader('ڈیزائن تصاویر', 'Reference Photos'),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1.2),
          ),
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              for (var i = 0; i < paths.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: referencePhotoHeight,
                    child: ClipRRect(
                      child: Image.file(
                        File(paths[i]),
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => const ColoredBox(
                          color: Color(0xFFEEEEEE),
                          child: Icon(Icons.broken_image, color: Colors.black54, size: 36),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _statusLabel(String status) {
    switch (status.trim().toLowerCase()) {
      case 'cutting':
        return 'Kataai';
      case 'stitching':
        return 'Silaai';
      case 'ready':
        return 'Tayyar';
      case 'delivered':
        return 'Delivered';
      default:
        return status;
    }
  }
}
