import 'package:get/get.dart';

class SavedStateStore extends GetxService {
  static SavedStateStore get to => Get.isRegistered<SavedStateStore>()
      ? Get.find<SavedStateStore>()
      : Get.put(SavedStateStore(), permanent: true);

  final RxMap<String, bool> restaurants = <String, bool>{}.obs;
  final RxMap<String, bool> dishes = <String, bool>{}.obs;

  bool? restaurantState(String id) => restaurants[id];
  bool? dishState(String id) => dishes[id];

  void setRestaurant(String id, bool saved) {
    if (id.isEmpty) return;
    restaurants[id] = saved;
  }

  void setDish(String id, bool saved) {
    if (id.isEmpty) return;
    dishes[id] = saved;
  }

  void clear() {
    restaurants.clear();
    dishes.clear();
  }
}
