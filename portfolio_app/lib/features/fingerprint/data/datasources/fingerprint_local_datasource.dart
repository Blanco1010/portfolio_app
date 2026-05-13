import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/fingerprint_model.dart';

/// Local datasource — Single Responsibility: persist/retrieve fingerprint data.
abstract interface class FingerprintLocalDatasource {
  Future<List<FingerprintModel>> getAll();
  Future<void> saveAll(List<FingerprintModel> fingerprints);
}

class FingerprintLocalDatasourceImpl implements FingerprintLocalDatasource {
  static const String _storageKey = 'fingerprints_data';

  @override
  Future<List<FingerprintModel>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_storageKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((item) => FingerprintModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveAll(List<FingerprintModel> fingerprints) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(fingerprints.map((f) => f.toJson()).toList());
    await prefs.setString(_storageKey, json);
  }
}
