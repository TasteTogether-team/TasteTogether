
class DishSaveModel {
  final bool isSaved;

  DishSaveModel({
    required this.isSaved,
  });

  factory DishSaveModel.fromJson(Map<String, dynamic> json) {
    return DishSaveModel(
      isSaved: json['isSaved'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isSaved': isSaved,
    };
  }
}
