import 'package:tastetogether/models/main_application/feedapimodels/homefeed_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class HomeFeedService {
  Future<HomeFeedResponse> getHomeFeed({
    String tab = 'community',
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.homeFeed,
      query: {'tab': tab, 'page': page.toString(), 'limit': limit.toString()},
    );

    return HomeFeedResponse.fromJson(response as Map<String, dynamic>);
  }
}
