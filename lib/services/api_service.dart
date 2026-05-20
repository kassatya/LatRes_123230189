import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ApiService {
  static const String _baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  static String _getEndpoint(String type) {
    switch (type) {
      case 'News':
        return 'articles';
      case 'Blog':
        return 'blogs';
      case 'Report':
        return 'reports';
      default:
        return 'articles';
    }
  }

  static Future<List<ArticleModel>> fetchList(String type,
      {int limit = 10}) async {
    final endpoint = _getEndpoint(type);
    final url = Uri.parse('$_baseUrl/$endpoint/?limit=$limit');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((item) => ArticleModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal memuat data $type');
    }
  }

  static Future<ArticleModel> fetchDetail(String type, int id) async {
    final endpoint = _getEndpoint(type);
    final url = Uri.parse('$_baseUrl/$endpoint/$id/');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return ArticleModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal memuat detail');
    }
  }
}
