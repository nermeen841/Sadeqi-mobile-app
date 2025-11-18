// lib/services/backend_service.dart
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:myfriend_mobile/main.dart';
import 'package:myfriend_mobile/models/prayer_settings_dto.dart';
import 'package:myfriend_mobile/models/prayer_times_dto.dart';
import 'package:myfriend_mobile/utils/cache_String.dart';
import 'package:myfriend_mobile/utils/cache_service.dart';

class BackendService {
  static const String baseUrl = 'https://api.sadiqi.me/api';
  static final BackendService _instance = BackendService._internal();

  factory BackendService() => _instance;
  BackendService._internal();

  Future<PrayerSettingsDTO> getPrayerSettings(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/settings'),
        headers: {
          'Accept': 'application/json',
          'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
          'x-device-token': CacheService.getData(
            key: CacheStrings.firebaseToken,
          ),
        },
      );
      log(response.body);
      if (response.statusCode == 200) {
        log(response.body);
        return PrayerSettingsDTO.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load prayer settings');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<void> updatePrayerSettings(
    String userId,
    PrayerSettingsDTO settings,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/settings'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
          'x-device-token': CacheService.getData(
            key: CacheStrings.firebaseToken,
          ),
        },
        body: json.encode(settings.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update prayer settings');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<PrayerTimesDTO> getPrayerTimes(String userId) async {
    final String formatted = DateFormat('yyyy-MM-dd').format(DateTime.now());

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/prayer/times?country=$countryCode&date=$formatted'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return PrayerTimesDTO.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load prayer times');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
