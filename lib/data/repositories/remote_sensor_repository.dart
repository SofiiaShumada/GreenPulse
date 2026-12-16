import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/api_client.dart';
import '../../domain/models/sensor_model.dart';
import '../../domain/repositories/i_sensor_repository.dart';
import '../models/sensor_dto.dart';

class RemoteSensorRepository implements ISensorRepository {
  static const String _cacheKey = 'cached_sensors_v1';
  static const String _dirtyKey = 'sensors_locally_modified_v1';
  final ApiClient _apiClient;

  RemoteSensorRepository(this._apiClient);

  @override
  Future<List<SensorModel>> getSensors({bool forceRemote = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final isLocallyModified = prefs.getBool(_dirtyKey) ?? false;

    if (isLocallyModified && !forceRemote) {
      final cached = await _loadFromCache();
      if (cached.isNotEmpty) return cached;
    }

    try {
      final rawData = await _apiClient.get('/todos?_limit=6');
      final list = (rawData as List<dynamic>)
          .map((item) => SensorDto.fromApiJson(item as Map<String, dynamic>))
          .toList();

      await _saveToCache(list);
      await prefs.setBool(_dirtyKey, false);
      return list.map((dto) => dto.toDomain()).toList();
    } catch (_) {
      final cached = await _loadFromCache();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<void> addSensor(SensorModel sensor) async {
    final current = await _loadFromCache();
    current.add(sensor);
    await _saveDomainList(current);
  }

  @override
  Future<void> updateSensor(SensorModel sensor) async {
    final current = await _loadFromCache();
    final idx = current.indexWhere((s) => s.id == sensor.id);
    if (idx != -1) {
      current[idx] = sensor;
      await _saveDomainList(current);
    }
  }

  @override
  Future<void> deleteSensor(String id) async {
    final current = await _loadFromCache();
    current.removeWhere((s) => s.id == id);
    await _saveDomainList(current);
  }

  Future<void> _saveToCache(List<SensorDto> dtos) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(dtos.map((e) => e.toJson()).toList());
    await prefs.setString(_cacheKey, encoded);
  }

  Future<void> _saveDomainList(List<SensorModel> sensors) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dirtyKey, true);
    final dtos = sensors.map(SensorDto.fromDomain).toList();
    await _saveToCache(dtos);
  }

  Future<List<SensorModel>> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (e) => SensorDto.fromCacheJson(e as Map<String, dynamic>).toDomain(),
        )
        .toList();
  }
}
