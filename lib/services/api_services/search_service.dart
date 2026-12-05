import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class SearchService {
  /// GET /api/search?q=taco&type=all&sort=best_match
  Future<SearchResponseModel> search({
    required String query,
    String type = 'all',
    String sort = 'best_match',
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.search,
      query: {
        'q': query,
        'type': type,
        'sort': sort,
      },
    );

    return SearchResponseModel.fromJson(
      response as Map<String, dynamic>,
    );
  }
}
