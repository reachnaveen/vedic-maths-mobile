import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/curriculum_models.dart';

class CurriculumRepository {
  CurriculumData? _cachedCurriculum;
  final Map<String, MethodDetail> _methodCache = {};

  Future<CurriculumData> loadCurriculum() async {
    if (_cachedCurriculum != null) return _cachedCurriculum!;
    final raw = await rootBundle.loadString('assets/data/curriculum.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _cachedCurriculum = CurriculumData.fromJson(decoded);
    return _cachedCurriculum!;
  }

  Future<MethodDetail> loadMethod(MethodMeta meta) async {
    if (_methodCache.containsKey(meta.id)) {
      return _methodCache[meta.id]!;
    }
    final assetPath = meta.jsonPath.startsWith('assets/')
        ? meta.jsonPath
        : 'assets/${meta.jsonPath}';
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final detail = MethodDetail.fromJson(decoded);
    _methodCache[meta.id] = detail;
    return detail;
  }
}
