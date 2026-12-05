import 'package:get/get.dart';

/// Ek hi jagah saved/bookmark state.
///
/// Restaurant, Dish aur Saved viewmodels yehi store use karte hain, taake
/// kisi bhi screen par save/unsave karne se baqi screens (Explore, Search,
/// Restaurant, Dish, Saved tab) mein bookmark ek jaisa rahe.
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

  /// Logout par sab saaf.
  void clear() {
    restaurants.clear();
    dishes.clear();
  }
}
