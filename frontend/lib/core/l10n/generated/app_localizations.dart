import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('hi'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tranix'**
  String get appTitle;

  /// Short line under the logo on the welcome screen
  ///
  /// In en, this message translates to:
  /// **'Verified road freight'**
  String get tagline;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get actionSignUp;

  /// No description provided for @actionSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get actionSignIn;

  /// No description provided for @actionSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get actionSignOut;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get stateLoading;

  /// No description provided for @stateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get stateEmpty;

  /// No description provided for @stateOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Some information may be old.'**
  String get stateOffline;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen is coming soon.'**
  String get comingSoon;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo (mock data)'**
  String get demoTitle;

  /// No description provided for @demoOpenAs.
  ///
  /// In en, this message translates to:
  /// **'Open as {role}'**
  String demoOpenAs(String role);

  /// No description provided for @roleLoadProvider.
  ///
  /// In en, this message translates to:
  /// **'Load Provider'**
  String get roleLoadProvider;

  /// No description provided for @roleFarmerNetwork.
  ///
  /// In en, this message translates to:
  /// **'Farmer Network'**
  String get roleFarmerNetwork;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @roleOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get roleOrganization;

  /// No description provided for @roleReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get roleReceiver;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get navTracking;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wish list'**
  String get navWishlist;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navFarmers.
  ///
  /// In en, this message translates to:
  /// **'Farmers'**
  String get navFarmers;

  /// No description provided for @navSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get navSuggestions;

  /// No description provided for @navCurrentTrip.
  ///
  /// In en, this message translates to:
  /// **'Current trip'**
  String get navCurrentTrip;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navTrucks.
  ///
  /// In en, this message translates to:
  /// **'Trucks'**
  String get navTrucks;

  /// No description provided for @navDrivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get navDrivers;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @navLoads.
  ///
  /// In en, this message translates to:
  /// **'Loads'**
  String get navLoads;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @loadStatusNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not Accepted'**
  String get loadStatusNotAccepted;

  /// No description provided for @loadStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get loadStatusAccepted;

  /// No description provided for @loadStatusAmountNegotiation.
  ///
  /// In en, this message translates to:
  /// **'Rate Negotiation Pending'**
  String get loadStatusAmountNegotiation;

  /// No description provided for @loadStatusWaitingForPickup.
  ///
  /// In en, this message translates to:
  /// **'Waiting for pickup'**
  String get loadStatusWaitingForPickup;

  /// No description provided for @loadStatusLocationReached.
  ///
  /// In en, this message translates to:
  /// **'Reached pickup'**
  String get loadStatusLocationReached;

  /// No description provided for @loadStatusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked Up'**
  String get loadStatusPickedUp;

  /// No description provided for @loadStatusTraveling.
  ///
  /// In en, this message translates to:
  /// **'In Transit'**
  String get loadStatusTraveling;

  /// No description provided for @loadStatusArrivedDestination.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get loadStatusArrivedDestination;

  /// No description provided for @loadStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get loadStatusDelivered;

  /// No description provided for @loadStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get loadStatusCancelled;

  /// No description provided for @paymentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Payment Pending'**
  String get paymentStatusPending;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked as Paid'**
  String get paymentStatusPaid;

  /// No description provided for @paymentStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment Received'**
  String get paymentStatusConfirmed;

  /// No description provided for @paymentStatusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Payment Disputed'**
  String get paymentStatusDisputed;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get walletBalance;

  /// No description provided for @trustScore.
  ///
  /// In en, this message translates to:
  /// **'Trust Score'**
  String get trustScore;

  /// No description provided for @verificationBanner.
  ///
  /// In en, this message translates to:
  /// **'Complete verification to start'**
  String get verificationBanner;

  /// No description provided for @errorValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get errorValidationFailed;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorUnauthenticated;

  /// No description provided for @errorTokenExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get errorTokenExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Complete verification to do this.'**
  String get errorNotVerified;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this.'**
  String get errorNotFound;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong OTP. Please check and try again.'**
  String get errorOtpInvalid;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This OTP has expired. Ask for a new one.'**
  String get errorOtpExpired;

  /// No description provided for @errorOtpLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Try again in 15 minutes.'**
  String get errorOtpLocked;

  /// No description provided for @errorMobileInUse.
  ///
  /// In en, this message translates to:
  /// **'This number already has an account. Please sign in.'**
  String get errorMobileInUse;

  /// No description provided for @errorInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Your wallet balance is too low. Please top up.'**
  String get errorInsufficientBalance;

  /// No description provided for @errorLoadTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken by another driver.'**
  String get errorLoadTaken;

  /// No description provided for @errorInvalidState.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be done right now.'**
  String get errorInvalidState;

  /// No description provided for @errorRevisionLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You have used all amount requests for this trip.'**
  String get errorRevisionLimitReached;

  /// No description provided for @errorRevisionPending.
  ///
  /// In en, this message translates to:
  /// **'An amount request is already waiting for an answer.'**
  String get errorRevisionPending;

  /// No description provided for @errorAllocationConflict.
  ///
  /// In en, this message translates to:
  /// **'This driver or truck is already allocated.'**
  String get errorAllocationConflict;

  /// No description provided for @errorWishlistFull.
  ///
  /// In en, this message translates to:
  /// **'Your wish list is full.'**
  String get errorWishlistFull;

  /// No description provided for @errorWishlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one from your wish list can take this load. Offer it to everyone or change the selection.'**
  String get errorWishlistEmpty;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a moment.'**
  String get errorRateLimited;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileLabel;

  /// No description provided for @mobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get mobileInvalid;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameLabel;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Name must be 2 to 60 characters'**
  String get nameInvalid;

  /// No description provided for @roleQuestion.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get roleQuestion;

  /// No description provided for @roleRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose who you are'**
  String get roleRequired;

  /// No description provided for @consentText.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Use and Privacy Policy'**
  String get consentText;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept to continue'**
  String get consentRequired;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to +91 {mobile}'**
  String otpSentTo(String mobile);

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @signInInstead.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get signInInstead;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Tranix? Sign up'**
  String get noAccount;

  /// No description provided for @completeProfileBanner.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile to start'**
  String get completeProfileBanner;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'OTP sent'**
  String get otpSent;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @pdfFile.
  ///
  /// In en, this message translates to:
  /// **'PDF file'**
  String get pdfFile;

  /// No description provided for @basicDetails.
  ///
  /// In en, this message translates to:
  /// **'Name, email and address'**
  String get basicDetails;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailLabel;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailInvalid;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addressLine.
  ///
  /// In en, this message translates to:
  /// **'House / street'**
  String get addressLine;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village / town'**
  String get village;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pinCode;

  /// No description provided for @pinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 6-digit PIN code'**
  String get pinInvalid;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @roleDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get roleDetails;

  /// No description provided for @idProof.
  ///
  /// In en, this message translates to:
  /// **'ID proof'**
  String get idProof;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @changeMobile.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get changeMobile;

  /// No description provided for @newMobile.
  ///
  /// In en, this message translates to:
  /// **'New mobile number'**
  String get newMobile;

  /// No description provided for @verificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get verificationTitle;

  /// No description provided for @submitForVerification.
  ///
  /// In en, this message translates to:
  /// **'Submit for verification'**
  String get submitForVerification;

  /// No description provided for @statusNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get statusNotSubmitted;

  /// No description provided for @statusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get statusUnderReview;

  /// No description provided for @statusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusVerified;

  /// No description provided for @statusNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get statusNotVerified;

  /// No description provided for @underReviewInfo.
  ///
  /// In en, this message translates to:
  /// **'We are checking your details. This usually takes about {hours} hours.'**
  String underReviewInfo(int hours);

  /// No description provided for @notVerifiedInfo.
  ///
  /// In en, this message translates to:
  /// **'Some documents need to be uploaded again.'**
  String get notVerifiedInfo;

  /// No description provided for @verifiedInfo.
  ///
  /// In en, this message translates to:
  /// **'You are verified. You can now use all features.'**
  String get verifiedInfo;

  /// No description provided for @notSubmittedInfo.
  ///
  /// In en, this message translates to:
  /// **'Complete every item below, then submit for verification.'**
  String get notSubmittedInfo;

  /// No description provided for @checkUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check updates'**
  String get checkUpdates;

  /// No description provided for @uploadAgain.
  ///
  /// In en, this message translates to:
  /// **'Upload again'**
  String get uploadAgain;

  /// No description provided for @docPan.
  ///
  /// In en, this message translates to:
  /// **'PAN card'**
  String get docPan;

  /// No description provided for @docVoterId.
  ///
  /// In en, this message translates to:
  /// **'Voter ID'**
  String get docVoterId;

  /// No description provided for @docDrivingLicence.
  ///
  /// In en, this message translates to:
  /// **'Driving licence'**
  String get docDrivingLicence;

  /// No description provided for @docPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get docPhoto;

  /// No description provided for @docFnRegistrationCert.
  ///
  /// In en, this message translates to:
  /// **'Registration certificate'**
  String get docFnRegistrationCert;

  /// No description provided for @docOrgRegistrationCert.
  ///
  /// In en, this message translates to:
  /// **'Registration certificate'**
  String get docOrgRegistrationCert;

  /// No description provided for @docGstCert.
  ///
  /// In en, this message translates to:
  /// **'GST certificate'**
  String get docGstCert;

  /// No description provided for @docAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar (offline check)'**
  String get docAadhaar;

  /// No description provided for @docRc.
  ///
  /// In en, this message translates to:
  /// **'RC book'**
  String get docRc;

  /// No description provided for @docInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get docInsurance;

  /// No description provided for @docNationalPermit.
  ///
  /// In en, this message translates to:
  /// **'National permit'**
  String get docNationalPermit;

  /// No description provided for @documentType.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get documentType;

  /// No description provided for @docNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number'**
  String get docNumber;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get expiresOn;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}%'**
  String uploading(int percent);

  /// No description provided for @fileChosen.
  ///
  /// In en, this message translates to:
  /// **'{count} file(s) chosen'**
  String fileChosen(int count);

  /// No description provided for @docPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get docPending;

  /// No description provided for @docApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get docApproved;

  /// No description provided for @docRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get docRejected;

  /// No description provided for @rejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String rejectedReason(String reason);

  /// No description provided for @expiresOnDate.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String expiresOnDate(String date);

  /// No description provided for @addDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get addDocument;

  /// No description provided for @completeVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete verification'**
  String get completeVerificationTitle;

  /// No description provided for @completeVerificationBody.
  ///
  /// In en, this message translates to:
  /// **'You need a verified account to do this. Complete your profile and submit it for verification.'**
  String get completeVerificationBody;

  /// No description provided for @goToProfile.
  ///
  /// In en, this message translates to:
  /// **'Go to profile'**
  String get goToProfile;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @individual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessName;

  /// No description provided for @businessNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Business name (optional)'**
  String get businessNameOptional;

  /// No description provided for @gstinOptional.
  ///
  /// In en, this message translates to:
  /// **'GSTIN (optional)'**
  String get gstinOptional;

  /// No description provided for @panOptional.
  ///
  /// In en, this message translates to:
  /// **'PAN (optional)'**
  String get panOptional;

  /// No description provided for @networkName.
  ///
  /// In en, this message translates to:
  /// **'Network name'**
  String get networkName;

  /// No description provided for @registrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get registrationNumber;

  /// No description provided for @idType.
  ///
  /// In en, this message translates to:
  /// **'ID type'**
  String get idType;

  /// No description provided for @idNumber.
  ///
  /// In en, this message translates to:
  /// **'ID number'**
  String get idNumber;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get contactPerson;

  /// No description provided for @licenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Licence number'**
  String get licenceNumber;

  /// No description provided for @licenceValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Licence valid until'**
  String get licenceValidUntil;

  /// No description provided for @vehicleClasses.
  ///
  /// In en, this message translates to:
  /// **'Vehicle classes (e.g. HGMV, LMV)'**
  String get vehicleClasses;

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact (optional)'**
  String get emergencyContact;

  /// No description provided for @orgName.
  ///
  /// In en, this message translates to:
  /// **'Organization name'**
  String get orgName;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @mobileChanged.
  ///
  /// In en, this message translates to:
  /// **'Mobile number changed'**
  String get mobileChanged;

  /// No description provided for @postingChargeIs.
  ///
  /// In en, this message translates to:
  /// **'Posting charge ₹{amount}'**
  String postingChargeIs(int amount);

  /// No description provided for @tripChargeIs.
  ///
  /// In en, this message translates to:
  /// **'Trip charge ₹{amount}'**
  String tripChargeIs(int amount);

  /// No description provided for @lowBalanceWarning.
  ///
  /// In en, this message translates to:
  /// **'Low balance. Top up to keep using Tranix.'**
  String get lowBalanceWarning;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get topUp;

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Other amount (₹)'**
  String get otherAmount;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get amountInvalid;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allTypes;

  /// No description provided for @txnTopup.
  ///
  /// In en, this message translates to:
  /// **'Top-up'**
  String get txnTopup;

  /// No description provided for @txnPostingCharge.
  ///
  /// In en, this message translates to:
  /// **'Posting charge'**
  String get txnPostingCharge;

  /// No description provided for @txnTripCharge.
  ///
  /// In en, this message translates to:
  /// **'Trip charge'**
  String get txnTripCharge;

  /// No description provided for @txnRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get txnRefund;

  /// No description provided for @txnAdminCredit.
  ///
  /// In en, this message translates to:
  /// **'Tranix credit'**
  String get txnAdminCredit;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @downloadStatement.
  ///
  /// In en, this message translates to:
  /// **'Download statement'**
  String get downloadStatement;

  /// No description provided for @statementSaved.
  ///
  /// In en, this message translates to:
  /// **'Statement saved'**
  String get statementSaved;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @openingPayment.
  ///
  /// In en, this message translates to:
  /// **'Complete the payment in your browser, then come back.'**
  String get openingPayment;

  /// No description provided for @tabTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tabTrips;

  /// No description provided for @tabWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get tabWallet;

  /// No description provided for @tabTranix.
  ///
  /// In en, this message translates to:
  /// **'Tranix'**
  String get tabTranix;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @latestTranixMessage.
  ///
  /// In en, this message translates to:
  /// **'Tranix Announcements'**
  String get latestTranixMessage;

  /// No description provided for @latestTripUpdate.
  ///
  /// In en, this message translates to:
  /// **'Recent Updates'**
  String get latestTripUpdate;

  /// No description provided for @postLoad.
  ///
  /// In en, this message translates to:
  /// **'Post a Load'**
  String get postLoad;

  /// No description provided for @pickupSection.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupSection;

  /// No description provided for @goodsSection.
  ///
  /// In en, this message translates to:
  /// **'Goods'**
  String get goodsSection;

  /// No description provided for @dropSection.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get dropSection;

  /// No description provided for @receiverSection.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiverSection;

  /// No description provided for @paymentSection.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentSection;

  /// No description provided for @offerTo.
  ///
  /// In en, this message translates to:
  /// **'Offer to'**
  String get offerTo;

  /// No description provided for @pickupDate.
  ///
  /// In en, this message translates to:
  /// **'Pickup date'**
  String get pickupDate;

  /// No description provided for @windowFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get windowFrom;

  /// No description provided for @windowTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get windowTo;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get setLocation;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Location not set'**
  String get locationNotSet;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @landmarkOptional.
  ///
  /// In en, this message translates to:
  /// **'Landmark (optional)'**
  String get landmarkOptional;

  /// No description provided for @senderName.
  ///
  /// In en, this message translates to:
  /// **'Sender name'**
  String get senderName;

  /// No description provided for @senderMobile.
  ///
  /// In en, this message translates to:
  /// **'Sender mobile'**
  String get senderMobile;

  /// No description provided for @goodsType.
  ///
  /// In en, this message translates to:
  /// **'Goods type'**
  String get goodsType;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @weightTonnes.
  ///
  /// In en, this message translates to:
  /// **'Approx. weight (tonnes)'**
  String get weightTonnes;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleType;

  /// No description provided for @receiverName.
  ///
  /// In en, this message translates to:
  /// **'Receiver name'**
  String get receiverName;

  /// No description provided for @receiverMobile.
  ///
  /// In en, this message translates to:
  /// **'Receiver mobile'**
  String get receiverMobile;

  /// No description provided for @freightPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Freight paid by'**
  String get freightPaidBy;

  /// No description provided for @paidByMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get paidByMe;

  /// No description provided for @paidByReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get paidByReceiver;

  /// No description provided for @amountInr.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get amountInr;

  /// No description provided for @suggestedRange.
  ///
  /// In en, this message translates to:
  /// **'Similar trips: {min} – {max}'**
  String suggestedRange(String min, String max);

  /// No description provided for @estimateLine.
  ///
  /// In en, this message translates to:
  /// **'{km} · {hours} h drive · Delivery by {eta}'**
  String estimateLine(String km, String hours, String eta);

  /// No description provided for @offerEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get offerEveryone;

  /// No description provided for @offerWishlistFirst.
  ///
  /// In en, this message translates to:
  /// **'Wish list first (15 min, then everyone)'**
  String get offerWishlistFirst;

  /// No description provided for @offerWishlistOnly.
  ///
  /// In en, this message translates to:
  /// **'Wish list only'**
  String get offerWishlistOnly;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @postingChargeNote.
  ///
  /// In en, this message translates to:
  /// **'Posting charge {amount} — charged only when a driver accepts'**
  String postingChargeNote(String amount);

  /// No description provided for @confirmPost.
  ///
  /// In en, this message translates to:
  /// **'Post load'**
  String get confirmPost;

  /// No description provided for @posted.
  ///
  /// In en, this message translates to:
  /// **'Load posted'**
  String get posted;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @topUpToPost.
  ///
  /// In en, this message translates to:
  /// **'Top up {amount} to post'**
  String topUpToPost(String amount);

  /// No description provided for @editLoad.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLoad;

  /// No description provided for @cancelLoad.
  ///
  /// In en, this message translates to:
  /// **'Cancel load'**
  String get cancelLoad;

  /// No description provided for @cancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get cancelReason;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @cancelOutcomeFree.
  ///
  /// In en, this message translates to:
  /// **'No charges. Your Trust Score is not affected.'**
  String get cancelOutcomeFree;

  /// No description provided for @cancelOutcomeKept.
  ///
  /// In en, this message translates to:
  /// **'Charges are kept. Trust Score {points} unless the other party was at fault.'**
  String cancelOutcomeKept(String points);

  /// No description provided for @cancelSupportOnly.
  ///
  /// In en, this message translates to:
  /// **'After pickup, cancel only through Support.'**
  String get cancelSupportOnly;

  /// No description provided for @postAgain.
  ///
  /// In en, this message translates to:
  /// **'Post again'**
  String get postAgain;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @deliveryEstimate.
  ///
  /// In en, this message translates to:
  /// **'Delivery estimate'**
  String get deliveryEstimate;

  /// No description provided for @ongoingLoads.
  ///
  /// In en, this message translates to:
  /// **'Ongoing loads'**
  String get ongoingLoads;

  /// No description provided for @noLoads.
  ///
  /// In en, this message translates to:
  /// **'No loads yet'**
  String get noLoads;

  /// No description provided for @unitBags.
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get unitBags;

  /// No description provided for @unitCrates.
  ///
  /// In en, this message translates to:
  /// **'Crates'**
  String get unitCrates;

  /// No description provided for @unitBoxes.
  ///
  /// In en, this message translates to:
  /// **'Boxes'**
  String get unitBoxes;

  /// No description provided for @unitTonnes.
  ///
  /// In en, this message translates to:
  /// **'Tonnes'**
  String get unitTonnes;

  /// No description provided for @unitLitres.
  ///
  /// In en, this message translates to:
  /// **'Litres'**
  String get unitLitres;

  /// No description provided for @vehOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Open body'**
  String get vehOpenBody;

  /// No description provided for @vehClosedBody.
  ///
  /// In en, this message translates to:
  /// **'Closed body'**
  String get vehClosedBody;

  /// No description provided for @vehContainer.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get vehContainer;

  /// No description provided for @vehRefrigerated.
  ///
  /// In en, this message translates to:
  /// **'Refrigerated'**
  String get vehRefrigerated;

  /// No description provided for @vehTanker.
  ///
  /// In en, this message translates to:
  /// **'Tanker'**
  String get vehTanker;

  /// No description provided for @vehAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get vehAny;

  /// No description provided for @crPlansChanged.
  ///
  /// In en, this message translates to:
  /// **'My plans changed'**
  String get crPlansChanged;

  /// No description provided for @crGoodsNotReady.
  ///
  /// In en, this message translates to:
  /// **'Goods not ready'**
  String get crGoodsNotReady;

  /// No description provided for @crFoundOtherTruck.
  ///
  /// In en, this message translates to:
  /// **'Found another truck'**
  String get crFoundOtherTruck;

  /// No description provided for @crDriverNotReachable.
  ///
  /// In en, this message translates to:
  /// **'Driver not reachable'**
  String get crDriverNotReachable;

  /// No description provided for @crDriverDidNotCome.
  ///
  /// In en, this message translates to:
  /// **'Driver did not come'**
  String get crDriverDidNotCome;

  /// No description provided for @crDriverAskedMore.
  ///
  /// In en, this message translates to:
  /// **'Driver asked for more money'**
  String get crDriverAskedMore;

  /// No description provided for @crTruckBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Truck breakdown'**
  String get crTruckBreakdown;

  /// No description provided for @crEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get crEmergency;

  /// No description provided for @crShipperChangedDetails.
  ///
  /// In en, this message translates to:
  /// **'Shipper changed the details'**
  String get crShipperChangedDetails;

  /// No description provided for @crAmountNotAgreed.
  ///
  /// In en, this message translates to:
  /// **'Amount not agreed'**
  String get crAmountNotAgreed;

  /// No description provided for @crTooFar.
  ///
  /// In en, this message translates to:
  /// **'Too far'**
  String get crTooFar;

  /// No description provided for @crOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get crOther;

  /// No description provided for @loadDetails.
  ///
  /// In en, this message translates to:
  /// **'Load details'**
  String get loadDetails;

  /// No description provided for @sender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get sender;

  /// No description provided for @receiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiver;

  /// No description provided for @onDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get onDuty;

  /// No description provided for @offDuty.
  ///
  /// In en, this message translates to:
  /// **'Off duty'**
  String get offDuty;

  /// No description provided for @goOnDutyHint.
  ///
  /// In en, this message translates to:
  /// **'You are currently unavailable for new trip suggestions. Go on duty to receive suitable trips.'**
  String get goOnDutyHint;

  /// No description provided for @myTruck.
  ///
  /// In en, this message translates to:
  /// **'My truck'**
  String get myTruck;

  /// No description provided for @addTruck.
  ///
  /// In en, this message translates to:
  /// **'Add my truck'**
  String get addTruck;

  /// No description provided for @truckNumber.
  ///
  /// In en, this message translates to:
  /// **'Truck number'**
  String get truckNumber;

  /// No description provided for @capacityTonnes.
  ///
  /// In en, this message translates to:
  /// **'Capacity (tonnes)'**
  String get capacityTonnes;

  /// No description provided for @truckAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get truckAvailable;

  /// No description provided for @truckAllocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated'**
  String get truckAllocated;

  /// No description provided for @truckOnTrip.
  ///
  /// In en, this message translates to:
  /// **'On trip'**
  String get truckOnTrip;

  /// No description provided for @truckDocumentsPending.
  ///
  /// In en, this message translates to:
  /// **'Documents pending'**
  String get truckDocumentsPending;

  /// No description provided for @truckInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get truckInactive;

  /// No description provided for @truckDocuments.
  ///
  /// In en, this message translates to:
  /// **'Truck documents'**
  String get truckDocuments;

  /// No description provided for @invitationFrom.
  ///
  /// In en, this message translates to:
  /// **'{org} invited you to drive for them'**
  String invitationFrom(String org);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @suggestionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} trip suggestions'**
  String suggestionsAvailable(int count);

  /// No description provided for @expiringDocs.
  ///
  /// In en, this message translates to:
  /// **'Documents expiring soon'**
  String get expiringDocs;

  /// No description provided for @locker.
  ///
  /// In en, this message translates to:
  /// **'Document locker'**
  String get locker;

  /// No description provided for @truckAssignedBy.
  ///
  /// In en, this message translates to:
  /// **'Truck assigned by {org}'**
  String truckAssignedBy(String org);

  /// No description provided for @openTrip.
  ///
  /// In en, this message translates to:
  /// **'Open current trip'**
  String get openTrip;

  /// No description provided for @noTruckYet.
  ///
  /// In en, this message translates to:
  /// **'No truck yet'**
  String get noTruckYet;

  /// No description provided for @invitations.
  ///
  /// In en, this message translates to:
  /// **'Organization invitations'**
  String get invitations;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest pickup'**
  String get sortNearest;

  /// No description provided for @sortAmount.
  ///
  /// In en, this message translates to:
  /// **'Highest payment'**
  String get sortAmount;

  /// No description provided for @sortEarliest.
  ///
  /// In en, this message translates to:
  /// **'Earliest pickup'**
  String get sortEarliest;

  /// No description provided for @acceptTrip.
  ///
  /// In en, this message translates to:
  /// **'Accept trip'**
  String get acceptTrip;

  /// No description provided for @acceptConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept this trip?'**
  String get acceptConfirmTitle;

  /// No description provided for @acceptConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Amount {amount}. Trip charge {charge} is deducted now.'**
  String acceptConfirmBody(String amount, String charge);

  /// No description provided for @rejectTrip.
  ///
  /// In en, this message translates to:
  /// **'Not interested'**
  String get rejectTrip;

  /// No description provided for @rejectWhy.
  ///
  /// In en, this message translates to:
  /// **'Why not?'**
  String get rejectWhy;

  /// No description provided for @rrTooFar.
  ///
  /// In en, this message translates to:
  /// **'Too far'**
  String get rrTooFar;

  /// No description provided for @rrLowAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount too low'**
  String get rrLowAmount;

  /// No description provided for @rrWrongTruck.
  ///
  /// In en, this message translates to:
  /// **'Wrong truck'**
  String get rrWrongTruck;

  /// No description provided for @preferredTag.
  ///
  /// In en, this message translates to:
  /// **'Preferred by this shipper'**
  String get preferredTag;

  /// No description provided for @toPickup.
  ///
  /// In en, this message translates to:
  /// **'{km} away · {minutes} min to pickup'**
  String toPickup(String km, int minutes);

  /// No description provided for @topUpToSeeTrips.
  ///
  /// In en, this message translates to:
  /// **'Top up to see trips'**
  String get topUpToSeeTrips;

  /// No description provided for @noSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No trips available at the moment. New opportunities will appear here when suitable loads are available.'**
  String get noSuggestions;

  /// No description provided for @driverSection.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverSection;

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @tripAccepted.
  ///
  /// In en, this message translates to:
  /// **'Trip accepted'**
  String get tripAccepted;

  /// No description provided for @stepReachedPickup.
  ///
  /// In en, this message translates to:
  /// **'Reached pickup'**
  String get stepReachedPickup;

  /// No description provided for @stepEnterPickupOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter pickup OTP'**
  String get stepEnterPickupOtp;

  /// No description provided for @stepReachedDrop.
  ///
  /// In en, this message translates to:
  /// **'Reached destination'**
  String get stepReachedDrop;

  /// No description provided for @stepEnterDeliveryOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter delivery OTP'**
  String get stepEnterDeliveryOtp;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @requestAmount.
  ///
  /// In en, this message translates to:
  /// **'Request fare revision'**
  String get requestAmount;

  /// No description provided for @amountUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} used'**
  String amountUsed(int used, int limit);

  /// No description provided for @amountPendingWait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the shipper\'s answer'**
  String get amountPendingWait;

  /// No description provided for @newAmount.
  ///
  /// In en, this message translates to:
  /// **'New amount (₹)'**
  String get newAmount;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @sendAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendAction;

  /// No description provided for @cancelTrip.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get cancelTrip;

  /// No description provided for @outsideRadiusTitle.
  ///
  /// In en, this message translates to:
  /// **'You are {meters} m from the pin'**
  String outsideRadiusTitle(int meters);

  /// No description provided for @outsideRadiusBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us why you are not at the pin.'**
  String get outsideRadiusBody;

  /// No description provided for @otpAskSender.
  ///
  /// In en, this message translates to:
  /// **'Ask the sender for the 6-digit code'**
  String get otpAskSender;

  /// No description provided for @otpAskReceiver.
  ///
  /// In en, this message translates to:
  /// **'Ask the receiver for the 6-digit code'**
  String get otpAskReceiver;

  /// No description provided for @otpSentToMobile.
  ///
  /// In en, this message translates to:
  /// **'Sent to {mobile}'**
  String otpSentToMobile(String mobile);

  /// No description provided for @cantGetOtp.
  ///
  /// In en, this message translates to:
  /// **'Can\'t get OTP?'**
  String get cantGetOtp;

  /// No description provided for @helpNote.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get helpNote;

  /// No description provided for @helpSent.
  ///
  /// In en, this message translates to:
  /// **'Help request sent. Tranix will call you.'**
  String get helpSent;

  /// No description provided for @noActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'No active trip. Accept a suggestion to start.'**
  String get noActiveTrip;

  /// No description provided for @locationExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your location while on duty and on trips'**
  String get locationExplainTitle;

  /// No description provided for @dutyLocationNotice.
  ///
  /// In en, this message translates to:
  /// **'On duty · finding loads near you'**
  String get dutyLocationNotice;

  /// No description provided for @locationExplainBody.
  ///
  /// In en, this message translates to:
  /// **'While you are on duty, Tranix updates your location when you move, so you get loads near you. During a trip, the shipper and receiver can see the truck. A notification shows while it is on. Going off duty stops it.'**
  String get locationExplainBody;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @tripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Tranix trip {code} in progress'**
  String tripInProgress(String code);

  /// No description provided for @layerPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get layerPetrol;

  /// No description provided for @layerWeighbridge.
  ///
  /// In en, this message translates to:
  /// **'Weighbridge'**
  String get layerWeighbridge;

  /// No description provided for @layerPuncture.
  ///
  /// In en, this message translates to:
  /// **'Puncture'**
  String get layerPuncture;

  /// No description provided for @layerToll.
  ///
  /// In en, this message translates to:
  /// **'Toll'**
  String get layerToll;

  /// No description provided for @layerRestrictions.
  ///
  /// In en, this message translates to:
  /// **'Restrictions'**
  String get layerRestrictions;

  /// No description provided for @noEntryHours.
  ///
  /// In en, this message translates to:
  /// **'No entry {from}–{to}'**
  String noEntryHours(String from, String to);

  /// No description provided for @amountRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Amount request'**
  String get amountRequestTitle;

  /// No description provided for @amountRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Driver asks {amount}: {reason}'**
  String amountRequestBody(String amount, String reason);

  /// No description provided for @answerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by {time}'**
  String answerBy(String time);

  /// No description provided for @rejectKeepsAmount.
  ///
  /// In en, this message translates to:
  /// **'Rejecting keeps the current amount; the trip continues.'**
  String get rejectKeepsAmount;

  /// No description provided for @pickupOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup OTP'**
  String get pickupOtpTitle;

  /// No description provided for @deliveryOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery OTP'**
  String get deliveryOtpTitle;

  /// No description provided for @shareAfterLoading.
  ///
  /// In en, this message translates to:
  /// **'Share this code with the driver after loading.'**
  String get shareAfterLoading;

  /// No description provided for @shareAfterChecking.
  ///
  /// In en, this message translates to:
  /// **'Share only after checking the goods.'**
  String get shareAfterChecking;

  /// No description provided for @liveTracking.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get liveTracking;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Truck seen {time}'**
  String lastSeen(String time);

  /// No description provided for @routeNormal.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get routeNormal;

  /// No description provided for @routeSlow.
  ///
  /// In en, this message translates to:
  /// **'Running slow'**
  String get routeSlow;

  /// No description provided for @routeFast.
  ///
  /// In en, this message translates to:
  /// **'Running fast'**
  String get routeFast;

  /// No description provided for @etaAt.
  ///
  /// In en, this message translates to:
  /// **'ETA {time}'**
  String etaAt(String time);

  /// No description provided for @pickupAt.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupAt;

  /// No description provided for @dropAt.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get dropAt;

  /// No description provided for @callSender.
  ///
  /// In en, this message translates to:
  /// **'Call sender'**
  String get callSender;

  /// No description provided for @callReceiver.
  ///
  /// In en, this message translates to:
  /// **'Call receiver'**
  String get callReceiver;

  /// No description provided for @callShipper.
  ///
  /// In en, this message translates to:
  /// **'Call shipper'**
  String get callShipper;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get markPaid;

  /// No description provided for @paymentMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get paymentMode;

  /// No description provided for @modeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get modeCash;

  /// No description provided for @modeUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get modeUpi;

  /// No description provided for @modeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get modeBank;

  /// No description provided for @referenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get referenceOptional;

  /// No description provided for @confirmReceived.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment received'**
  String get confirmReceived;

  /// No description provided for @disputePayment.
  ///
  /// In en, this message translates to:
  /// **'Dispute'**
  String get disputePayment;

  /// No description provided for @disputeReason.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get disputeReason;

  /// No description provided for @paidVia.
  ///
  /// In en, this message translates to:
  /// **'{amount} by {mode}'**
  String paidVia(String amount, String mode);

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @tripsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String tripsCount(int count);

  /// No description provided for @agreedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total agreed amount'**
  String get agreedTotal;

  /// No description provided for @receivedTotal.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get receivedTotal;

  /// No description provided for @pendingTotal.
  ///
  /// In en, this message translates to:
  /// **'Amount pending'**
  String get pendingTotal;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rateTitle(String name);

  /// No description provided for @rateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get rateLater;

  /// No description provided for @submitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitAction;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get commentOptional;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @trustHowBody.
  ///
  /// In en, this message translates to:
  /// **'Your score starts at 70 (out of 100). On-time trips, good ratings and on-time payments raise it; late trips, cancellations after acceptance and lost disputes lower it.'**
  String get trustHowBody;

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'No changes yet'**
  String get noEvents;

  /// No description provided for @evOnTime.
  ///
  /// In en, this message translates to:
  /// **'Trip on time'**
  String get evOnTime;

  /// No description provided for @evLateDelivery.
  ///
  /// In en, this message translates to:
  /// **'Late delivery'**
  String get evLateDelivery;

  /// No description provided for @evLatePickup.
  ///
  /// In en, this message translates to:
  /// **'Late pickup'**
  String get evLatePickup;

  /// No description provided for @evCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled after acceptance'**
  String get evCancelled;

  /// No description provided for @evRating.
  ///
  /// In en, this message translates to:
  /// **'Rating received'**
  String get evRating;

  /// No description provided for @evPaymentOnTime.
  ///
  /// In en, this message translates to:
  /// **'Payment on time'**
  String get evPaymentOnTime;

  /// No description provided for @evDisputeLost.
  ///
  /// In en, this message translates to:
  /// **'Dispute lost'**
  String get evDisputeLost;

  /// No description provided for @evAdmin.
  ///
  /// In en, this message translates to:
  /// **'Adjusted by Tranix'**
  String get evAdmin;

  /// No description provided for @evComplaint.
  ///
  /// In en, this message translates to:
  /// **'Verified complaint'**
  String get evComplaint;

  /// No description provided for @evDriverCancelled.
  ///
  /// In en, this message translates to:
  /// **'Driver cancelled'**
  String get evDriverCancelled;

  /// No description provided for @myList.
  ///
  /// In en, this message translates to:
  /// **'Saved Trucks'**
  String get myList;

  /// No description provided for @fromMyTrips.
  ///
  /// In en, this message translates to:
  /// **'Previous Trips'**
  String get fromMyTrips;

  /// No description provided for @findOrganization.
  ///
  /// In en, this message translates to:
  /// **'Find Transporters'**
  String get findOrganization;

  /// No description provided for @searchOrgHint.
  ///
  /// In en, this message translates to:
  /// **'Organization name or code'**
  String get searchOrgHint;

  /// No description provided for @addToWishlist.
  ///
  /// In en, this message translates to:
  /// **'Add to wish list'**
  String get addToWishlist;

  /// No description provided for @addedToWishlist.
  ///
  /// In en, this message translates to:
  /// **'Added to your wish list'**
  String get addedToWishlist;

  /// No description provided for @wishlistCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String wishlistCount(int count, int max);

  /// No description provided for @tripsTogether.
  ///
  /// In en, this message translates to:
  /// **'{count} trips together'**
  String tripsTogether(int count);

  /// No description provided for @availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @wishlistEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add trucks from your past trips or search verified Organizations.'**
  String get wishlistEmptyHint;

  /// No description provided for @noCandidates.
  ///
  /// In en, this message translates to:
  /// **'No trucks or Organizations from your trips to add.'**
  String get noCandidates;

  /// No description provided for @chooseEntries.
  ///
  /// In en, this message translates to:
  /// **'Who gets it first'**
  String get chooseEntries;

  /// No description provided for @manageWishlist.
  ///
  /// In en, this message translates to:
  /// **'Manage wish list'**
  String get manageWishlist;

  /// No description provided for @wishlistFirstBanner.
  ///
  /// In en, this message translates to:
  /// **'Offered to your wish list until {time}, then to everyone.'**
  String wishlistFirstBanner(String time);

  /// No description provided for @wishlistOnlyBanner.
  ///
  /// In en, this message translates to:
  /// **'Offered only to your wish list.'**
  String get wishlistOnlyBanner;

  /// No description provided for @openToEveryone.
  ///
  /// In en, this message translates to:
  /// **'Open to everyone'**
  String get openToEveryone;

  /// No description provided for @trucksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} trucks'**
  String trucksCount(int count);

  /// No description provided for @organizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organizationLabel;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @idNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Does not match the chosen ID type'**
  String get idNumberInvalid;

  /// No description provided for @addFarmer.
  ///
  /// In en, this message translates to:
  /// **'Add farmer'**
  String get addFarmer;

  /// No description provided for @editFarmer.
  ///
  /// In en, this message translates to:
  /// **'Edit farmer'**
  String get editFarmer;

  /// No description provided for @aadhaarLast4Optional.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar last 4 digits (optional)'**
  String get aadhaarLast4Optional;

  /// No description provided for @aadhaarLast4Invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter only the last 4 digits'**
  String get aadhaarLast4Invalid;

  /// No description provided for @landAcresOptional.
  ///
  /// In en, this message translates to:
  /// **'Land holding in acres (optional)'**
  String get landAcresOptional;

  /// No description provided for @farmerConsent.
  ///
  /// In en, this message translates to:
  /// **'The farmer agreed to share these details with Tranix'**
  String get farmerConsent;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @noFarmers.
  ///
  /// In en, this message translates to:
  /// **'No farmers yet. Add your first farmer.'**
  String get noFarmers;

  /// No description provided for @searchFarmers.
  ///
  /// In en, this message translates to:
  /// **'Search by name, mobile or village'**
  String get searchFarmers;

  /// No description provided for @postForFarmer.
  ///
  /// In en, this message translates to:
  /// **'Create Request for a Farmer'**
  String get postForFarmer;

  /// No description provided for @chooseFarmer.
  ///
  /// In en, this message translates to:
  /// **'Choose a farmer'**
  String get chooseFarmer;

  /// No description provided for @postedFor.
  ///
  /// In en, this message translates to:
  /// **'Posted for {name}'**
  String postedFor(String name);

  /// No description provided for @allFarmers.
  ///
  /// In en, this message translates to:
  /// **'All farmers'**
  String get allFarmers;

  /// No description provided for @senderLockedFarmer.
  ///
  /// In en, this message translates to:
  /// **'The farmer is the sender and gets the pickup OTP.'**
  String get senderLockedFarmer;

  /// No description provided for @activeTrips.
  ///
  /// In en, this message translates to:
  /// **'Active trips'**
  String get activeTrips;

  /// No description provided for @shippersPreferYou.
  ///
  /// In en, this message translates to:
  /// **'Shippers who prefer you'**
  String get shippersPreferYou;

  /// No description provided for @idleLabel.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get idleLabel;

  /// No description provided for @docsExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Documents expiring in 30 days'**
  String get docsExpiringSoon;

  /// No description provided for @notAllocated.
  ///
  /// In en, this message translates to:
  /// **'Not allocated'**
  String get notAllocated;

  /// No description provided for @addOrgTruck.
  ///
  /// In en, this message translates to:
  /// **'Register Truck'**
  String get addOrgTruck;

  /// No description provided for @inviteDriver.
  ///
  /// In en, this message translates to:
  /// **'Invite driver'**
  String get inviteDriver;

  /// No description provided for @invitedLabel.
  ///
  /// In en, this message translates to:
  /// **'Invited — waiting to join'**
  String get invitedLabel;

  /// No description provided for @allocateAction.
  ///
  /// In en, this message translates to:
  /// **'Assign Truck'**
  String get allocateAction;

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeAction;

  /// No description provided for @pausedLabel.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedLabel;

  /// No description provided for @removeAllocation.
  ///
  /// In en, this message translates to:
  /// **'Remove allocation'**
  String get removeAllocation;

  /// No description provided for @performanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performanceTitle;

  /// No description provided for @onTimePct.
  ///
  /// In en, this message translates to:
  /// **'{pct}% on time'**
  String onTimePct(int pct);

  /// No description provided for @earnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earnedLabel;

  /// No description provided for @cancellationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancellations'**
  String get cancellationsLabel;

  /// No description provided for @byDriver.
  ///
  /// In en, this message translates to:
  /// **'By driver'**
  String get byDriver;

  /// No description provided for @byTruck.
  ///
  /// In en, this message translates to:
  /// **'By truck'**
  String get byTruck;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @csvSaved.
  ///
  /// In en, this message translates to:
  /// **'Trips saved as CSV'**
  String get csvSaved;

  /// No description provided for @lastSeenAt.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String lastSeenAt(String time);

  /// No description provided for @noLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'No live location (not on a trip)'**
  String get noLiveLocation;

  /// No description provided for @chooseTruck.
  ///
  /// In en, this message translates to:
  /// **'Choose a truck'**
  String get chooseTruck;

  /// No description provided for @chooseDriver.
  ///
  /// In en, this message translates to:
  /// **'Choose a driver'**
  String get chooseDriver;

  /// No description provided for @deactivateTruck.
  ///
  /// In en, this message translates to:
  /// **'Deactivate truck'**
  String get deactivateTruck;

  /// No description provided for @noTrucksYet.
  ///
  /// In en, this message translates to:
  /// **'No trucks yet. Add your first truck.'**
  String get noTrucksYet;

  /// No description provided for @noDriversYet.
  ///
  /// In en, this message translates to:
  /// **'No drivers yet. Invite your first driver.'**
  String get noDriversYet;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get noTrips;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allItems;

  /// No description provided for @incomingLoads.
  ///
  /// In en, this message translates to:
  /// **'Incoming loads'**
  String get incomingLoads;

  /// No description provided for @noIncomingLoads.
  ///
  /// In en, this message translates to:
  /// **'No loads on the way to you.'**
  String get noIncomingLoads;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delivery'**
  String get receiptTitle;

  /// No description provided for @receiptPhotos.
  ///
  /// In en, this message translates to:
  /// **'Upload 1–5 photos of the received goods or delivery receipt.'**
  String get receiptPhotos;

  /// No description provided for @conditionFull.
  ///
  /// In en, this message translates to:
  /// **'Received in full'**
  String get conditionFull;

  /// No description provided for @conditionDamage.
  ///
  /// In en, this message translates to:
  /// **'Shortage or damage'**
  String get conditionDamage;

  /// No description provided for @remarksLabel.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarksLabel;

  /// No description provided for @remarksRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the shortage or damage'**
  String get remarksRequired;

  /// No description provided for @receiptSent.
  ///
  /// In en, this message translates to:
  /// **'Delivery confirmation submitted successfully.'**
  String get receiptSent;

  /// No description provided for @expectedDelivery.
  ///
  /// In en, this message translates to:
  /// **'Expected {time}'**
  String expectedDelivery(String time);

  /// No description provided for @newTicket.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newTicket;

  /// No description provided for @noTickets.
  ///
  /// In en, this message translates to:
  /// **'No support requests yet.'**
  String get noTickets;

  /// No description provided for @ticketType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ticketType;

  /// No description provided for @ticketComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get ticketComplaint;

  /// No description provided for @ticketFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get ticketFeedback;

  /// No description provided for @ticketWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get ticketWallet;

  /// No description provided for @ticketPaymentDispute.
  ///
  /// In en, this message translates to:
  /// **'Payment dispute'**
  String get ticketPaymentDispute;

  /// No description provided for @ticketOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get ticketOthers;

  /// No description provided for @otherTopic.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get otherTopic;

  /// No description provided for @tripOptional.
  ///
  /// In en, this message translates to:
  /// **'Trip (optional)'**
  String get tripOptional;

  /// No description provided for @tripRequired.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get tripRequired;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @photosUpTo3.
  ///
  /// In en, this message translates to:
  /// **'Photos (up to 3)'**
  String get photosUpTo3;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get writeMessage;

  /// No description provided for @reopenAction.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopenAction;

  /// No description provided for @ticketOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ticketOpen;

  /// No description provided for @ticketClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ticketClosed;

  /// No description provided for @closedReason.
  ///
  /// In en, this message translates to:
  /// **'Closed: {reason}'**
  String closedReason(String reason);

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @tranixSupport.
  ///
  /// In en, this message translates to:
  /// **'Tranix support'**
  String get tranixSupport;

  /// No description provided for @ticketCreated.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Tranix support will reply here.'**
  String get ticketCreated;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @draftNotice.
  ///
  /// In en, this message translates to:
  /// **'Draft — pending legal review'**
  String get draftNotice;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Tranix will delete your account and personal data after any active trips and payments are closed. Records the law requires are kept.'**
  String get deleteAccountBody;

  /// No description provided for @deleteReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get deleteReason;

  /// No description provided for @deleteRequested.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Tranix support will confirm here.'**
  String get deleteRequested;

  /// No description provided for @searchPlace.
  ///
  /// In en, this message translates to:
  /// **'Search a place or address'**
  String get searchPlace;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverAddress;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the address you were given, e.g. abc.ngrok-free.dev. Leave empty for the default.'**
  String get serverAddressHint;

  /// No description provided for @windowInPast.
  ///
  /// In en, this message translates to:
  /// **'Pickup time has already passed'**
  String get windowInPast;

  /// No description provided for @windowEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time'**
  String get windowEndBeforeStart;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @replaceDraftBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces the load you were filling in.'**
  String get replaceDraftBody;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @landAcresInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter land in acres, e.g. 2.5'**
  String get landAcresInvalid;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @notAllowedOnTrip.
  ///
  /// In en, this message translates to:
  /// **'Not possible during a trip'**
  String get notAllowedOnTrip;

  /// No description provided for @errorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'This number is not registered. Sign up first.'**
  String get errorAccountNotFound;

  /// No description provided for @registerFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Register first to get an OTP and start using Tranix.'**
  String get registerFirstHint;

  /// No description provided for @registerNow.
  ///
  /// In en, this message translates to:
  /// **'Register now'**
  String get registerNow;

  /// No description provided for @alreadyRegisteredHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with this number instead.'**
  String get alreadyRegisteredHint;

  /// No description provided for @pickMonthYear.
  ///
  /// In en, this message translates to:
  /// **'Select MM/YYYY'**
  String get pickMonthYear;

  /// No description provided for @validityMonthHint.
  ///
  /// In en, this message translates to:
  /// **'Month and year printed on the document'**
  String get validityMonthHint;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get actionView;

  /// No description provided for @requiredTag.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredTag;

  /// No description provided for @optionalTag.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalTag;

  /// No description provided for @requiredLegend.
  ///
  /// In en, this message translates to:
  /// **'Fields marked * are required'**
  String get requiredLegend;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Completed · 100%'**
  String get stepDone;

  /// No description provided for @stepNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done · 0%'**
  String get stepNotDone;

  /// No description provided for @verifyStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Steps to get verified'**
  String get verifyStepsTitle;

  /// No description provided for @overallProgress.
  ///
  /// In en, this message translates to:
  /// **'Profile {percent}% complete'**
  String overallProgress(int percent);

  /// No description provided for @stepsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} required step(s) left'**
  String stepsLeft(int count);

  /// No description provided for @stepBasicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Name and address'**
  String get stepBasicsTitle;

  /// No description provided for @stepBasicsHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name and address with PIN code.'**
  String get stepBasicsHint;

  /// No description provided for @stepPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'1 clear photo of your face · JPG or PNG.'**
  String get stepPhotoHint;

  /// No description provided for @stepIdHint.
  ///
  /// In en, this message translates to:
  /// **'Any ONE: PAN card, Voter ID or Driving licence · 1–3 files (front and back).'**
  String get stepIdHint;

  /// No description provided for @stepRoleHint.
  ///
  /// In en, this message translates to:
  /// **'Details about your account. Fields marked * are required.'**
  String get stepRoleHint;

  /// No description provided for @stepLicenceHint.
  ///
  /// In en, this message translates to:
  /// **'Driving licence, front and back · 1–3 files · licence number and valid-until month.'**
  String get stepLicenceHint;

  /// No description provided for @stepCertHint.
  ///
  /// In en, this message translates to:
  /// **'Registration certificate · 1–3 files.'**
  String get stepCertHint;

  /// No description provided for @fileRules.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or PDF · max 10 MB each'**
  String get fileRules;

  /// No description provided for @optionalDocsTitle.
  ///
  /// In en, this message translates to:
  /// **'Other documents'**
  String get optionalDocsTitle;

  /// No description provided for @optionalDocsHint.
  ///
  /// In en, this message translates to:
  /// **'Not needed for verification. You can add a GST certificate if you have one.'**
  String get optionalDocsHint;

  /// No description provided for @reviewAndSubmit.
  ///
  /// In en, this message translates to:
  /// **'Review & submit'**
  String get reviewAndSubmit;

  /// No description provided for @completeStepsToSubmit.
  ///
  /// In en, this message translates to:
  /// **'Finish every required step to review and submit.'**
  String get completeStepsToSubmit;

  /// No description provided for @verifyReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your details'**
  String get verifyReviewTitle;

  /// No description provided for @reviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Our team checks these details against your documents. Make sure everything is correct, then submit.'**
  String get reviewIntro;

  /// No description provided for @confirmDetailsCorrect.
  ///
  /// In en, this message translates to:
  /// **'I confirm these details and documents are correct'**
  String get confirmDetailsCorrect;

  /// No description provided for @submittedForVerification.
  ///
  /// In en, this message translates to:
  /// **'Submitted for verification'**
  String get submittedForVerification;

  /// No description provided for @whatToUpload.
  ///
  /// In en, this message translates to:
  /// **'What to upload'**
  String get whatToUpload;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} files'**
  String filesCount(int count, int max);

  /// No description provided for @maxFilesReached.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {max} file(s)'**
  String maxFilesReached(int max);

  /// No description provided for @addFile.
  ///
  /// In en, this message translates to:
  /// **'Add file'**
  String get addFile;

  /// No description provided for @uploadedDocument.
  ///
  /// In en, this message translates to:
  /// **'Uploaded document'**
  String get uploadedDocument;

  /// No description provided for @editToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap Edit to change this document.'**
  String get editToChange;

  /// No description provided for @replaceFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Remove the old file and add the new one, then save.'**
  String get replaceFilesHint;

  /// No description provided for @savedFile.
  ///
  /// In en, this message translates to:
  /// **'Saved file'**
  String get savedFile;

  /// No description provided for @noValue.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get noValue;

  /// No description provided for @addTruckDriver.
  ///
  /// In en, this message translates to:
  /// **'Add truck / driver'**
  String get addTruckDriver;

  /// No description provided for @workedWithBefore.
  ///
  /// In en, this message translates to:
  /// **'Worked with before'**
  String get workedWithBefore;

  /// No description provided for @findKnownDriver.
  ///
  /// In en, this message translates to:
  /// **'Find a driver I know'**
  String get findKnownDriver;

  /// No description provided for @findKnownDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the full truck number (e.g. TN57AB1234) or the driver\'s 10-digit mobile. Only verified drivers are shown.'**
  String get findKnownDriverHint;

  /// No description provided for @truckOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Truck number or driver mobile'**
  String get truckOrMobile;

  /// No description provided for @noKnownDriverFound.
  ///
  /// In en, this message translates to:
  /// **'No verified driver found. Check the number and try again.'**
  String get noKnownDriverFound;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @welcomeLpTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeLpTitle(String name);

  /// No description provided for @welcomeLpBody.
  ///
  /// In en, this message translates to:
  /// **'Tranix finds verified trucks for your goods and lets you follow every trip until delivery.'**
  String get welcomeLpBody;

  /// No description provided for @welcomeLp1.
  ///
  /// In en, this message translates to:
  /// **'Post a load and get matched with nearby verified drivers'**
  String get welcomeLp1;

  /// No description provided for @welcomeLp2.
  ///
  /// In en, this message translates to:
  /// **'Track the truck live and share the delivery OTP with the receiver'**
  String get welcomeLp2;

  /// No description provided for @welcomeLp3.
  ///
  /// In en, this message translates to:
  /// **'Keep favourite trucks in your wish list'**
  String get welcomeLp3;

  /// No description provided for @welcomeFnTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeFnTitle(String name);

  /// No description provided for @welcomeFnBody.
  ///
  /// In en, this message translates to:
  /// **'Move your farmers\' produce with verified trucks and keep every farmer informed.'**
  String get welcomeFnBody;

  /// No description provided for @welcomeFn1.
  ///
  /// In en, this message translates to:
  /// **'Add your farmers once and post loads for them'**
  String get welcomeFn1;

  /// No description provided for @welcomeFn2.
  ///
  /// In en, this message translates to:
  /// **'Farmers get the pickup OTP and a tracking link by SMS'**
  String get welcomeFn2;

  /// No description provided for @welcomeFn3.
  ///
  /// In en, this message translates to:
  /// **'Track every trip until delivery'**
  String get welcomeFn3;

  /// No description provided for @welcomeDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeDriverTitle(String name);

  /// No description provided for @welcomeDriverBody.
  ///
  /// In en, this message translates to:
  /// **'Find loads near you, accept the ones that suit your truck and get paid for every trip.'**
  String get welcomeDriverBody;

  /// No description provided for @welcomeDriver1.
  ///
  /// In en, this message translates to:
  /// **'Go on duty to receive trip suggestions'**
  String get welcomeDriver1;

  /// No description provided for @welcomeDriver2.
  ///
  /// In en, this message translates to:
  /// **'Use the OTP at pickup and delivery'**
  String get welcomeDriver2;

  /// No description provided for @welcomeDriver3.
  ///
  /// In en, this message translates to:
  /// **'Keep your licence and truck documents valid'**
  String get welcomeDriver3;

  /// No description provided for @welcomeOrgTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeOrgTitle(String name);

  /// No description provided for @welcomeOrgBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your fleet, assign drivers and track transportation activities from one place.'**
  String get welcomeOrgBody;

  /// No description provided for @welcomeOrg1.
  ///
  /// In en, this message translates to:
  /// **'Add trucks and invite your drivers'**
  String get welcomeOrg1;

  /// No description provided for @welcomeOrg2.
  ///
  /// In en, this message translates to:
  /// **'Allocate a truck to each driver'**
  String get welcomeOrg2;

  /// No description provided for @welcomeOrg3.
  ///
  /// In en, this message translates to:
  /// **'Follow trips and earnings in one place'**
  String get welcomeOrg3;

  /// No description provided for @welcomeReceiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeReceiverTitle(String name);

  /// No description provided for @welcomeReceiverBody.
  ///
  /// In en, this message translates to:
  /// **'See the goods coming to you, know when they arrive and confirm delivery.'**
  String get welcomeReceiverBody;

  /// No description provided for @welcomeReceiver1.
  ///
  /// In en, this message translates to:
  /// **'Track incoming loads live'**
  String get welcomeReceiver1;

  /// No description provided for @welcomeReceiver2.
  ///
  /// In en, this message translates to:
  /// **'Give the delivery OTP only when the goods reach you'**
  String get welcomeReceiver2;

  /// No description provided for @welcomeReceiver3.
  ///
  /// In en, this message translates to:
  /// **'Report the condition of the goods with photos'**
  String get welcomeReceiver3;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchLabel;

  /// No description provided for @searchDrivers.
  ///
  /// In en, this message translates to:
  /// **'Name, mobile or truck'**
  String get searchDrivers;

  /// No description provided for @searchTrucks.
  ///
  /// In en, this message translates to:
  /// **'Truck number or driver'**
  String get searchTrucks;

  /// No description provided for @searchTrips.
  ///
  /// In en, this message translates to:
  /// **'Code, goods or place'**
  String get searchTrips;

  /// No description provided for @searchLoads.
  ///
  /// In en, this message translates to:
  /// **'Search by Load ID, commodity or location'**
  String get searchLoads;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search or filters'**
  String get noMatches;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearFilters;

  /// No description provided for @filterInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get filterInvited;

  /// No description provided for @docsVerified.
  ///
  /// In en, this message translates to:
  /// **'Documents verified'**
  String get docsVerified;

  /// No description provided for @docsExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get docsExpiring;

  /// No description provided for @docsExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get docsExpired;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get noDocuments;

  /// No description provided for @viewTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get viewTransactions;

  /// No description provided for @pendingActions.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get pendingActions;

  /// No description provided for @noPendingActions.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention'**
  String get noPendingActions;

  /// No description provided for @alertUnallocated.
  ///
  /// In en, this message translates to:
  /// **'Drivers without a truck'**
  String get alertUnallocated;

  /// No description provided for @operationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Operations summary'**
  String get operationsTitle;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @recentTrips.
  ///
  /// In en, this message translates to:
  /// **'Recent trips'**
  String get recentTrips;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @paymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentLabel;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get tripDetails;

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get trackingTitle;

  /// No description provided for @assignedDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get assignedDriver;

  /// No description provided for @assignedTruck.
  ///
  /// In en, this message translates to:
  /// **'Truck'**
  String get assignedTruck;

  /// No description provided for @pickupTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupTimeLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @navIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming Loads'**
  String get navIncoming;

  /// No description provided for @incomingLoadsHint.
  ///
  /// In en, this message translates to:
  /// **'View loads coming to you, track ongoing deliveries and confirm receipt.'**
  String get incomingLoadsHint;

  /// No description provided for @filterAwaitingPickup.
  ///
  /// In en, this message translates to:
  /// **'Before pickup'**
  String get filterAwaitingPickup;

  /// No description provided for @filterInTransit.
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get filterInTransit;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortDefault.
  ///
  /// In en, this message translates to:
  /// **'Default order'**
  String get sortDefault;

  /// No description provided for @sortEtaSoonest.
  ///
  /// In en, this message translates to:
  /// **'Arriving first'**
  String get sortEtaSoonest;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Pickup date (newest)'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest pickup'**
  String get sortOldest;

  /// No description provided for @actionTrack.
  ///
  /// In en, this message translates to:
  /// **'Track Load'**
  String get actionTrack;

  /// No description provided for @actionShowOtp.
  ///
  /// In en, this message translates to:
  /// **'Show delivery OTP'**
  String get actionShowOtp;

  /// No description provided for @actionViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Load Details'**
  String get actionViewDetails;

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 photos'**
  String photoCount(int count);

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo to submit'**
  String get photoRequired;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get addNote;

  /// No description provided for @confirmReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm delivery?'**
  String get confirmReceiptTitle;

  /// No description provided for @confirmReceiptBody.
  ///
  /// In en, this message translates to:
  /// **'Please check that the goods received and the uploaded photos are correct. Once submitted, the confirmation is recorded against this load.'**
  String get confirmReceiptBody;

  /// No description provided for @postNewLoad.
  ///
  /// In en, this message translates to:
  /// **'Post a New Load'**
  String get postNewLoad;

  /// No description provided for @postTransportRequest.
  ///
  /// In en, this message translates to:
  /// **'Post a Transport Request'**
  String get postTransportRequest;

  /// No description provided for @myLoads.
  ///
  /// In en, this message translates to:
  /// **'My Loads'**
  String get myLoads;

  /// No description provided for @myActiveRequests.
  ///
  /// In en, this message translates to:
  /// **'My Active Requests'**
  String get myActiveRequests;

  /// No description provided for @tabOngoingTrips.
  ///
  /// In en, this message translates to:
  /// **'Ongoing Trips'**
  String get tabOngoingTrips;

  /// No description provided for @tabActiveLoads.
  ///
  /// In en, this message translates to:
  /// **'Active Loads'**
  String get tabActiveLoads;

  /// No description provided for @tabRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get tabRecentActivity;

  /// No description provided for @emptyOngoing.
  ///
  /// In en, this message translates to:
  /// **'No trips are running. A load appears here once a driver accepts it.'**
  String get emptyOngoing;

  /// No description provided for @emptyActive.
  ///
  /// In en, this message translates to:
  /// **'No loads are waiting for a driver. Post a load to find one.'**
  String get emptyActive;

  /// No description provided for @emptyActivity.
  ///
  /// In en, this message translates to:
  /// **'No recent trip updates yet.'**
  String get emptyActivity;

  /// No description provided for @navLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Load History'**
  String get navLoadHistory;

  /// No description provided for @viewLoadDetails.
  ///
  /// In en, this message translates to:
  /// **'View Load Details'**
  String get viewLoadDetails;

  /// No description provided for @paymentPaidDriver.
  ///
  /// In en, this message translates to:
  /// **'Marked paid, please confirm'**
  String get paymentPaidDriver;

  /// No description provided for @pickupDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup Details'**
  String get pickupDetailsTitle;

  /// No description provided for @senderInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Sender Information'**
  String get senderInfoTitle;

  /// No description provided for @goodsDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goods Details'**
  String get goodsDetailsTitle;

  /// No description provided for @dropDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop Details'**
  String get dropDetailsTitle;

  /// No description provided for @receiverInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Receiver Information'**
  String get receiverInfoTitle;

  /// No description provided for @paymentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get paymentDetailsTitle;

  /// No description provided for @offerPrefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer Preferences'**
  String get offerPrefsTitle;

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stepDetails;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @stepPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get stepPosted;

  /// No description provided for @histAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get histAll;

  /// No description provided for @histCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get histCompleted;

  /// No description provided for @histCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get histCancelled;

  /// No description provided for @searchByLoadId.
  ///
  /// In en, this message translates to:
  /// **'Search by Load ID'**
  String get searchByLoadId;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRange;

  /// No description provided for @clearDates.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get clearDates;

  /// No description provided for @partialResults.
  ///
  /// In en, this message translates to:
  /// **'Showing loaded records only. Tap Load more to search older ones.'**
  String get partialResults;

  /// No description provided for @emptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No finished loads yet. Delivered and cancelled loads appear here.'**
  String get emptyHistory;

  /// No description provided for @searchWishlist.
  ///
  /// In en, this message translates to:
  /// **'Truck, driver or transporter'**
  String get searchWishlist;

  /// No description provided for @filterTrucks.
  ///
  /// In en, this message translates to:
  /// **'Trucks'**
  String get filterTrucks;

  /// No description provided for @filterTransporters.
  ///
  /// In en, this message translates to:
  /// **'Transporters'**
  String get filterTransporters;

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String savedCount(int count);

  /// No description provided for @grpPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get grpPersonal;

  /// No description provided for @grpVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle and documents'**
  String get grpVehicle;

  /// No description provided for @grpDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get grpDocuments;

  /// No description provided for @grpAccount.
  ///
  /// In en, this message translates to:
  /// **'Account and security'**
  String get grpAccount;

  /// No description provided for @grpPrefs.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get grpPrefs;

  /// No description provided for @menuPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get menuPersonal;

  /// No description provided for @menuPersonalDesc.
  ///
  /// In en, this message translates to:
  /// **'View and update your name, email and address.'**
  String get menuPersonalDesc;

  /// No description provided for @menuAccount.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get menuAccount;

  /// No description provided for @menuAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage the details of your account type.'**
  String get menuAccountDesc;

  /// No description provided for @menuDocs.
  ///
  /// In en, this message translates to:
  /// **'Personal documents'**
  String get menuDocs;

  /// No description provided for @menuDocsDesc.
  ///
  /// In en, this message translates to:
  /// **'Upload and manage your identity documents.'**
  String get menuDocsDesc;

  /// No description provided for @menuVerify.
  ///
  /// In en, this message translates to:
  /// **'Identity verification'**
  String get menuVerify;

  /// No description provided for @menuVehicle.
  ///
  /// In en, this message translates to:
  /// **'My vehicle'**
  String get menuVehicle;

  /// No description provided for @menuVehicleDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage truck details and vehicle documents.'**
  String get menuVehicleDesc;

  /// No description provided for @menuSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved documents'**
  String get menuSaved;

  /// No description provided for @menuSavedDesc.
  ///
  /// In en, this message translates to:
  /// **'Access your stored transport documents.'**
  String get menuSavedDesc;

  /// No description provided for @menuWallet.
  ///
  /// In en, this message translates to:
  /// **'My wallet'**
  String get menuWallet;

  /// No description provided for @menuWalletDesc.
  ///
  /// In en, this message translates to:
  /// **'View balance and transaction history.'**
  String get menuWalletDesc;

  /// No description provided for @menuNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get menuNotifications;

  /// No description provided for @menuNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Read your trip, wallet and account alerts.'**
  String get menuNotificationsDesc;

  /// No description provided for @menuMobile.
  ///
  /// In en, this message translates to:
  /// **'Update mobile number'**
  String get menuMobile;

  /// No description provided for @menuMobileDesc.
  ///
  /// In en, this message translates to:
  /// **'Change your sign-in number with an OTP.'**
  String get menuMobileDesc;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get menuLanguage;

  /// No description provided for @menuLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose English, Tamil or Hindi.'**
  String get menuLanguageDesc;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Tranix?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your mobile number and an OTP to sign in again.'**
  String get signOutBody;

  /// No description provided for @profileComplete.
  ///
  /// In en, this message translates to:
  /// **'Profile completion: {percent}%'**
  String profileComplete(int percent);

  /// No description provided for @profileAllDone.
  ///
  /// In en, this message translates to:
  /// **'All required details are filled in.'**
  String get profileAllDone;

  /// No description provided for @profileMissing.
  ///
  /// In en, this message translates to:
  /// **'Open verification to see what is still missing.'**
  String get profileMissing;

  /// No description provided for @trustScoreOf.
  ///
  /// In en, this message translates to:
  /// **'Trust Score: {score}/100'**
  String trustScoreOf(int score);

  /// No description provided for @trustExplain.
  ///
  /// In en, this message translates to:
  /// **'The trust score starts at 70 and shows reliability on Tranix. It changes with trips finished on time, late pickup or delivery, cancellations, ratings, upheld complaints, payment confirmations and disputes, and adjustments by Tranix.'**
  String get trustExplain;

  /// No description provided for @onDutyHint.
  ///
  /// In en, this message translates to:
  /// **'You are available to receive trip suggestions.'**
  String get onDutyHint;

  /// No description provided for @bannerOnDuty.
  ///
  /// In en, this message translates to:
  /// **'You are on duty. Explore available trips matching your vehicle.'**
  String get bannerOnDuty;

  /// No description provided for @declineAction.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineAction;

  /// No description provided for @invitedOn.
  ///
  /// In en, this message translates to:
  /// **'Invited on {date}'**
  String invitedOn(String date);

  /// No description provided for @viewSuggestions.
  ///
  /// In en, this message translates to:
  /// **'View suggestions'**
  String get viewSuggestions;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get transactionHistory;

  /// No description provided for @renewUpload.
  ///
  /// In en, this message translates to:
  /// **'Renew / Upload'**
  String get renewUpload;

  /// No description provided for @viewTrip.
  ///
  /// In en, this message translates to:
  /// **'View trip'**
  String get viewTrip;

  /// No description provided for @pickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupLabel;

  /// No description provided for @dropLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get dropLabel;

  /// No description provided for @goodsLabel.
  ///
  /// In en, this message translates to:
  /// **'Goods'**
  String get goodsLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Total weight'**
  String get weightLabel;

  /// No description provided for @agreedPayment.
  ///
  /// In en, this message translates to:
  /// **'Agreed trip payment'**
  String get agreedPayment;

  /// No description provided for @shipperTrust.
  ///
  /// In en, this message translates to:
  /// **'Shipper trust score'**
  String get shipperTrust;

  /// No description provided for @preferredExplain.
  ///
  /// In en, this message translates to:
  /// **'This shipper saved you in their wish list.'**
  String get preferredExplain;

  /// No description provided for @tripProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip progress'**
  String get tripProgress;

  /// No description provided for @stageAccepted.
  ///
  /// In en, this message translates to:
  /// **'Trip accepted'**
  String get stageAccepted;

  /// No description provided for @stageAtPickup.
  ///
  /// In en, this message translates to:
  /// **'Reached pickup'**
  String get stageAtPickup;

  /// No description provided for @stageLoaded.
  ///
  /// In en, this message translates to:
  /// **'Loading completed'**
  String get stageLoaded;

  /// No description provided for @stageTransit.
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get stageTransit;

  /// No description provided for @stageAtDrop.
  ///
  /// In en, this message translates to:
  /// **'Reached destination'**
  String get stageAtDrop;

  /// No description provided for @stageDone.
  ///
  /// In en, this message translates to:
  /// **'Delivery completed'**
  String get stageDone;

  /// No description provided for @startNavigation.
  ///
  /// In en, this message translates to:
  /// **'Start navigation'**
  String get startNavigation;

  /// No description provided for @confirmLoading.
  ///
  /// In en, this message translates to:
  /// **'Confirm loading completed'**
  String get confirmLoading;

  /// No description provided for @confirmDeliveryDone.
  ///
  /// In en, this message translates to:
  /// **'Confirm delivery completed'**
  String get confirmDeliveryDone;

  /// No description provided for @viewTripSummary.
  ///
  /// In en, this message translates to:
  /// **'View trip summary'**
  String get viewTripSummary;

  /// No description provided for @tripDone.
  ///
  /// In en, this message translates to:
  /// **'Delivery completed. The trip is now in your history.'**
  String get tripDone;

  /// No description provided for @roadHelp.
  ///
  /// In en, this message translates to:
  /// **'Nearby help and road information'**
  String get roadHelp;

  /// No description provided for @totalTrips.
  ///
  /// In en, this message translates to:
  /// **'Total trips'**
  String get totalTrips;

  /// No description provided for @searchTripId.
  ///
  /// In en, this message translates to:
  /// **'Search by trip ID'**
  String get searchTripId;

  /// No description provided for @tripStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip status'**
  String get tripStatusLabel;

  /// No description provided for @chooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose month'**
  String get chooseMonth;

  /// No description provided for @vehicleRegNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle registration number'**
  String get vehicleRegNumber;

  /// No description provided for @bodyType.
  ///
  /// In en, this message translates to:
  /// **'Body type'**
  String get bodyType;

  /// No description provided for @loadCapacity.
  ///
  /// In en, this message translates to:
  /// **'Load capacity (tonnes)'**
  String get loadCapacity;

  /// No description provided for @saveVehicle.
  ///
  /// In en, this message translates to:
  /// **'Save vehicle details'**
  String get saveVehicle;

  /// No description provided for @truckDocsWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are truck documents needed?'**
  String get truckDocsWhyTitle;

  /// No description provided for @truckDocsWhy.
  ///
  /// In en, this message translates to:
  /// **'Keep your vehicle registration and insurance documents updated to remain eligible for load assignments.'**
  String get truckDocsWhy;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String validUntil(String date);

  /// No description provided for @docMeaningApproved.
  ///
  /// In en, this message translates to:
  /// **'Document verified'**
  String get docMeaningApproved;

  /// No description provided for @docMeaningPending.
  ///
  /// In en, this message translates to:
  /// **'Verification in progress'**
  String get docMeaningPending;

  /// No description provided for @docMeaningRejected.
  ///
  /// In en, this message translates to:
  /// **'Upload a corrected document'**
  String get docMeaningRejected;

  /// No description provided for @docMeaningExpiring.
  ///
  /// In en, this message translates to:
  /// **'Renewal required soon'**
  String get docMeaningExpiring;

  /// No description provided for @docMeaningExpired.
  ///
  /// In en, this message translates to:
  /// **'Upload a valid document'**
  String get docMeaningExpired;

  /// No description provided for @previewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewAction;

  /// No description provided for @replaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceAction;

  /// No description provided for @orgOverview.
  ///
  /// In en, this message translates to:
  /// **'Organisation Overview'**
  String get orgOverview;

  /// No description provided for @orgPurpose.
  ///
  /// In en, this message translates to:
  /// **'Manage your fleet, assign drivers and track transportation activities from one place.'**
  String get orgPurpose;

  /// No description provided for @whatCanYouDo.
  ///
  /// In en, this message translates to:
  /// **'What can you do here?'**
  String get whatCanYouDo;

  /// No description provided for @availableTrucks.
  ///
  /// In en, this message translates to:
  /// **'Available trucks'**
  String get availableTrucks;

  /// No description provided for @availableDrivers.
  ///
  /// In en, this message translates to:
  /// **'Available drivers'**
  String get availableDrivers;

  /// No description provided for @pendingCount.
  ///
  /// In en, this message translates to:
  /// **'Pending actions'**
  String get pendingCount;

  /// No description provided for @totalTrucks.
  ///
  /// In en, this message translates to:
  /// **'Total trucks'**
  String get totalTrucks;

  /// No description provided for @totalDrivers.
  ///
  /// In en, this message translates to:
  /// **'Total drivers'**
  String get totalDrivers;

  /// No description provided for @alertVerification.
  ///
  /// In en, this message translates to:
  /// **'Drivers pending verification'**
  String get alertVerification;

  /// No description provided for @filterPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get filterPendingVerification;

  /// No description provided for @addInviteDriver.
  ///
  /// In en, this message translates to:
  /// **'Add / Invite Driver'**
  String get addInviteDriver;

  /// No description provided for @addInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Add an existing driver or invite a new driver to join your organisation.'**
  String get addInviteHint;

  /// No description provided for @invitedSection.
  ///
  /// In en, this message translates to:
  /// **'Invited, not yet joined'**
  String get invitedSection;

  /// No description provided for @viewTripHistory.
  ///
  /// In en, this message translates to:
  /// **'View Trip History'**
  String get viewTripHistory;

  /// No description provided for @viewDriverDetails.
  ///
  /// In en, this message translates to:
  /// **'View Driver Details'**
  String get viewDriverDetails;

  /// No description provided for @registerTruckHint.
  ///
  /// In en, this message translates to:
  /// **'Register your organisation\'s vehicle and upload the required documents to make it available for transportation.'**
  String get registerTruckHint;

  /// No description provided for @vehicleInfo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle information'**
  String get vehicleInfo;

  /// No description provided for @viewTripsBy.
  ///
  /// In en, this message translates to:
  /// **'View Trips By'**
  String get viewTripsBy;

  /// No description provided for @allTrips.
  ///
  /// In en, this message translates to:
  /// **'All Trips'**
  String get allTrips;

  /// No description provided for @filterAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get filterAccepted;

  /// No description provided for @tripInfo.
  ///
  /// In en, this message translates to:
  /// **'Trip information'**
  String get tripInfo;

  /// No description provided for @pickupDelivery.
  ///
  /// In en, this message translates to:
  /// **'Pickup and delivery'**
  String get pickupDelivery;

  /// No description provided for @loadInfo.
  ///
  /// In en, this message translates to:
  /// **'Load information'**
  String get loadInfo;

  /// No description provided for @paymentInfo.
  ///
  /// In en, this message translates to:
  /// **'Payment information'**
  String get paymentInfo;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact information'**
  String get contactInfo;

  /// No description provided for @receiptSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Delivery confirmation'**
  String get receiptSubmitted;

  /// No description provided for @receiptExplain.
  ///
  /// In en, this message translates to:
  /// **'Please verify the received goods and submit delivery confirmation with supporting photos.'**
  String get receiptExplain;

  /// No description provided for @proofTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery proof'**
  String get proofTitle;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseGallery;

  /// No description provided for @conditionQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the condition of the received goods?'**
  String get conditionQuestion;

  /// No description provided for @conditionFullDesc.
  ///
  /// In en, this message translates to:
  /// **'All goods received in the expected quantity and condition.'**
  String get conditionFullDesc;

  /// No description provided for @conditionDamageDesc.
  ///
  /// In en, this message translates to:
  /// **'Some goods are missing or received in damaged condition.'**
  String get conditionDamageDesc;

  /// No description provided for @issueType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get issueType;

  /// No description provided for @issueShortage.
  ///
  /// In en, this message translates to:
  /// **'Shortage'**
  String get issueShortage;

  /// No description provided for @issueDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged goods'**
  String get issueDamaged;

  /// No description provided for @issueBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get issueBoth;

  /// No description provided for @expectedQty.
  ///
  /// In en, this message translates to:
  /// **'Expected quantity'**
  String get expectedQty;

  /// No description provided for @receivedQty.
  ///
  /// In en, this message translates to:
  /// **'Received quantity'**
  String get receivedQty;

  /// No description provided for @damagedQty.
  ///
  /// In en, this message translates to:
  /// **'Damaged quantity'**
  String get damagedQty;

  /// No description provided for @issueDescription.
  ///
  /// In en, this message translates to:
  /// **'Description of the issue'**
  String get issueDescription;

  /// No description provided for @extraRemarks.
  ///
  /// In en, this message translates to:
  /// **'Additional remarks (optional)'**
  String get extraRemarks;

  /// No description provided for @extraRemarksHint.
  ///
  /// In en, this message translates to:
  /// **'Enter any additional details about the delivery...'**
  String get extraRemarksHint;

  /// No description provided for @confirmDeliveryAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delivery'**
  String get confirmDeliveryAction;

  /// No description provided for @filterNegotiation.
  ///
  /// In en, this message translates to:
  /// **'Rate Negotiation'**
  String get filterNegotiation;

  /// No description provided for @sortDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery date'**
  String get sortDelivery;

  /// No description provided for @sortSoonest.
  ///
  /// In en, this message translates to:
  /// **'Nearest pickup date'**
  String get sortSoonest;

  /// No description provided for @assignedDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned Driver'**
  String get assignedDriverTitle;

  /// No description provided for @callDriver.
  ///
  /// In en, this message translates to:
  /// **'Call Driver'**
  String get callDriver;

  /// No description provided for @deliveredAt.
  ///
  /// In en, this message translates to:
  /// **'Delivered on {date}'**
  String deliveredAt(String date);

  /// No description provided for @createdOn.
  ///
  /// In en, this message translates to:
  /// **'Created on {date}'**
  String createdOn(String date);

  /// No description provided for @freightPaidByLine.
  ///
  /// In en, this message translates to:
  /// **'Freight paid by'**
  String get freightPaidByLine;

  /// No description provided for @rateHistory.
  ///
  /// In en, this message translates to:
  /// **'Rate negotiation history'**
  String get rateHistory;

  /// No description provided for @accountKind.
  ///
  /// In en, this message translates to:
  /// **'{role} account'**
  String accountKind(String role);

  /// No description provided for @routeMapAction.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get routeMapAction;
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
      <String>['en', 'hi', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
