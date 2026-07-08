/// Input kind for Naap Wizard fields.
enum MeasurementFieldKind {
  numeric,
  text,
  select,
  toggle,
}

/// Structured measurement matrix — mirrors physical tailor paper slips.
class MeasurementMatrixField {
  const MeasurementMatrixField({
    required this.key,
    required this.labelRoman,
    required this.labelUrdu,
    this.kind = MeasurementFieldKind.numeric,
    this.options = const [],
    this.fullWidth = false,
    this.legacyKeys = const [],
  });

  final String key;
  final String labelRoman;
  final String labelUrdu;
  final MeasurementFieldKind kind;
  final List<String> options;
  final bool fullWidth;

  /// Older saved keys mapped into this field on load.
  final List<String> legacyKeys;
}

class MeasurementMatrixCategory {
  const MeasurementMatrixCategory({
    required this.id,
    required this.titleUrdu,
    required this.titleRoman,
    required this.fields,
    this.collapsible = false,
    this.initiallyExpanded = true,
  });

  final String id;
  final String titleUrdu;
  final String titleRoman;
  final List<MeasurementMatrixField> fields;
  final bool collapsible;
  final bool initiallyExpanded;
}

const suitTypeOptions = [
  'Shalwar Kameez',
  'Pant Shirt',
  'Coat Suit',
  'Sherwani',
  'Kurta Shalwar',
  'Waistcoat 3-Piece',
];

const shirtStyleOptions = [
  'Plain',
  'Fancy',
  'Band Collar',
  'Open Front',
];

