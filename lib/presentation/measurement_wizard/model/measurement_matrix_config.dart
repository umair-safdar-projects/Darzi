/// Structured measurement matrix — mirrors physical tailor paper slips.
class MeasurementMatrixField {
  const MeasurementMatrixField({
    required this.key,
    required this.labelRoman,
    required this.labelUrdu,
    this.legacyKeys = const [],
  });

  final String key;
  final String labelRoman;
  final String labelUrdu;

  /// Older saved keys mapped into this field on load.
  final List<String> legacyKeys;
}

class MeasurementMatrixCategory {
  const MeasurementMatrixCategory({
    required this.id,
    required this.titleUrdu,
    required this.titleRoman,
    required this.fields,
  });

  final String id;
  final String titleUrdu;
  final String titleRoman;
  final List<MeasurementMatrixField> fields;
}

const measurementMatrixCategories = [
  MeasurementMatrixCategory(
    id: 'qamis',
    titleUrdu: 'قمیض / شرٹ',
    titleRoman: 'Qamis / Shirt',
    fields: [
      MeasurementMatrixField(
        key: 'Lambai',
        labelRoman: 'Lambai',
        labelUrdu: 'لمبائی',
        legacyKeys: ['Lambaai', 'Lambaai'],
      ),
      MeasurementMatrixField(
        key: 'Teera',
        labelRoman: 'Teera',
        labelUrdu: 'تیرہ',
        legacyKeys: ['Teera'],
      ),
      MeasurementMatrixField(
        key: 'Bazu',
        labelRoman: 'Bazu',
        labelUrdu: 'بازو',
        legacyKeys: ['Aasteen', 'Bazoo'],
      ),
      MeasurementMatrixField(
        key: 'Chhati',
        labelRoman: 'Chhati',
        labelUrdu: 'چھاتی',
        legacyKeys: ['Chaati', 'Chest'],
      ),
      MeasurementMatrixField(
        key: 'Gala',
        labelRoman: 'Gala',
        labelUrdu: 'گلا',
        legacyKeys: ['Gala', 'Collar'],
      ),
      MeasurementMatrixField(
        key: 'Kamar',
        labelRoman: 'Kamar',
        labelUrdu: 'کمر',
        legacyKeys: ['Kamar', 'Waist'],
      ),
    ],
  ),
  MeasurementMatrixCategory(
    id: 'shalwar',
    titleUrdu: 'شلوار / پاجامہ',
    titleRoman: 'Shalwar / Pajama',
    fields: [
      MeasurementMatrixField(
        key: 'Shalwar Lambai',
        labelRoman: 'Shalwar Lambai',
        labelUrdu: 'شلوار لمبائی',
        legacyKeys: ['Shalwar', 'Shalwar Length'],
      ),
      MeasurementMatrixField(
        key: 'Paancha',
        labelRoman: 'Paancha',
        labelUrdu: 'پانچہ',
        legacyKeys: ['Mori', 'Poncha'],
      ),
      MeasurementMatrixField(
        key: 'Asan',
        labelRoman: 'Asan',
        labelUrdu: 'آسن',
        legacyKeys: ['Asan'],
      ),
      MeasurementMatrixField(
        key: 'Gheera',
        labelRoman: 'Gheera',
        labelUrdu: 'گھیرا',
        legacyKeys: ['Gheera', 'Daman'],
      ),
    ],
  ),
  MeasurementMatrixCategory(
    id: 'coat',
    titleUrdu: 'واسکٹ / کوٹ',
    titleRoman: 'Wasket & Coat / Sherwani',
    fields: [
      MeasurementMatrixField(
        key: 'Wasket Lambai',
        labelRoman: 'Wasket Lambai',
        labelUrdu: 'واسکٹ لمبائی',
        legacyKeys: ['Wasket Lambai', 'Wasket'],
      ),
      MeasurementMatrixField(
        key: 'Coat Lambai',
        labelRoman: 'Coat Lambai',
        labelUrdu: 'کوٹ لمبائی',
        legacyKeys: ['Coat Lambai', 'Coat Length'],
      ),
      MeasurementMatrixField(
        key: 'Coat Chest',
        labelRoman: 'Chest',
        labelUrdu: 'سینہ',
        legacyKeys: ['Coat Chest'],
      ),
      MeasurementMatrixField(
        key: 'Cross Back',
        labelRoman: 'Cross Back',
        labelUrdu: 'کراس بیک',
        legacyKeys: ['Cross Back'],
      ),
    ],
  ),
];

const measurementNotesKey = 'Tafseel';

List<MeasurementMatrixField> get allMeasurementMatrixFields => [
      for (final category in measurementMatrixCategories) ...category.fields,
    ];

String? matrixKeyForLegacy(String legacyKey) {
  for (final field in allMeasurementMatrixFields) {
    if (field.key == legacyKey || field.legacyKeys.contains(legacyKey)) {
      return field.key;
    }
  }
  return null;
}

const _notesKeys = {'Tafseel', 'Tafseil', 'Notes'};

bool isMeasurementNotesKey(String key) =>
    key == measurementNotesKey || _notesKeys.contains(key);

/// Urdu label for a stored measurement key (matrix + legacy keys).
String measurementDisplayLabelUrdu(String storageKey) {
  if (isMeasurementNotesKey(storageKey)) return 'تفصیل';

  final canonical = matrixKeyForLegacy(storageKey) ?? storageKey;
  for (final field in allMeasurementMatrixFields) {
    if (field.key == canonical) return field.labelUrdu;
  }
  return storageKey;
}

/// Numeric/display fields only — excludes notes.
Map<String, String> measurementNumericFields(Map<String, String> fields) {
  return Map.fromEntries(
    fields.entries.where(
      (e) => e.value.isNotEmpty && !isMeasurementNotesKey(e.key),
    ),
  );
}

String? measurementNotesValue(Map<String, String> fields) {
  for (final entry in fields.entries) {
    if (isMeasurementNotesKey(entry.key) && entry.value.trim().isNotEmpty) {
      return entry.value.trim();
    }
  }
  return null;
}
