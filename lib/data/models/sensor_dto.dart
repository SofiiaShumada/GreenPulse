import '../../domain/models/sensor_model.dart';

class SensorDto {
  final String id;
  final String name;
  final String zone;
  final int moisturePercent;
  final bool isPumpActive;

  SensorDto({
    required this.id,
    required this.name,
    required this.zone,
    required this.moisturePercent,
    required this.isPumpActive,
  });

  factory SensorDto.fromApiJson(Map<String, dynamic> json) {
    final numericId = (json['id'] as num?)?.toInt() ?? 1;
    return SensorDto(
      id: numericId.toString(),
      name: (json['title'] as String?) ?? 'Датчик #$numericId',
      zone: 'Сектор ${(numericId % 4) + 1}',
      moisturePercent: 35 + (numericId * 7) % 50,
      isPumpActive: (json['completed'] as bool?) ?? false,
    );
  }

  factory SensorDto.fromCacheJson(Map<String, dynamic> json) => SensorDto(
        id: json['id'] as String,
        name: json['name'] as String,
        zone: json['zone'] as String,
        moisturePercent: (json['moisturePercent'] as num).toInt(),
        isPumpActive: json['isPumpActive'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'zone': zone,
        'moisturePercent': moisturePercent,
        'isPumpActive': isPumpActive,
      };

  SensorModel toDomain() => SensorModel(
        id: id,
        name: name,
        zone: zone,
        moisturePercent: moisturePercent,
        isPumpActive: isPumpActive,
      );

  factory SensorDto.fromDomain(SensorModel m) => SensorDto(
        id: m.id,
        name: m.name,
        zone: m.zone,
        moisturePercent: m.moisturePercent,
        isPumpActive: m.isPumpActive,
      );
}