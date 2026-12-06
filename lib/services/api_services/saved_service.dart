
import 'package:tastetogether/models/main_application/savedapimodel/saved_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class SavedService {
  /// GET /api/saved?type=all&page=1&limit=20
  ///
  /// Supported types: all, restaurant, dish.
  Future<SavedItemsResponse> getSaved({
    String type = 'all',
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.saved,
      query: {
        'type': type,
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );

    return SavedItemsResponse.fromJson(
      response as Map<String, dynamic>,
    );
  }
}
