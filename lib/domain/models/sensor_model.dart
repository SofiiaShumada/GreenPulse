class SensorModel {
  const SensorModel({
    required this.id,
    required this.name,
    required this.zone,
    required this.moisturePercent,
    required this.isPumpActive,
  });

  final String id;
  final String name;
  final String zone;
  final int moisturePercent;
  final bool isPumpActive;

  SensorModel copyWith({
    String? id,
    String? name,
    String? zone,
    int? moisturePercent,
    bool? isPumpActive,
  }) {
    return SensorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      zone: zone ?? this.zone,
      moisturePercent: moisturePercent ?? this.moisturePercent,
      isPumpActive: isPumpActive ?? this.isPumpActive,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'zone': zone,
      'moisturePercent': moisturePercent,
      'isPumpActive': isPumpActive,
    };
  }

  factory SensorModel.fromJson(Map<String, dynamic> json) {
    return SensorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      zone: json['zone'] as String,
      moisturePercent: json['moisturePercent'] as int,
      isPumpActive: json['isPumpActive'] as bool,
    );
  }
}