const measurementMatrixCategories = [
  MeasurementMatrixCategory(
    id: 'suit_config',
    titleUrdu: 'سوٹ کی ترتیب',
    titleRoman: 'Suit Configuration',
    fields: [
      MeasurementMatrixField(
        key: 'Suit Type',
        labelRoman: 'Suit Type',
        labelUrdu: 'سوٹ',
        kind: MeasurementFieldKind.select,
        options: suitTypeOptions,
        fullWidth: true,
        legacyKeys: ['SuitType'],
      ),
    ],
  ),
  MeasurementMatrixCategory(
    id: 'qamis',
    titleUrdu: 'قمیض / شرٹ',
    titleRoman: 'Qameez / Shirt',
    fields: [
      MeasurementMatrixField(
        key: 'Shirt Style',
        labelRoman: 'Shirt Style / Plain',
        labelUrdu: 'قمیض سادگی',
        kind: MeasurementFieldKind.select,
        options: shirtStyleOptions,
        fullWidth: true,
        legacyKeys: ['Qameez Style', 'Shirt Style Plain'],
      ),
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
        key: 'Kandha',
        labelRoman: 'Shoulder',
        labelUrdu: 'کندھا',
        legacyKeys: ['Shoulder', 'Kandha'],
      ),
      MeasurementMatrixField(
        key: 'Bazu',
        labelRoman: 'Bazu',
        labelUrdu: 'بازو',
        legacyKeys: ['Aasteen', 'Bazoo', 'Sleeves'],
      ),
      MeasurementMatrixField(
        key: 'Moora',
        labelRoman: 'Moora / Armhole',
        labelUrdu: 'موڑا',
        legacyKeys: ['Armhole', 'Modha'],
      ),
      MeasurementMatrixField(
        key: 'Kalai',
        labelRoman: 'Kalai / Wrist',
        labelUrdu: 'کلائی',
        legacyKeys: ['Wrist', 'Kalai'],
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
      MeasurementMatrixField(
        key: 'Hip',
        labelRoman: 'Hip',
        labelUrdu: 'ہپ',
        legacyKeys: ['Hips'],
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
        key: 'Kuch',
        labelRoman: 'Crotch / Rise',
        labelUrdu: 'کچھ',
        legacyKeys: ['Crotch', 'Inseam Pitch', 'Rise'],
      ),
      MeasurementMatrixField(
        key: 'Thaani',
        labelRoman: 'Thigh / Thaani',
        labelUrdu: 'تھانی',
        legacyKeys: ['Thigh'],
      ),
      MeasurementMatrixField(
        key: 'Gorda',
        labelRoman: 'Knee / Gorda',
        labelUrdu: 'گوڈا',
        legacyKeys: ['Knee', 'Goda'],
      ),
      MeasurementMatrixField(
        key: 'Seat',
        labelRoman: 'Seat',
        labelUrdu: 'سیٹ',
        legacyKeys: ['Shalwar Seat'],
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
    titleUrdu: 'واسکٹ / کوٹ / شیروانی',
    titleRoman: 'Coat & Sherwani',
    fields: [
      MeasurementMatrixField(
        key: 'Waistcoat 3pc',
        labelRoman: 'Waistcoat (3-Piece)',
        labelUrdu: 'واسکٹ (3pc)',
        kind: MeasurementFieldKind.toggle,
        fullWidth: true,
        legacyKeys: ['Waistcoat 3-Piece', '3 Piece Waistcoat'],
      ),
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
        key: 'Sherwani Lambai',
        labelRoman: 'Sherwani Lambai',
        labelUrdu: 'شیروانی لمبائی',
        legacyKeys: ['Sherwani Length'],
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
      MeasurementMatrixField(
        key: 'Samna Remal',
        labelRoman: 'Samna Remal',
        labelUrdu: 'سامنا رمول',
        legacyKeys: ['Front Remal', 'Samna Rumal'],
      ),
      MeasurementMatrixField(
        key: 'Back Remal',
        labelRoman: 'Back Remal',
        labelUrdu: 'بیک رمول',
        legacyKeys: ['Back Rumal'],
      ),
    ],
  ),
  MeasurementMatrixCategory(
    id: 'design_specs',
    titleUrdu: 'ڈیزائن کی تفصیلات',
    titleRoman: 'Design Detail Specs',
    collapsible: true,
    initiallyExpanded: false,
    fields: [
      MeasurementMatrixField(
        key: 'Cuff Length',
        labelRoman: 'Cuff Length',
        labelUrdu: 'کف لمبائی',
        legacyKeys: ['Kaf Lambai'],
      ),
      MeasurementMatrixField(
        key: 'Cuff Width',
        labelRoman: 'Cuff Width',
        labelUrdu: 'کف چوڑائی',
        legacyKeys: ['Kaf Chorai'],
      ),
      MeasurementMatrixField(
        key: 'Pocket Length',
        labelRoman: 'Pocket Length',
        labelUrdu: 'پاکٹ لمبائی',
        legacyKeys: ['Pocket Lambai'],
      ),
      MeasurementMatrixField(
        key: 'Pocket Width',
        labelRoman: 'Pocket Width',
        labelUrdu: 'پاکٹ چوڑائی',
        legacyKeys: ['Pocket Chorai'],
      ),
      MeasurementMatrixField(
        key: 'Pocket Details',
        labelRoman: 'Pocket Details',
        labelUrdu: 'پاکٹس',
        kind: MeasurementFieldKind.text,
        fullWidth: true,
      ),
      MeasurementMatrixField(
        key: 'Button Count',
        labelRoman: 'Button Count',
        labelUrdu: 'بٹن تعداد',
        kind: MeasurementFieldKind.numeric,
      ),
      MeasurementMatrixField(
        key: 'Cuff Design',
        labelRoman: 'Cuff Design',
        labelUrdu: 'کف ڈیزائننگ',
        kind: MeasurementFieldKind.text,
        fullWidth: true,
      ),
      MeasurementMatrixField(
        key: 'Pocket Design',
        labelRoman: 'Pocket Design',
        labelUrdu: 'پاکٹ ڈیزائننگ',
        kind: MeasurementFieldKind.text,
        fullWidth: true,
      ),
    ],
  ),
];

const measurementNotesKey = 'Tafseel';

const toggleYesValue = 'Yes';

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

bool isToggleFieldValueTrue(String? value) {
  if (value == null) return false;
  final normalized = value.trim().toLowerCase();
  return normalized == 'yes' ||
      normalized == 'ha' ||
      normalized == 'han' ||
      normalized == 'true' ||
      normalized == '1';
}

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
