class ApiEndpoints {
  static const String baseUrl = 'https://tastetogether-backend.vercel.app';

  // Authentication
  static const String signup = '/api/auth/signup';
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';

  // My Profile
  static const String myProfile = '/api/users/me';

  // Other User Profile
  static String user(String otherUserId) => '/api/users/$otherUserId';

  // Other User Reviews
  static String userReviews(String otherUserId) =>
      '/api/users/$otherUserId/reviews';

  // Other User Followers
  static String userFollowers(String otherUserId) =>
      '/api/users/$otherUserId/followers';

  // Other User Following
  static String userFollowing(String otherUserId) =>
      '/api/users/$otherUserId/following';

  // Follow Other User
  static String followUser(String otherUserId) =>
      '/api/users/$otherUserId/follow';

  // Unfollow Other User
  static String unfollowUser(String otherUserId) =>
      '/api/users/$otherUserId/follow';

  // Home and Explore
  static const String homeFeed = '/api/feed/home';
  static const String exploreFeed = '/api/feed/explore';

  // Restaurants
  static const String restaurants = '/api/restaurants';

  static String restaurantById(String id) => '/api/restaurants/$id';

  static String restaurantReviews(String id) => '/api/restaurants/$id/reviews';

  static String restaurantDishes(String id) => '/api/restaurants/$id/dishes';

  static String saveRestaurant(String id) => '/api/restaurants/$id/save';

  // Dishes
  static const String trendingDishes = '/api/dishes/trending';

  static String dishById(String dishId) => '/api/dishes/$dishId';

  static String dishReviews(String dishId) => '/api/dishes/$dishId/reviews';

  static String saveDish(String dishId) => '/api/dishes/$dishId/save';

  // Reviews
  static const String reviews = '/api/reviews';

  static String reviewById(String reviewId) => '/api/reviews/$reviewId';

  static String likeReview(String reviewId) => '/api/reviews/$reviewId/like';

  // Comments
  static String reviewComments(String reviewId) =>
      '/api/reviews/$reviewId/comments';

  static String commentById(String commentId) => '/api/comments/$commentId';

  static String likeComment(String commentId) =>
      '/api/comments/$commentId/like';

  // Search and Saved
  static const String search = '/api/search';
  static const String saved = '/api/saved';

  // Notifications
  static const String notifications = '/api/notifications';

  static String markNotificationRead(String notificationId) =>
      '/api/notifications/$notificationId/read';

  static const String markAllNotificationsRead = '/api/notifications/read-all';

  static const String notificationPrefs = '/api/notifications/prefs';
}
