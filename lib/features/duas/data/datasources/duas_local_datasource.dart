import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/dua_model.dart';

abstract class DuasLocalDataSource {
  Future<List<DuaModel>> getDuas({String? category});
  Future<List<String>> getCategories();
}

class DuasLocalDataSourceImpl implements DuasLocalDataSource {
  List<DuaModel>? _cache;

  Future<List<DuaModel>> _loadAll() async {
    if (_cache != null) return _cache!;
    final jsonStr = await rootBundle.loadString('assets/data/duas.json');
    final List<dynamic> list = json.decode(jsonStr) as List<dynamic>;
    _cache = list.map((e) => DuaModel.fromJson(e as Map<String, dynamic>)).toList();
    return _cache!;
  }

  @override
  Future<List<DuaModel>> getDuas({String? category}) async {
    final all = await _loadAll();
    if (category == null) return all;
    return all.where((d) => d.category == category).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  @override
  Future<List<String>> getCategories() async {
    final all = await _loadAll();
    return all.map((d) => d.category).toSet().toList();
  }
}
