// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Qimmah';

  @override
  String get tagline => 'Always at the summit';

  @override
  String get certifiedBy =>
      'Certified by\nthe Saudi Climbing & Hiking Federation';

  @override
  String get startExploring => 'Start exploring';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get loginLink => 'Log in';

  @override
  String get searchHint => 'Search for a trail...';

  @override
  String get allRegions => 'All regions';

  @override
  String get language => 'Language';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyModerate => 'Moderate';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get loadTrailsError => 'Couldn\'t load trails';

  @override
  String welcomeUser(String name) {
    return 'Welcome, $name';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabMap => 'Map';

  @override
  String get tabMyTrails => 'My trails';

  @override
  String get tabProfile => 'Profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get accountSection => 'Account';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get logout => 'Log out';

  @override
  String get statSaved => 'Saved';

  @override
  String get statCompleted => 'Completed';

  @override
  String get statKmWalked => 'km walked';

  @override
  String get all => 'All';

  @override
  String get filterTrails => 'Filter trails';

  @override
  String get resetShort => 'Reset';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get region => 'Region';

  @override
  String showTrails(int count) {
    return 'Show $count trails';
  }

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get email => 'Email';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get account => 'Account';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get saveFailed => 'Couldn\'t save';

  @override
  String get guestTitle => 'You\'re browsing as a guest';

  @override
  String get guestMessage =>
      'Log in to save your trails, rate them, and track your achievements.';

  @override
  String get login => 'Log in';

  @override
  String get trailsSection => 'Trails';

  @override
  String get noTrailsMatch => 'No trails match your search';

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get loadMoreFailed => 'Couldn\'t load more';

  @override
  String get appSlogan => 'Your trail... to the summit';

  @override
  String get adminBrandLatin => 'Qimmah';

  @override
  String get adminBrandArabic => 'قمّة';

  @override
  String get adminEditTrailTitle => 'Edit trail';

  @override
  String get adminAddTrailTitle => 'Add trail';

  @override
  String get adminTrailImages => 'Trail photos';

  @override
  String get adminTrailNameAr => 'Trail name (Arabic)';

  @override
  String get adminTrailNameArHint => 'مسار وادي لجب';

  @override
  String get adminTrailNameEn => 'Trail name (English)';

  @override
  String get adminSelectRegionHint => 'Select a region';

  @override
  String get adminDistanceKm => 'Distance (km)';

  @override
  String get adminDurationHours => 'Estimated duration (hours)';

  @override
  String get adminTrailAbout => 'About the trail';

  @override
  String get adminTrailAboutHint =>
      'A short description of the trail and its terrain...';

  @override
  String get adminPublishTrail => 'Publish trail';

  @override
  String get adminCancel => 'Cancel';

  @override
  String get adminAddImage => 'Add photo';

  @override
  String get adminEnterNameAr => 'Enter the trail name in Arabic';

  @override
  String get adminChooseRegion => 'Choose a region';

  @override
  String get adminEnterDistance => 'Enter the distance as a valid number';

  @override
  String get adminEnterDuration => 'Enter the estimated duration';

  @override
  String get adminEnterAbout => 'Write a short description of the trail';

  @override
  String get adminTrailPublished => 'Trail published';

  @override
  String get adminSaveTrailFailed =>
      'Couldn\'t save the trail, please try again';

  @override
  String get adminRegionRiyadh => 'Riyadh';

  @override
  String get adminRegionMakkah => 'Makkah';

  @override
  String get adminRegionMadinah => 'Madinah';

  @override
  String get adminRegionQassim => 'Al-Qassim';

  @override
  String get adminRegionEastern => 'Eastern Province';

  @override
  String get adminRegionAsir => 'Asir';

  @override
  String get adminRegionTabuk => 'Tabuk';

  @override
  String get adminRegionHail => 'Hail';

  @override
  String get adminRegionNorthernBorders => 'Northern Borders';

  @override
  String get adminRegionJazan => 'Jazan';

  @override
  String get adminRegionNajran => 'Najran';

  @override
  String get adminRegionBaha => 'Al-Baha';

  @override
  String get adminRegionJawf => 'Al-Jawf';

  @override
  String get adminLogoutConfirmTitle => 'Log out?';

  @override
  String get adminLogoutConfirmMessage => 'You\'ll go back to the start page.';

  @override
  String get adminLogoutConfirmButton => 'Log out';

  @override
  String get adminDashboardTitle => 'Dashboard';

  @override
  String get adminRetry => 'Try again';

  @override
  String get adminStatTrails => 'Trails';

  @override
  String get adminStatReviews => 'Reviews';

  @override
  String get adminStatUsers => 'Users';

  @override
  String get adminTabReviews => 'Reviews';

  @override
  String get adminTabUsers => 'Users';

  @override
  String get adminDeleteReviewTitle => 'Delete this review?';

  @override
  String get adminDeleteReviewMessage =>
      'The review will be deleted for violating the content policy, and its author won\'t be able to restore it.';

  @override
  String get adminDelete => 'Delete';

  @override
  String get adminReviewDeleted => 'Review deleted';

  @override
  String get adminDeleteReviewFailed =>
      'Couldn\'t delete the review, please try again';

  @override
  String get adminNoReviews => 'No reviews';

  @override
  String get adminDeleteReviewButton => 'Delete review';

  @override
  String get adminSuspendUserTitle => 'Suspend this user?';

  @override
  String get adminSuspendUserMessage =>
      'They won\'t be able to log in or write reviews until you lift the suspension.';

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminUnsuspend => 'Unsuspend';

  @override
  String get adminGenericError => 'Something went wrong, please try again';

  @override
  String adminUserSuspended(String name) {
    return '$name has been suspended';
  }

  @override
  String adminUserUnsuspended(String name) {
    return '$name has been unsuspended';
  }

  @override
  String get adminNoUsers => 'No users';

  @override
  String adminUserReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get adminStatusSuspended => 'Suspended';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminDeleteTrailTitle => 'Delete this trail?';

  @override
  String adminDeleteTrailMessage(String name) {
    return '\"$name\" will be permanently deleted along with all its reviews and favorites.';
  }

  @override
  String get adminTrailDeleted => 'Trail deleted';

  @override
  String get adminDeleteTrailFailed =>
      'Couldn\'t delete the trail, please try again';

  @override
  String get adminNoTrails => 'No trails';

  @override
  String get adminEditTrailTooltip => 'Edit trail';

  @override
  String get adminDeleteTrailTooltip => 'Delete trail';

  @override
  String get adminLoadError => 'Couldn\'t load the dashboard data';

  @override
  String adminTimeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String adminTimeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String adminTimeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get adminTimeAgoMinutes => 'A few minutes ago';

  @override
  String get reviewsDeleteTitle => 'Delete your review?';

  @override
  String get reviewsDeleteMessage =>
      'Your rating and comment on this trail will be permanently deleted.';

  @override
  String get reviewsCancel => 'Cancel';

  @override
  String get reviewsDelete => 'Delete';

  @override
  String get reviewsWriteTitle => 'Write your review';

  @override
  String get reviewsYourRating => 'Your rating for the trail';

  @override
  String get reviewsYourComment => 'Your comment';

  @override
  String get reviewsCommentHint => 'Share your experience on the trail...';

  @override
  String get reviewsPublish => 'Post review';

  @override
  String get reviewsAnonymousUser => 'User';

  @override
  String reviewsNameYou(String name) {
    return '$name (You)';
  }

  @override
  String get reviewsDeleteYours => 'Delete your review';

  @override
  String get reviewsGuestLoginToRate => 'Log in to rate this trail';

  @override
  String get reviewsPosted => 'Your review is posted, thank you!';

  @override
  String get reviewsDeleted => 'Your review was deleted';

  @override
  String get reviewsDeleteFailed =>
      'Couldn\'t delete the review, please try again';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String reviewsTitleWithCount(int count) {
    return 'Reviews ($count)';
  }

  @override
  String get reviewsRetry => 'Try again';

  @override
  String get reviewsEmpty =>
      'No reviews yet. Be the first to review this trail.';

  @override
  String get reviewsLoadError => 'Couldn\'t load reviews';

  @override
  String get reviewsSessionExpired =>
      'Your session expired, please log in again';

  @override
  String get reviewsPublishFailed =>
      'Couldn\'t post your review, please try again';

  @override
  String get coreRequestTimeout => 'Connection timed out, please try again';

  @override
  String get coreGenericError => 'Something went wrong, please try again';

  @override
  String coreComingSoon(String title) {
    return '$title — coming soon';
  }

  @override
  String get coreGuestSheetTitle => 'Log in to save this trail';

  @override
  String get coreGuestSheetBody =>
      'Saving, rating and logging completed trails are available to registered users.';

  @override
  String get coreNotNow => 'Not now';

  @override
  String get authGuestName => 'Guest';

  @override
  String get authCheckConnection => 'Check your internet connection';

  @override
  String get authFillEmailPassword =>
      'Enter your email or username and password';

  @override
  String get authLoginTitle => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Log in to save your trails and rate them.';

  @override
  String get authPassword => 'Password';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authCreateAccount => 'Create a new account';

  @override
  String get authOr => 'or';

  @override
  String get authBrowseAsGuest => 'Browse as a guest';

  @override
  String get authFillAllFields => 'Fill in all fields';

  @override
  String get authPasswordMinLength => 'Password must be at least 8 characters';

  @override
  String get authSignupTitle => 'Create your account';

  @override
  String get authSignupSubtitle =>
      'One account to keep your trails and achievements.';

  @override
  String get authPasswordHint => 'At least 8 characters';

  @override
  String get authCreateAccountButton => 'Sign up';

  @override
  String get authNewCodeSent => 'We\'ve sent you a new code';

  @override
  String get authOtpTitle => 'Check your email';

  @override
  String get authOtpSentTo => 'We\'ve sent a 6-digit code to';

  @override
  String get authOtpLabel => 'Verification code';

  @override
  String get authOtpConfirm => 'Confirm';

  @override
  String get authOtpNotReceived => 'Didn\'t get the code?';

  @override
  String authOtpResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get authOtpResend => 'Resend';

  @override
  String get authChangeEmail => 'Change email';

  @override
  String get authAccountCreatedTitle => 'Your account is ready';

  @override
  String get authAccountCreatedSubtitle =>
      'Everything\'s set, let\'s head to the summit.';

  @override
  String get authContinue => 'Continue';

  @override
  String get authBackToForm => 'Back to the form';

  @override
  String get splashLightMode => 'Light mode';

  @override
  String get splashDarkMode => 'Dark mode';

  @override
  String get mapTapHint => 'Tap a marker to view the trail';

  @override
  String get mapDirections => 'Directions';

  @override
  String get mapStartTrail => 'Start trail';

  @override
  String get mapViewDetails => 'View details';

  @override
  String get mapDirectionsError => 'We couldn\'t open Maps';

  @override
  String get mapLocationTitle => 'We need your location';

  @override
  String get mapLocationBody =>
      'So we can show where you are on the map and make sure you\'re on the right trail. We never share your location with anyone.';

  @override
  String get mapLocationAllow => 'Allow location access';

  @override
  String get mapLocationNotNow => 'Not now';

  @override
  String get mapLocationError =>
      'We couldn\'t find your location. Make sure location is turned on and allowed.';

  @override
  String get mapOnTrailTitle => 'You\'re on the trail';

  @override
  String get mapOnTrailEnd => 'End';

  @override
  String get mapNoRoute => 'This trail doesn\'t have a route on the map yet';

  @override
  String get mapRecenter => 'Follow me';

  @override
  String get mapOnTrailOffRoute => 'You\'ve moved off the trail';

  @override
  String get mapOnTrailFinished => 'You\'ve reached the end of the trail 🎉';

  @override
  String get mapStartPointTitle => 'Starting point';

  @override
  String get mapStartPointSubtitle => 'Open the location in your maps app';

  @override
  String mapDistanceAndDuration(String distance, String duration) {
    return '$distance km · $duration';
  }

  @override
  String mapDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String mapDistanceKm(String km) {
    return '$km km';
  }

  @override
  String mapOnTrailRemaining(String distance) {
    return 'Remaining: $distance';
  }

  @override
  String mapOnTrailUpdatedAgo(int seconds) {
    return 'Last updated: ${seconds}s ago';
  }

  @override
  String get profileInitialFallback => '?';

  @override
  String get profileLogoutMessage =>
      'Your account will go back to guest mode, and your trails stay saved in your account.';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileLightMode => 'Light mode';

  @override
  String get profileDarkMode => 'Dark mode';

  @override
  String get favoritesUnsaveFailed =>
      'Couldn\'t unsave the trail, please try again';

  @override
  String get favoritesRetry => 'Try again';

  @override
  String get favoritesNoSaved => 'You haven\'t saved any trails yet';

  @override
  String get favoritesNoCompleted => 'You haven\'t completed any trails yet';

  @override
  String get favoritesUnsave => 'Unsave';

  @override
  String favoritesDistanceKm(String distance) {
    return '$distance km';
  }

  @override
  String get favoritesCompleted => 'Completed';

  @override
  String favoritesCompletedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String get favoritesGuestTitle => 'All your trails in one place';

  @override
  String get favoritesGuestMessage =>
      'Log in to save trails and track your achievements.';

  @override
  String favoritesCompletedBanner(int count, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trails',
      one: '1 trail',
    );
    return 'You completed $_temp0 · $distance km walked';
  }

  @override
  String favoritesTabSaved(int count) {
    return 'Saved ($count)';
  }

  @override
  String favoritesTabCompleted(int count) {
    return 'Completed ($count)';
  }

  @override
  String get favoritesLoadError => 'We couldn\'t load your trails';

  @override
  String favoritesDate(String day, String month, String year) {
    return '$month $day, $year';
  }

  @override
  String get favoritesMonthJan => 'January';

  @override
  String get favoritesMonthFeb => 'February';

  @override
  String get favoritesMonthMar => 'March';

  @override
  String get favoritesMonthApr => 'April';

  @override
  String get favoritesMonthMay => 'May';

  @override
  String get favoritesMonthJun => 'June';

  @override
  String get favoritesMonthJul => 'July';

  @override
  String get favoritesMonthAug => 'August';

  @override
  String get favoritesMonthSep => 'September';

  @override
  String get favoritesMonthOct => 'October';

  @override
  String get favoritesMonthNov => 'November';

  @override
  String get favoritesMonthDec => 'December';

  @override
  String get trailsSaveFailed => 'Couldn\'t save the trail, please try again';

  @override
  String get trailsExplorerName => 'Explorer';

  @override
  String get trailsRetry => 'Try again';

  @override
  String trailsLoadMoreRetry(String error) {
    return '$error, try again';
  }

  @override
  String get trailsSavedToast => 'Saved';

  @override
  String get trailsUnsavedToast => 'Removed from saved';

  @override
  String get trailsLoginToComplete => 'Log in to mark this trail as completed';

  @override
  String get trailsCompletedToast => 'Congrats! Trail completed';

  @override
  String get trailsUncompletedToast => 'Removed from completed';

  @override
  String trailsKm(String distance) {
    return '$distance km';
  }

  @override
  String get unitKmShort => 'km';

  @override
  String get unitMiShort => 'mi';

  @override
  String get distanceUnit => 'Distance unit';

  @override
  String get statMilesWalked => 'miles walked';

  @override
  String mapDistanceFeet(int feet) {
    return '$feet ft';
  }

  @override
  String get trailsAboutTitle => 'About the trail';

  @override
  String get trailsStartPointTitle => 'Starting point';

  @override
  String get trailsSafetyTipsTitle => 'Safety tips';

  @override
  String get trailsNoDescription => 'No description for this trail yet.';

  @override
  String get trailsDetailsLoadError => 'Couldn\'t load trail details';

  @override
  String get trailsCertified => 'Certified';

  @override
  String get trailsCompleted => 'Completed';

  @override
  String get trailsMarkCompleted => 'Mark as completed';

  @override
  String get trailsSavedLabel => 'Saved';

  @override
  String get trailsSave => 'Save';

  @override
  String get trailsDistance => 'Distance';

  @override
  String get trailsEstimatedDuration => 'Estimated time';

  @override
  String get trailsLogoAr => 'قمّة';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authForgotSubtitle =>
      'Enter your email and we\'ll send you a code to reset your password.';

  @override
  String get authSendResetCode => 'Send code';

  @override
  String get authEnterEmail => 'Enter your email';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authPasswordRules =>
      'At least 8 characters, with an uppercase letter, a lowercase letter and a number';

  @override
  String get authResetButton => 'Reset password';

  @override
  String get authResetSuccess =>
      'Your password was changed. Log in with your new password.';

  @override
  String get trailsLogoEn => 'Qimmah';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account permanently?';

  @override
  String get deleteAccountMessage =>
      'Your account, reviews and saved trails will be permanently deleted. This can\'t be undone.';

  @override
  String get deleteAccountDone => 'Your account was deleted';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account, please try again';

  @override
  String get reportReview => 'Report review';

  @override
  String get reportReviewSubject => 'Review report';

  @override
  String get reportReviewFailed => 'Couldn\'t open the mail app';

  @override
  String get deleteAccountConfirm => 'Delete my account';

  @override
  String get reportReviewTitle => 'Why are you reporting this review?';

  @override
  String get reportReasonSpam => 'Spam or advertising';

  @override
  String get reportReasonOffensive => 'Offensive or abusive';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportSent => 'Report received. Thank you, we\'ll review it soon.';

  @override
  String get reportAlready => 'You already reported this review';

  @override
  String get reportFailed => 'We couldn\'t send your report. Please try again.';

  @override
  String get reportGuestLogin => 'Log in to report a review';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactUs => 'Contact us';

  @override
  String get trailSaved => 'Trail added to saved';

  @override
  String get trailUnsaved => 'Removed from saved';

  @override
  String get trailUnsavedHint => 'You can save it again anytime';

  @override
  String get reviewsAddPhotos => 'Add photos';

  @override
  String get reviewsPhotosFailed =>
      'Your review was saved, but the photos didn\'t upload. Try adding them by editing it.';

  @override
  String get username => 'Username';

  @override
  String get emailOrUsername => 'Email or username';

  @override
  String get usernameRules =>
      '3-30 characters, starts with a letter, then letters, numbers or _';

  @override
  String get changeUsername => 'Change username';

  @override
  String get changeUsernameWarning =>
      'You can change it only once, so check it before saving.';

  @override
  String get usernameTaken => 'That username is taken, try another one';

  @override
  String get routeSectionTitle => 'Trail route';

  @override
  String get routeNone => 'No route yet';

  @override
  String routeSummary(String km, int count) {
    return '$km km, $count points';
  }

  @override
  String get routeRecordGps => 'Record with GPS';

  @override
  String get routeDraw => 'Draw on map';

  @override
  String routeUseDraft(int count) {
    return 'Use saved route ($count points)';
  }

  @override
  String get routeRecordTitle => 'Record route';

  @override
  String get routeStart => 'Start recording';

  @override
  String get routePause => 'Pause';

  @override
  String get routeResume => 'Resume';

  @override
  String get routeFinish => 'Finish';

  @override
  String get routeDistance => 'Distance (km)';

  @override
  String get routeDuration => 'Recording time';

  @override
  String get routePoints => 'Points';

  @override
  String get routeSource => 'Source';

  @override
  String get routeManual => 'Manual';

  @override
  String get routeWeakSignal => 'Weak GPS signal, waiting for a better fix';

  @override
  String get routeGpsOff => 'Turn on location services';

  @override
  String get routeNoPermission => 'Allow location access in Settings';

  @override
  String get routeTooShort => 'The route is too short, walk a bit more';

  @override
  String get routeRecordingNotification => 'Recording the route';

  @override
  String get routeDraftTitle => 'Saved recording';

  @override
  String routeDraftMessage(int count) {
    return 'You have a recording with $count points. Continue it?';
  }

  @override
  String get routeContinue => 'Continue';

  @override
  String get routeDiscard => 'Discard';

  @override
  String get routeLeaveTitle => 'Recording in progress';

  @override
  String get routeLeaveMessage => 'The recording will be paused and saved.';

  @override
  String get routeLeave => 'Pause and leave';

  @override
  String get routePreviewTitle => 'Route preview';

  @override
  String get routeEditTitle => 'Edit route';

  @override
  String get routeTapToAdd =>
      'Tap the map to add a point, or a point to select it';

  @override
  String get routeTapToMove =>
      'Tap a new place to move the point, or delete it';

  @override
  String get routeZoomToEdit => 'Zoom in to show the points';

  @override
  String get routeUndo => 'Undo';

  @override
  String get routeDeletePoint => 'Delete point';

  @override
  String get routeClear => 'Clear';

  @override
  String get routeClearTitle => 'Clear route';

  @override
  String get routeClearMessage => 'Remove all points?';

  @override
  String get routeDone => 'Done';

  @override
  String get routeEdit => 'Edit';

  @override
  String get routeRedo => 'Redo';

  @override
  String get routeRedoTitle => 'Start over';

  @override
  String get routeRedoMessage => 'The current route will be deleted.';

  @override
  String get routeApprove => 'Approve';

  @override
  String get routeSavedOnDevice =>
      'Route saved on this device. Attach it from the add or edit trail form';

  @override
  String get routeQueued =>
      'No connection. Saved and will upload automatically';

  @override
  String get routeQueuedNoImages =>
      'No connection. Saved without photos, will upload automatically';

  @override
  String routePending(int count) {
    return 'Waiting to upload: $count';
  }

  @override
  String get routeSyncNow => 'Upload now';

  @override
  String get avatarTitle => 'Your profile picture';

  @override
  String get avatarFromGallery => 'Choose from your photos';

  @override
  String get avatarCrop => 'Crop photo';

  @override
  String get avatarDone => 'Done';

  @override
  String get avatarSaved => 'Your picture was updated';

  @override
  String get avatarPickFailed =>
      'We couldn\'t open the photo, please try again';

  @override
  String get adminFieldRequired => 'This field is required';

  @override
  String get adminFixErrors => 'Complete the missing fields';

  @override
  String get adminPhotoRequired => 'Add at least one photo';

  @override
  String get adminNameArInvalid => 'Write this name in Arabic';

  @override
  String get adminNameEnInvalid => 'Write this name in English';

  @override
  String get adminRouteRequired => 'Record or draw the route';

  @override
  String get adminDistanceInvalid => 'Enter a valid distance';

  @override
  String get adminMapLink => 'Google Maps link';

  @override
  String get adminMapLinkHelp =>
      'In Google Maps: Share, then Copy link. Used by the Directions button';

  @override
  String get adminMapLinkInvalid => 'Paste a Google Maps link';

  @override
  String get adminPaste => 'Paste';

  @override
  String get adminSectionPhotos => 'Photos';

  @override
  String get adminSectionBasics => 'Basic details';

  @override
  String get adminSectionLocation => 'Route and location';

  @override
  String get adminSectionAbout => 'Description';

  @override
  String get adminRegionSearchHint => 'Search or type a new region';

  @override
  String adminRegionAddNew(String name) {
    return 'Add \"$name\" as a new region';
  }

  @override
  String trailsAddedBy(String name) {
    return 'by $name';
  }

  @override
  String get adminAddedBy => 'Added by (optional)';

  @override
  String get adminAddedByHelp => 'Shown to users with the trail';

  @override
  String get hikerAllow => 'Allow adding trails';

  @override
  String get hikerRemove => 'Remove trail adding permission';

  @override
  String get descriptionEnLabel => 'About (English)';

  @override
  String get descriptionEnInvalid => 'Write this description in English';

  @override
  String get blockUser => 'Block user';

  @override
  String get blockUserMessage =>
      'You will no longer see this user’s reviews, and we will review their content.';

  @override
  String get userBlocked => 'User blocked';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get noBlockedUsers => 'You have not blocked anyone';

  @override
  String get unblock => 'Unblock';

  @override
  String get adminTabRequests => 'Requests';

  @override
  String get adminNoRequests => 'No requests';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReject => 'Reject';

  @override
  String get adminRejectTitle => 'Reject this trail?';

  @override
  String get adminRejectMessage =>
      'It will not be published, and the sender will see it was rejected.';

  @override
  String get adminRequestRejected => 'Request rejected';

  @override
  String get adminNoPhotos => 'No photos';

  @override
  String get myRequestsTitle => 'My requests';

  @override
  String get myRequestsEmpty => 'You have not sent any trail yet';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get trailSentForReview => 'Trail sent, waiting for admin approval';

  @override
  String get trailsNearest => 'Nearest to you';

  @override
  String get trailsBackToTop => 'Back to top';

  @override
  String get sosTitle => 'Emergency SOS';

  @override
  String get sosCancel => 'Cancel';

  @override
  String get sosShareLocation => 'Share my location';

  @override
  String get sosShareOther => 'Share with another app';

  @override
  String sosCallAmbulance(String number) {
    return 'Call ambulance $number';
  }

  @override
  String get sosSendLocation => 'Send my location to my contact';

  @override
  String get sosCallFamily => 'Call my trusted contact';

  @override
  String get sosAddContact => 'Add emergency contact';

  @override
  String get sosEditContact => 'Edit emergency contact';

  @override
  String get sosContactName => 'Name';

  @override
  String get sosContactPhone => 'Phone number';

  @override
  String get sosPhoneRequired => 'Enter a valid phone number';

  @override
  String get sosSave => 'Save';

  @override
  String get sosDelete => 'Delete';

  @override
  String get sosLocating => 'Finding your location...';

  @override
  String get sosNoLocation => 'Could not get your location';

  @override
  String sosAccuracy(int meters) {
    return 'Accuracy: $meters m';
  }

  @override
  String sosLocationAt(String time) {
    return 'Location time: $time';
  }

  @override
  String get sosCopy => 'Copy coordinates';

  @override
  String get sosCopied => 'Copied';

  @override
  String get sosNetworkNote =>
      'Calls and texts need mobile coverage. The app does not alert anyone automatically.';

  @override
  String get sosActionFailed => 'Could not open calls or messages';

  @override
  String get adminSearchUsers => 'Search by username, name or email';

  @override
  String get updateTitle => 'New version available';

  @override
  String get updateMessage => 'Update the app for stable performance?';

  @override
  String get updateLater => 'Later';

  @override
  String get updateYes => 'Yes';
}
