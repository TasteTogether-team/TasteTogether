

class RestaurantSaveModel {
  final bool isSaved;

  RestaurantSaveModel({
    required this.isSaved,
  });

  factory RestaurantSaveModel.fromJson(Map<String, dynamic> json) {
    return RestaurantSaveModel(
      isSaved: json['isSaved'] == true,
    );
  }
}
