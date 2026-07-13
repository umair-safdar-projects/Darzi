// Per-order styling options — decoupled from customer physical measurements.

const orderSuitTypeOptions = [
  'Shalwar Kameez',
  'Pant Shirt',
  'Coat Suit',
  'Sherwani',
  'Kurta Shalwar',
  'Waistcoat 3-Piece',
];

const orderShirtStyleOptions = [
  'Plain',
  'Fancy',
  'Band Collar',
  'Open Front',
];

const orderCuffDesignOptions = [
  'Standard',
  'French Cuff',
  'Button Cuff',
  'Plain Hem',
  'Designer',
];

const orderPocketDetailOptions = [
  'Side Pocket',
  'Chest Pocket',
  'Both Pockets',
  'No Pocket',
  'Hidden Pocket',
];

const orderPocketDesignOptions = [
  'Flap',
  'Welt',
  'Patch',
  'Jetted',
  'Slanted',
  'Custom',
];

/// Keys that belong on [OrderModel], not customer measurements.
const orderStyleFieldKeys = {
  'Suit Type',
  'SuitType',
  'Shirt Style',
  'Qameez Style',
  'Shirt Style Plain',
  'Waistcoat 3pc',
  'Waistcoat 3-Piece',
  '3 Piece Waistcoat',
  'Pocket Details',
  'Button Count',
  'Cuff Design',
  'Pocket Design',
};

bool isOrderStyleFieldKey(String key) {
  if (orderStyleFieldKeys.contains(key)) return true;
  final canonical = key.trim();
  return orderStyleFieldKeys.any((k) => k.toLowerCase() == canonical.toLowerCase());
}

/// Receipt / display labels for order styling fields.
const orderStyleDisplayLabels = {
  'Suit Type': ('سوٹ', 'Suit Type'),
  'Shirt Style': ('قمیض سادگی', 'Shirt Style'),
  'Waistcoat': ('واسکٹ', 'Waistcoat'),
  'Pocket Detail': ('پاکٹ تفصیل', 'Pocket Detail'),
  'Button Count': ('بٹن تعداد', 'Button Count'),
  'Cuff Design': ('کف ڈیزائن', 'Cuff Design'),
  'Pocket Design': ('پاکٹ ڈیزائن', 'Pocket Design'),
};
