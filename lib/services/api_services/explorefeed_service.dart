
import 'package:tastetogether/models/main_application/feedapimodels/explorefeed_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class ExploreFeedService {
  Future<ExploreFeedResponse> getExploreFeed() async {
    final response = await ApiClient.get(
      ApiEndpoints.exploreFeed,
    );

    return ExploreFeedResponse.fromJson(
      response as Map<String, dynamic>,
    );
  }
}
