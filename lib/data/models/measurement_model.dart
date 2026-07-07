import 'package:hive/hive.dart';

part 'measurement_model.g.dart';

@HiveType(typeId: 2)
class MeasurementModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String customerId;

  @HiveField(2)
  double length = 0.0; // Lambaai

  @HiveField(3)
  double chest = 0.0; // Chaati

  @HiveField(4)
  double waist = 0.0; // Kamar

  @HiveField(5)
  double shoulder = 0.0; // Teera

  @HiveField(6)
  double sleeves = 0.0; // Aastin

  @HiveField(7)
  double collar = 0.0; // Gala/Collar

  @HiveField(8)
  double gheera = 0.0; // Daman/Gheera

  @HiveField(9)
  double shalwarLength = 0.0;

  @HiveField(10)
  double shalwarMori = 0.0;

  @HiveField(11)
  String? fabricImagePath;

  @HiveField(12)
  String? designImagePath;

  @HiveField(13)
  DateTime? lastUpdated;

  @HiveField(14)
  bool isSynced = false;

  @HiveField(15)
  Map<String, String> customFields = {};

  /// Returns custom fields when present, otherwise legacy fixed fields.
  Map<String, String> get displayFields {
    if (customFields.isNotEmpty) return Map.unmodifiable(customFields);

    final fields = <String, String>{};
    void addIfSet(String label, double value) {
      if (value > 0) {
        fields[label] = value == value.truncateToDouble()
            ? value.toInt().toString()
            : value.toString();
      }
    }

    addIfSet('Lambaai', length);
    addIfSet('Chaati', chest);
    addIfSet('Kamar', waist);
    addIfSet('Teera', shoulder);
    addIfSet('Aasteen', sleeves);
    addIfSet('Gala', collar);
    addIfSet('Daman', gheera);
    addIfSet('Shalwar', shalwarLength);
    addIfSet('Mori', shalwarMori);
    return fields;
  }
}

