import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../enums/service_type.dart';
import '../models/player_model.dart';

class StorageService {
  static const _tutorialCompletedKey = 'tutorial_completed';
  static const _playerDataKey = 'player_data_v1';

  Future<PlayerModel> loadPlayer() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final rawData = preferences.getString(_playerDataKey);
      if (rawData == null) {
        return PlayerModel();
      }
      final json = jsonDecode(rawData);
      if (json is! Map<String, Object?>) {
        return PlayerModel();
      }
      return PlayerModel(
        totalCoins: _readInt(json['totalCoins']),
        highestUnlockedLevel: _readInt(
          json['highestUnlockedLevel'],
          fallback: 1,
        ),
        highScores: _readIntMap(json['highScores']),
        stars: _readIntMap(json['stars']),
        facilityLevels: _readFacilityLevels(json['facilityLevels']),
        isMusicEnabled: _readBool(json['musicEnabled'], fallback: true),
        isSoundEffectEnabled: _readBool(json['soundEnabled'], fallback: true),
        isVibrationEnabled: _readBool(json['vibrationEnabled'], fallback: true),
        levelsPlayed: _readInt(json['levelsPlayed']),
        totalCatsServed: _readInt(json['totalCatsServed']),
      );
    } catch (_) {
      return PlayerModel();
    }
  }

  Future<bool> savePlayer(PlayerModel player) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final data = <String, Object>{
        'totalCoins': player.totalCoins,
        'highestUnlockedLevel': player.highestUnlockedLevel,
        'highScores': _stringKeyMap(player.highScores),
        'stars': _stringKeyMap(player.stars),
        'facilityLevels': {
          for (final entry in player.facilityLevels.entries)
            entry.key.name: entry.value,
        },
        'musicEnabled': player.isMusicEnabled,
        'soundEnabled': player.isSoundEffectEnabled,
        'vibrationEnabled': player.isVibrationEnabled,
        'levelsPlayed': player.levelsPlayed,
        'totalCatsServed': player.totalCatsServed,
      };
      return preferences.setString(_playerDataKey, jsonEncode(data));
    } catch (_) {
      return false;
    }
  }

  Future<bool> isTutorialCompleted() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_tutorialCompletedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setTutorialCompleted(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.setBool(_tutorialCompletedKey, value);
    } catch (_) {
      return false;
    }
  }

  static int _readInt(Object? value, {int fallback = 0}) {
    return value is int ? value : fallback;
  }

  static bool _readBool(Object? value, {required bool fallback}) {
    return value is bool ? value : fallback;
  }

  static Map<int, int> _readIntMap(Object? value) {
    if (value is! Map<String, Object?>) {
      return {};
    }
    final result = <int, int>{};
    for (final entry in value.entries) {
      final key = int.tryParse(entry.key);
      if (key != null && entry.value is int) {
        result[key] = entry.value! as int;
      }
    }
    return result;
  }

  static Map<ServiceType, int> _readFacilityLevels(Object? value) {
    if (value is! Map<String, Object?>) {
      return {};
    }
    final result = <ServiceType, int>{};
    for (final type in ServiceType.values) {
      final level = value[type.name];
      if (level is int) {
        result[type] = level.clamp(1, 3);
      }
    }
    return result;
  }

  static Map<String, int> _stringKeyMap(Map<int, int> value) {
    return {for (final entry in value.entries) '${entry.key}': entry.value};
  }
}
