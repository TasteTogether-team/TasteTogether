import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// Default title of a success snackbar
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// Default title of an error snackbar
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Title of error snackbars
  ///
  /// In en, this message translates to:
  /// **'Oops'**
  String get oops;

  /// Retry button label on error states
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Link that opens the full list of a section
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// Cancel button in sheets
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete confirm button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Filter chip: everything
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Tooltip of the back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Label for a photo
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// Button to add a photo to a review
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// Badge on a search/saved result that is a dish
  ///
  /// In en, this message translates to:
  /// **'Dish'**
  String get dish;

  /// Filter chip: dishes
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get dishes;

  /// Label for a restaurant
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurant;

  /// Filter chip: restaurants
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// Heading / stat label for reviews
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// Stat label for followers
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// Tab / stat / button for people you follow
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// Follow button
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// Home feed tab: everyone's posts
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// Community filter chip
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trending;

  /// Community filter chip and notifications section
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// Notifications section for older items
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// Title of the save-dish snackbar
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Comments screen title / preference label
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// Preference label for likes
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get likes;

  /// Preference label for saves
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get saves;

  /// Email field label / preference section
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Example text inside email fields
  ///
  /// In en, this message translates to:
  /// **'you@email.com'**
  String get emailHint;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Settings title / tooltip
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Reply button under a comment
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// Badge on the review author's own replies
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get emailInvalid;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Username is required.'**
  String get usernameRequired;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Username must contain at least 3 characters.'**
  String get usernameMinLength;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 8 characters.'**
  String get passwordMinLength;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Reset token is required.'**
  String get resetTokenRequired;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get confirmPasswordPrompt;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// Success snackbar after login
  ///
  /// In en, this message translates to:
  /// **'Login successful.'**
  String get loginSuccessful;

  /// Success snackbar after sign up
  ///
  /// In en, this message translates to:
  /// **'Your account has been created successfully.'**
  String get accountCreated;

  /// Success snackbar after forgot password
  ///
  /// In en, this message translates to:
  /// **'Password reset instructions have been sent.'**
  String get resetInstructionsSent;

  /// Success snackbar after reset password
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully.'**
  String get passwordUpdated;

  /// Shown when the login token expires
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// Generic fallback error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// Fallback when the server reply cannot be read
  ///
  /// In en, this message translates to:
  /// **'Invalid server response. Please try again.'**
  String get invalidServerResponse;

  /// Short fallback when the server reply cannot be read
  ///
  /// In en, this message translates to:
  /// **'Invalid server response.'**
  String get invalidServerResponseShort;

  /// Edit profile validation
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// Edit profile validation
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get usernameRequiredShort;

  /// Edit profile validation
  ///
  /// In en, this message translates to:
  /// **'Username cannot contain spaces'**
  String get usernameNoSpaces;

  /// Success snackbar after editing the profile
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// Network timeout message
  ///
  /// In en, this message translates to:
  /// **'Server response time out. Please try again.'**
  String get serverTimeout;

  /// No internet message
  ///
  /// In en, this message translates to:
  /// **'Internet connection error. Please check your connection.'**
  String get noInternet;

  /// Fallback for HTTP 400
  ///
  /// In en, this message translates to:
  /// **'Invalid request. Please check your input.'**
  String get errorBadRequest;

  /// Fallback for HTTP 401
  ///
  /// In en, this message translates to:
  /// **'Unauthorized. Please login again.'**
  String get errorUnauthorized;

  /// Fallback for HTTP 403
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errorForbidden;

  /// Fallback for HTTP 404
  ///
  /// In en, this message translates to:
  /// **'Requested resource not found.'**
  String get errorNotFound;

  /// Fallback for HTTP 422
  ///
  /// In en, this message translates to:
  /// **'Validation failed. Please check your input.'**
  String get errorValidation;

  /// Fallback for HTTP 500/502/503
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get errorServer;

  /// Forgot password title and link
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Forgot password subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter the email linked to your account and we\'\'ll send you a link to reset it.'**
  String get forgotPasswordSubtitle;

  /// Button on the forgot password screen
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// Text before the Log in link
  ///
  /// In en, this message translates to:
  /// **'Remembered it?'**
  String get rememberedIt;

  /// Log in button and link
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// Title after the reset link is sent
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get checkYourInbox;

  /// Snackbar title after the reset link is sent
  ///
  /// In en, this message translates to:
  /// **'Reset link sent'**
  String get resetLinkSent;

  /// Button on the inbox screen
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogIn;

  /// Link on the inbox screen
  ///
  /// In en, this message translates to:
  /// **'Have a reset code? Reset password'**
  String get haveResetCode;

  /// Resend link on the inbox screen
  ///
  /// In en, this message translates to:
  /// **'Didn\'\'t get it? Send again'**
  String get didntGetIt;

  /// Login title
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// Login subtitle
  ///
  /// In en, this message translates to:
  /// **'Log in to see what your friends are eating.'**
  String get loginSubtitle;

  /// Hint of the login password field
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get passwordHint;

  /// Text before the Sign up link
  ///
  /// In en, this message translates to:
  /// **'New to TasteTogether?'**
  String get newToApp;

  /// Sign up link
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// Reset password title and button
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// Reset password subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter the reset code from your email and choose a new password.'**
  String get resetPasswordSubtitle;

  /// Reset code field label
  ///
  /// In en, this message translates to:
  /// **'Reset code'**
  String get resetCode;

  /// Reset code field hint
  ///
  /// In en, this message translates to:
  /// **'Paste the code from your email'**
  String get resetCodeHint;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// Password field hint
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordAtLeast8;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get reenterPassword;

  /// Sign up title and button
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// Sign up subtitle
  ///
  /// In en, this message translates to:
  /// **'Join a community of food lovers.'**
  String get joinCommunity;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get fullNameHint;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// Text before the Log in link
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// Welcome screen headline
  ///
  /// In en, this message translates to:
  /// **'Discover. Review. Connect.'**
  String get discoverReviewConnect;

  /// Welcome screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Honest reviews and dish ratings from people who love to eat.'**
  String get welcomeSubtitle;

  /// Welcome screen button
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Popular dishes'**
  String get popularDishes;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Popular restaurants'**
  String get popularRestaurants;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Trending dishes'**
  String get trendingDishes;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// Search field hint
  ///
  /// In en, this message translates to:
  /// **'Search restaurants or dishes'**
  String get searchRestaurantsOrDishes;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// Bottom navigation label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// Error state title
  ///
  /// In en, this message translates to:
  /// **'Could not load comments'**
  String get couldNotLoadComments;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noCommentsYet;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'Start the conversation.'**
  String get startConversation;

  /// Comment field hint
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get addComment;

  /// Sheet title
  ///
  /// In en, this message translates to:
  /// **'Select Restaurant'**
  String get selectRestaurantTitle;

  /// Snackbar title
  ///
  /// In en, this message translates to:
  /// **'Select restaurant'**
  String get selectRestaurantSnack;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Search restaurant'**
  String get searchRestaurant;

  /// Empty state hint
  ///
  /// In en, this message translates to:
  /// **'Search for a restaurant'**
  String get searchForRestaurant;

  /// Snackbar message
  ///
  /// In en, this message translates to:
  /// **'Please select a restaurant first.'**
  String get pleaseSelectRestaurantFirst;

  /// Sheet title
  ///
  /// In en, this message translates to:
  /// **'Select Dish'**
  String get selectDishTitle;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Select dish'**
  String get selectDishHint;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'No dishes found for this restaurant.'**
  String get noDishesFound;

  /// Create review screen title / button
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get writeReviewTitle;

  /// Empty state button
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReviewShort;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Dish name'**
  String get dishName;

  /// Disabled field hint
  ///
  /// In en, this message translates to:
  /// **'Select restaurant first'**
  String get selectRestaurantFirst;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get yourReview;

  /// Review text hint
  ///
  /// In en, this message translates to:
  /// **'Tell others what you liked'**
  String get tellOthers;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Publish review'**
  String get publishReview;

  /// Star rating label
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get ratingPoor;

  /// Star rating label
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get ratingFair;

  /// Star rating label
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingGood;

  /// Star rating label
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get ratingVeryGood;

  /// Star rating label
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get ratingExcellent;

  /// Star rating label when nothing is chosen
  ///
  /// In en, this message translates to:
  /// **'Select a rating'**
  String get selectARating;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Unable to search restaurants.'**
  String get unableToSearchRestaurants;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Unable to load restaurant dishes.'**
  String get unableToLoadDishes;

  /// Validation message
  ///
  /// In en, this message translates to:
  /// **'Select a dish from the selected restaurant.'**
  String get selectDishFromRestaurant;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Unable to select photo.'**
  String get unableToSelectPhoto;

  /// Success message
  ///
  /// In en, this message translates to:
  /// **'Your review has been published successfully.'**
  String get reviewPublishedSuccess;

  /// Success snackbar title
  ///
  /// In en, this message translates to:
  /// **'Review published'**
  String get reviewPublished;

  /// Error snackbar title
  ///
  /// In en, this message translates to:
  /// **'Unable to publish review'**
  String get unableToPublishReview;

  /// Label of the dish photo placeholder
  ///
  /// In en, this message translates to:
  /// **'Dish photo'**
  String get dishPhoto;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Reviews of this dish'**
  String get reviewsOfThisDish;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first to rate this dish.'**
  String get noReviewsYetDish;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Rate this dish'**
  String get rateThisDish;

  /// Error state title
  ///
  /// In en, this message translates to:
  /// **'Could not load this restaurant.'**
  String get couldNotLoadRestaurant;

  /// Label of the cover photo placeholder
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get coverPhoto;

  /// Section title
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get customerReviews;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first to review this restaurant.'**
  String get noReviewsYetRestaurant;

  /// Search empty state
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// Following feed empty state
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get noPostsYet;

  /// Following feed empty state message
  ///
  /// In en, this message translates to:
  /// **'Follow food lovers in the Community tab to see their reviews here.'**
  String get followFoodLovers;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Find people'**
  String get findPeople;

  /// Community feed empty state
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get nothingHereYet;

  /// Community feed empty state message
  ///
  /// In en, this message translates to:
  /// **'Be the first to review a dish and start the conversation.'**
  String get beFirstToReview;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not update your like.'**
  String get couldNotUpdateLike;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'This post has no dish to save.'**
  String get noDishToSave;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not update your saved dishes.'**
  String get couldNotUpdateSavedDishes;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Unable to load more reviews.'**
  String get unableToLoadMoreReviews;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not post your comment.'**
  String get couldNotPostComment;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not delete your comment.'**
  String get couldNotDeleteComment;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not delete your review.'**
  String get couldNotDeleteReview;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Unsave dish'**
  String get unsaveDish;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Save dish'**
  String get saveDish;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get deleteReview;

  /// Confirm sheet title
  ///
  /// In en, this message translates to:
  /// **'Delete review?'**
  String get deleteReviewQuestion;

  /// Confirm sheet message
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your review.'**
  String get deleteReviewBody;

  /// Filter option: no minimum rating
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// Sheet title and section
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// Sheet title
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// Reset filters button
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Filter section
  ///
  /// In en, this message translates to:
  /// **'Minimum rating'**
  String get minimumRating;

  /// Apply filters button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Sort option
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get sortBestMatch;

  /// Sort option
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortTopRated;

  /// Screen title / profile button
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileRow;

  /// Link under the avatar
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get changeProfilePhoto;

  /// Field label
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// Field hint
  ///
  /// In en, this message translates to:
  /// **'Write a short bio'**
  String get bioHint;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// Search hint
  ///
  /// In en, this message translates to:
  /// **'Search followers'**
  String get searchFollowers;

  /// Search hint
  ///
  /// In en, this message translates to:
  /// **'Search following'**
  String get searchFollowing;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'Try a different name or username.'**
  String get tryDifferentName;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Screen title / settings row
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get helpAndSupport;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'Frequently asked'**
  String get frequentlyAsked;

  /// Search hint
  ///
  /// In en, this message translates to:
  /// **'Search help articles'**
  String get searchHelpArticles;

  /// Empty state
  ///
  /// In en, this message translates to:
  /// **'No articles found.'**
  String get noArticlesFound;

  /// Card title
  ///
  /// In en, this message translates to:
  /// **'Still need help?'**
  String get stillNeedHelp;

  /// Card text
  ///
  /// In en, this message translates to:
  /// **'Our team replies within one working day.'**
  String get teamReplies;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// FAQ question
  ///
  /// In en, this message translates to:
  /// **'How do I write a review?'**
  String get faq1Question;

  /// FAQ answer
  ///
  /// In en, this message translates to:
  /// **'Tap the + button in the bottom bar, choose the restaurant, name the dish, give it a star rating and add a few words. Photos are optional.'**
  String get faq1Answer;

  /// FAQ question
  ///
  /// In en, this message translates to:
  /// **'How are ratings calculated?'**
  String get faq2Question;

  /// FAQ answer
  ///
  /// In en, this message translates to:
  /// **'A restaurant or dish rating is the average of all star ratings from reviewers. It updates whenever a new review is published.'**
  String get faq2Answer;

  /// FAQ question
  ///
  /// In en, this message translates to:
  /// **'Can I edit or delete my review?'**
  String get faq3Question;

  /// FAQ answer
  ///
  /// In en, this message translates to:
  /// **'Yes. Open your review from your profile, tap the menu and choose Edit or Delete.'**
  String get faq3Answer;

  /// FAQ question
  ///
  /// In en, this message translates to:
  /// **'How do I report a review?'**
  String get faq4Question;

  /// FAQ answer
  ///
  /// In en, this message translates to:
  /// **'Tap the menu on any review and choose Report. We look at every report and remove content that breaks the community rules.'**
  String get faq4Answer;

  /// FAQ question
  ///
  /// In en, this message translates to:
  /// **'How do I delete my account?'**
  String get faq5Question;

  /// FAQ answer
  ///
  /// In en, this message translates to:
  /// **'Go to Settings, then Privacy settings, then Delete account. This removes your profile and reviews for good.'**
  String get faq5Answer;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not save your preferences.'**
  String get couldNotSavePreferences;

  /// Screen title / settings row
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get notificationPreferences;

  /// Screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose what you want to hear about. You can change this any time.'**
  String get chooseWhatToHear;

  /// Error state title
  ///
  /// In en, this message translates to:
  /// **'Could not load your preferences.'**
  String get couldNotLoadPreferences;

  /// Section label
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get pushNotifications;

  /// Preference description
  ///
  /// In en, this message translates to:
  /// **'When someone likes your review'**
  String get whenLike;

  /// Preference description
  ///
  /// In en, this message translates to:
  /// **'When someone comments on your review'**
  String get whenComment;

  /// Preference label
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get newFollowers;

  /// Preference description
  ///
  /// In en, this message translates to:
  /// **'When someone starts following you'**
  String get whenFollow;

  /// Preference description
  ///
  /// In en, this message translates to:
  /// **'When someone saves your review'**
  String get whenSave;

  /// Preference label
  ///
  /// In en, this message translates to:
  /// **'Weekly digest'**
  String get weeklyDigest;

  /// Preference description
  ///
  /// In en, this message translates to:
  /// **'Top reviews from people you follow'**
  String get topReviewsFromFollowed;

  /// Preference label
  ///
  /// In en, this message translates to:
  /// **'Tips and updates'**
  String get tipsAndUpdates;

  /// Preference description
  ///
  /// In en, this message translates to:
  /// **'News about new features'**
  String get newsAboutFeatures;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Could not open this review.'**
  String get couldNotOpenReview;

  /// Screen title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'When people like, comment on or follow you, it will show up here.'**
  String get noNotificationsMessage;

  /// Empty state button
  ///
  /// In en, this message translates to:
  /// **'Explore restaurants'**
  String get exploreRestaurants;

  /// Profile row
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlaces;

  /// Profile section
  ///
  /// In en, this message translates to:
  /// **'My reviews'**
  String get myReviews;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get shareProfile;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Copy profile link'**
  String get copyProfileLink;

  /// Snackbar message
  ///
  /// In en, this message translates to:
  /// **'Profile link copied.'**
  String get profileLinkCopied;

  /// Snackbar title
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// Mute confirm sheet message
  ///
  /// In en, this message translates to:
  /// **'Their reviews won’t show in your Home or Community feed. You will still follow each other, and they are not told.'**
  String get muteBody;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// Block confirm sheet message
  ///
  /// In en, this message translates to:
  /// **'They won’t be able to see your profile or reviews, and you won’t see theirs. They are not told that you blocked them.'**
  String get blockBody;

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get reportUser;

  /// Saved screen title
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get savedPlacesTitle;

  /// Empty state title
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get nothingSavedYet;

  /// Empty state message
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on any restaurant or dish and it will show up here.'**
  String get tapBookmark;

  /// Tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeFromSaved;

  /// Settings section
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Privacy settings'**
  String get privacySettings;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// Settings row and sheet
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Settings section
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'About TasteTogether'**
  String get aboutApp;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// Settings card when no name
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get yourProfile;

  /// Relative time: less than a minute
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeNow;

  /// Banner above the comment field
  ///
  /// In en, this message translates to:
  /// **'Replying to {username}'**
  String replyingTo(String username);

  /// Search empty state
  ///
  /// In en, this message translates to:
  /// **'No restaurants found for \"{query}\"'**
  String noRestaurantsFoundFor(String query);

  /// Number of reviews. count picks the plural form, countText is the formatted number
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} review} other{{countText} reviews}}'**
  String reviewsCount(int count, String countText);

  /// Button that opens all reviews
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See all {countText} review} other{See all {countText} reviews}}'**
  String seeAllReviews(int count, String countText);

  /// Number of ratings
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} rating} other{{countText} ratings}}'**
  String ratingsCount(int count, String countText);

  /// Number of dishes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} dish} other{{countText} dishes}}'**
  String dishesCount(int count, String countText);

  /// Number of search results
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} result} other{{countText} results}}'**
  String resultsCount(int count, String countText);

  /// Search result count with the typed query
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} result for \"{query}\"} other{{countText} results for \"{query}\"}}'**
  String resultsForQuery(int count, String countText, String query);

  /// Number of trending dishes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} trending dish} other{{countText} trending dishes}}'**
  String trendingDishesCount(int count, String countText);

  /// Number of restaurants
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} restaurant} other{{countText} restaurants}}'**
  String restaurantsCount(int count, String countText);

  /// Follower count on the followers screen
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} Follower} other{{countText} Followers}}'**
  String followersCount(int count, String countText);

  /// Following count on the followers screen
  ///
  /// In en, this message translates to:
  /// **'{countText} Following'**
  String followingCountLabel(String countText);

  /// Number of saved places
  ///
  /// In en, this message translates to:
  /// **'{countText} saved'**
  String savedCount(String countText);

  /// Profile row: how many saved places
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} restaurant or dish} other{{countText} restaurants and dishes}}'**
  String savedItemsCount(int count, String countText);

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Mute {username}'**
  String muteUser(String username);

  /// Confirm sheet title
  ///
  /// In en, this message translates to:
  /// **'Mute {username}?'**
  String muteUserQuestion(String username);

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'Block {username}'**
  String blockUser(String username);

  /// Confirm sheet title
  ///
  /// In en, this message translates to:
  /// **'Block {username}?'**
  String blockUserQuestion(String username);

  /// Action sheet item
  ///
  /// In en, this message translates to:
  /// **'View {username}'**
  String viewUser(String username);

  /// Subtitle of a saved dish
  ///
  /// In en, this message translates to:
  /// **'Dish · {restaurant}'**
  String dishWithRestaurant(String restaurant);

  /// Subtitle of a saved restaurant
  ///
  /// In en, this message translates to:
  /// **'Restaurant · {neighborhood}'**
  String restaurantWithNeighborhood(String neighborhood);

  /// Bio line on a profile
  ///
  /// In en, this message translates to:
  /// **'Bio : {bio}'**
  String bioLine(String bio);

  /// Text before the email address on the inbox screen
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to '**
  String get resetLinkSentPrefix;

  /// Text after the email address on the inbox screen
  ///
  /// In en, this message translates to:
  /// **'. It expires in 30 minutes.'**
  String get resetLinkSentSuffix;

  /// Text between the user name and the dish name in a post summary
  ///
  /// In en, this message translates to:
  /// **' reviewed '**
  String get reviewedMiddle;

  /// Text after the dish name in a post summary (empty in English)
  ///
  /// In en, this message translates to:
  /// **' '**
  String get reviewedEnd;

  /// Relative time in minutes
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String timeMinutesAgo(String n);

  /// Relative time in hours
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String timeHoursAgo(String n);

  /// Relative time in days
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String timeDaysAgo(String n);

  /// Relative time in weeks
  ///
  /// In en, this message translates to:
  /// **'{n}w ago'**
  String timeWeeksAgo(String n);

  /// Relative time in months
  ///
  /// In en, this message translates to:
  /// **'{n}mo ago'**
  String timeMonthsAgo(String n);

  /// Relative time in years
  ///
  /// In en, this message translates to:
  /// **'{n}y ago'**
  String timeYearsAgo(String n);

  /// Short count in thousands, for example 1.2K
  ///
  /// In en, this message translates to:
  /// **'{n}K'**
  String compactThousands(String n);

  /// Short count in millions, for example 3.4M
  ///
  /// In en, this message translates to:
  /// **'{n}M'**
  String compactMillions(String n);

  /// Notification text: someone followed you
  ///
  /// In en, this message translates to:
  /// **'started following you.'**
  String get notifFollowed;

  /// Notification text: someone commented
  ///
  /// In en, this message translates to:
  /// **'{hasDish, select, yes{commented on your review of {dish}.} other{commented on your review.}}'**
  String notifCommented(String hasDish, String dish);

  /// Notification text: someone liked
  ///
  /// In en, this message translates to:
  /// **'{hasDish, select, yes{liked your review of {dish}.} other{liked your review.}}'**
  String notifLiked(String hasDish, String dish);

  /// Notification text: someone saved
  ///
  /// In en, this message translates to:
  /// **'{hasDish, select, yes{saved your review of {dish}.} other{saved your review.}}'**
  String notifSaved(String hasDish, String dish);

  /// Notification text: fallback
  ///
  /// In en, this message translates to:
  /// **'sent you a notification.'**
  String get notifGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
