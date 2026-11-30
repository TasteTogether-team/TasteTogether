class ApiEndpoints {
  static const String baseUrl = 'https://tastetogether-backend.vercel.app';

  static const String signup = '/api/auth/signup';
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';

  static const String myProfile = '/api/users/me';

  static String user(String otherUserId) => '/api/users/$otherUserId';

  static String userReviews(String otherUserId) =>
      '/api/users/$otherUserId/reviews';

  static String userFollowers(String otherUserId) =>
      '/api/users/$otherUserId/followers';

  static String userFollowing(String otherUserId) =>
      '/api/users/$otherUserId/following';

  static String followUser(String otherUserId) =>
      '/api/users/$otherUserId/follow';

  static String unfollowUser(String otherUserId) =>
      '/api/users/$otherUserId/follow';

  static const String homeFeed = '/api/feed/home';
  static const String exploreFeed = '/api/feed/explore';

  static const String restaurants = '/api/restaurants';

  static String restaurantById(String id) => '/api/restaurants/$id';

  static String restaurantReviews(String id) => '/api/restaurants/$id/reviews';

  static String restaurantDishes(String id) => '/api/restaurants/$id/dishes';

  static String saveRestaurant(String id) => '/api/restaurants/$id/save';

  static const String trendingDishes = '/api/dishes/trending';

  static String dishById(String dishId) => '/api/dishes/$dishId';

  static String dishReviews(String dishId) => '/api/dishes/$dishId/reviews';

  static String saveDish(String dishId) => '/api/dishes/$dishId/save';

  static const String reviews = '/api/reviews';

  static String reviewById(String reviewId) => '/api/reviews/$reviewId';

  static String likeReview(String reviewId) => '/api/reviews/$reviewId/like';

  static String reviewComments(String reviewId) =>
      '/api/reviews/$reviewId/comments';

  static String commentById(String commentId) => '/api/comments/$commentId';

  static String likeComment(String commentId) =>
      '/api/comments/$commentId/like';

  static const String search = '/api/search';
  static const String saved = '/api/saved';

  static const String notifications = '/api/notifications';

  static String markNotificationRead(String notificationId) =>
      '/api/notifications/$notificationId/read';

  static const String markAllNotificationsRead = '/api/notifications/read-all';

  static const String notificationPrefs = '/api/notifications/prefs';
}
