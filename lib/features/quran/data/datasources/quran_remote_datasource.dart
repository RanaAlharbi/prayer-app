import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ayah_model.dart';
import '../models/surah_model.dart';

abstract class QuranRemoteDataSource {
  Future<List<SurahModel>> getSurahs();
  Future<List<AyahModel>> getSurahAyahs(int number);
}

class QuranRemoteDataSourceImpl implements QuranRemoteDataSource {
  static const _base = 'https://api.alquran.cloud/v1';

  @override
  Future<List<SurahModel>> getSurahs() async {
    final response = await http
        .get(Uri.parse('$_base/surah'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = (jsonDecode(response.body)['data'] as List);
      return data.map((s) => SurahModel.fromJson(s as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load surah list (${response.statusCode})');
  }

  @override
  Future<List<AyahModel>> getSurahAyahs(int number) async {
    final response = await http
        .get(Uri.parse('$_base/surah/$number/editions/quran-uthmani,en.asad'))
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final editions = jsonDecode(response.body)['data'] as List;
      final arabicAyahs = (editions[0]['ayahs'] as List).cast<Map<String, dynamic>>();
      final translAyahs = (editions[1]['ayahs'] as List).cast<Map<String, dynamic>>();
      return List.generate(
        arabicAyahs.length,
        (i) => AyahModel.fromEditions(
          arabicJson: arabicAyahs[i],
          translationJson: translAyahs[i],
        ),
      );
    }
    throw Exception('Failed to load surah $number (${response.statusCode})');
  }
}
