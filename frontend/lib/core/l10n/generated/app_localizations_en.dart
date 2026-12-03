// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tranix';

  @override
  String get tagline => 'Verified road freight';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionOk => 'OK';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionSignUp => 'Sign up';

  @override
  String get actionSignIn => 'Sign in';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get actionContinue => 'Continue';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get stateLoading => 'Loading…';

  @override
  String get stateEmpty => 'Nothing here yet';

  @override
  String get stateOffline => 'You are offline. Some information may be old.';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get demoTitle => 'Demo (mock data)';

  @override
  String demoOpenAs(String role) {
    return 'Open as $role';
  }

  @override
  String get roleLoadProvider => 'Load Provider';

  @override
  String get roleFarmerNetwork => 'Farmer Network';

  @override
  String get roleDriver => 'Driver';

  @override
  String get roleOrganization => 'Organization';

  @override
  String get roleReceiver => 'Receiver';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get navHome => 'Home';

  @override
  String get navTracking => 'Tracking';

  @override
  String get navHistory => 'History';

  @override
  String get navWishlist => 'Wish list';

  @override
  String get navProfile => 'Profile';

  @override
  String get navFarmers => 'Farmers';

  @override
  String get navSuggestions => 'Suggestions';

  @override
  String get navCurrentTrip => 'Current trip';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navTrucks => 'Trucks';

  @override
  String get navDrivers => 'Drivers';

  @override
  String get navTrips => 'Trips';

  @override
  String get navLoads => 'Loads';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get loadStatusNotAccepted => 'Not Accepted';

  @override
  String get loadStatusAccepted => 'Accepted';

  @override
  String get loadStatusAmountNegotiation => 'Rate Negotiation Pending';

  @override
  String get loadStatusWaitingForPickup => 'Waiting for pickup';

  @override
  String get loadStatusLocationReached => 'Reached pickup';

  @override
  String get loadStatusPickedUp => 'Picked Up';

  @override
  String get loadStatusTraveling => 'In Transit';

  @override
  String get loadStatusArrivedDestination => 'Arrived';

  @override
  String get loadStatusDelivered => 'Delivered';

  @override
  String get loadStatusCancelled => 'Cancelled';

  @override
  String get paymentStatusPending => 'Payment Pending';

  @override
  String get paymentStatusPaid => 'Marked as Paid';

  @override
  String get paymentStatusConfirmed => 'Payment Received';

  @override
  String get paymentStatusDisputed => 'Payment Disputed';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get walletBalance => 'Wallet balance';

  @override
  String get trustScore => 'Trust Score';

  @override
  String get verificationBanner => 'Complete verification to start';

  @override
  String get errorValidationFailed => 'Please check the highlighted fields.';

  @override
  String get errorUnauthenticated => 'Please sign in again.';

  @override
  String get errorTokenExpired => 'Your session expired. Please sign in again.';

  @override
  String get errorForbidden => 'You can\'t do this.';

  @override
  String get errorNotVerified => 'Complete verification to do this.';

  @override
  String get errorNotFound => 'We couldn\'t find this.';

  @override
  String get errorOtpInvalid => 'Wrong OTP. Please check and try again.';

  @override
  String get errorOtpExpired => 'This OTP has expired. Ask for a new one.';

  @override
  String get errorOtpLocked => 'Too many wrong tries. Try again in 15 minutes.';

  @override
  String get errorMobileInUse =>
      'This number already has an account. Please sign in.';

  @override
  String get errorInsufficientBalance =>
      'Your wallet balance is too low. Please top up.';

  @override
  String get errorLoadTaken => 'Taken by another driver.';

  @override
  String get errorInvalidState => 'This can\'t be done right now.';

  @override
  String get errorRevisionLimitReached =>
      'You have used all amount requests for this trip.';

  @override
  String get errorRevisionPending =>
      'An amount request is already waiting for an answer.';

  @override
  String get errorAllocationConflict =>
      'This driver or truck is already allocated.';

  @override
  String get errorWishlistFull => 'Your wish list is full.';

  @override
  String get errorWishlistEmpty =>
      'No one from your wish list can take this load. Offer it to everyone or change the selection.';

  @override
  String get errorRateLimited => 'Too many tries. Please wait a moment.';

  @override
  String get errorNetwork => 'No internet connection. Please try again.';

  @override
  String get errorTimeout => 'The server is taking too long. Please try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get mobileLabel => 'Mobile number';

  @override
  String get mobileInvalid => 'Enter a valid 10-digit mobile number';

  @override
  String get nameLabel => 'Full name';

  @override
  String get nameInvalid => 'Name must be 2 to 60 characters';

  @override
  String get roleQuestion => 'I am a';

  @override
  String get roleRequired => 'Choose who you are';

  @override
  String get consentText => 'I agree to the Terms of Use and Privacy Policy';

  @override
  String get consentRequired => 'Please accept to continue';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpTitle => 'Enter OTP';

  @override
  String otpSentTo(String mobile) {
    return 'We sent a 6-digit code to +91 $mobile';
  }

  @override
  String resendIn(int seconds) {
    return 'Resend OTP in $seconds s';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get verify => 'Verify';

  @override
  String get signInInstead => 'Sign in instead';

  @override
  String get noAccount => 'New to Tranix? Sign up';

  @override
  String get completeProfileBanner => 'Complete your profile to start';

  @override
  String get otpSent => 'OTP sent';

  @override
  String get photo => 'Photo';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get pdfFile => 'PDF file';

  @override
  String get basicDetails => 'Name, email and address';

  @override
  String get emailLabel => 'Email (optional)';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get address => 'Address';

  @override
  String get addressLine => 'House / street';

  @override
  String get village => 'Village / town';

  @override
  String get district => 'District';

  @override
  String get state => 'State';

  @override
  String get pinCode => 'PIN code';

  @override
  String get pinInvalid => 'Enter a 6-digit PIN code';

  @override
  String get fieldRequired => 'Required';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get language => 'Language';

  @override
  String get roleDetails => 'Account details';

  @override
  String get idProof => 'ID proof';

  @override
  String get documents => 'Documents';

  @override
  String get changeMobile => 'Change mobile number';

  @override
  String get newMobile => 'New mobile number';

  @override
  String get verificationTitle => 'Verification';

  @override
  String get submitForVerification => 'Submit for verification';

  @override
  String get statusNotSubmitted => 'Not submitted';

  @override
  String get statusUnderReview => 'Under review';

  @override
  String get statusVerified => 'Verified';

  @override
  String get statusNotVerified => 'Not verified';

  @override
  String underReviewInfo(int hours) {
    return 'We are checking your details. This usually takes about $hours hours.';
  }

  @override
  String get notVerifiedInfo => 'Some documents need to be uploaded again.';

  @override
  String get verifiedInfo => 'You are verified. You can now use all features.';

  @override
  String get notSubmittedInfo =>
      'Complete every item below, then submit for verification.';

  @override
  String get checkUpdates => 'Check updates';

  @override
  String get uploadAgain => 'Upload again';

  @override
  String get docPan => 'PAN card';

  @override
  String get docVoterId => 'Voter ID';

  @override
  String get docDrivingLicence => 'Driving licence';

  @override
  String get docPhoto => 'Photo';

  @override
  String get docFnRegistrationCert => 'Registration certificate';

  @override
  String get docOrgRegistrationCert => 'Registration certificate';

  @override
  String get docGstCert => 'GST certificate';

  @override
  String get docAadhaar => 'Aadhaar (offline check)';

  @override
  String get docRc => 'RC book';

  @override
  String get docInsurance => 'Insurance';

  @override
  String get docNationalPermit => 'National permit';

  @override
  String get documentType => 'Document';

  @override
  String get docNumber => 'Document number';

  @override
  String get expiresOn => 'Valid until';

  @override
  String get chooseFile => 'Choose file';

  @override
  String uploading(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String fileChosen(int count) {
    return '$count file(s) chosen';
  }

  @override
  String get docPending => 'Pending review';

  @override
  String get docApproved => 'Approved';

  @override
  String get docRejected => 'Rejected';

  @override
  String rejectedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String expiresOnDate(String date) {
    return 'Valid until $date';
  }

  @override
  String get addDocument => 'Add document';

  @override
  String get completeVerificationTitle => 'Complete verification';

  @override
  String get completeVerificationBody =>
      'You need a verified account to do this. Complete your profile and submit it for verification.';

  @override
  String get goToProfile => 'Go to profile';

  @override
  String get accountType => 'Account type';

  @override
  String get individual => 'Individual';

  @override
  String get business => 'Business';

  @override
  String get businessName => 'Business name';

  @override
  String get businessNameOptional => 'Business name (optional)';

  @override
  String get gstinOptional => 'GSTIN (optional)';

  @override
  String get panOptional => 'PAN (optional)';

  @override
  String get networkName => 'Network name';

  @override
  String get registrationNumber => 'Registration number';

  @override
  String get idType => 'ID type';

  @override
  String get idNumber => 'ID number';

  @override
  String get contactPerson => 'Contact person';

  @override
  String get licenceNumber => 'Licence number';

  @override
  String get licenceValidUntil => 'Licence valid until';

  @override
  String get vehicleClasses => 'Vehicle classes (e.g. HGMV, LMV)';

  @override
  String get emergencyContact => 'Emergency contact (optional)';

  @override
  String get orgName => 'Organization name';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get wallet => 'Wallet';

  @override
  String get support => 'Support';

  @override
  String get mobileChanged => 'Mobile number changed';

  @override
  String postingChargeIs(int amount) {
    return 'Posting charge ₹$amount';
  }

  @override
  String tripChargeIs(int amount) {
    return 'Trip charge ₹$amount';
  }

  @override
  String get lowBalanceWarning => 'Low balance. Top up to keep using Tranix.';

  @override
  String get topUp => 'Top up';

  @override
  String get otherAmount => 'Other amount (₹)';

  @override
  String get amountInvalid => 'Enter an amount';

  @override
  String get transactions => 'Transactions';

  @override
  String get allTypes => 'All';

  @override
  String get txnTopup => 'Top-up';

  @override
  String get txnPostingCharge => 'Posting charge';

  @override
  String get txnTripCharge => 'Trip charge';

  @override
  String get txnRefund => 'Refund';

  @override
  String get txnAdminCredit => 'Tranix credit';

  @override
  String get month => 'Month';

  @override
  String get downloadStatement => 'Download statement';

  @override
  String get statementSaved => 'Statement saved';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get openingPayment =>
      'Complete the payment in your browser, then come back.';

  @override
  String get tabTrips => 'Trips';

  @override
  String get tabWallet => 'Wallet';

  @override
  String get tabTranix => 'Tranix';

  @override
  String get tabAccount => 'Account';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get latestTranixMessage => 'Tranix Announcements';

  @override
  String get latestTripUpdate => 'Recent Updates';

  @override
  String get postLoad => 'Post a Load';

  @override
  String get pickupSection => 'Pickup';

  @override
  String get goodsSection => 'Goods';

  @override
  String get dropSection => 'Drop';

  @override
  String get receiverSection => 'Receiver';

  @override
  String get paymentSection => 'Payment';

  @override
  String get offerTo => 'Offer to';

  @override
  String get pickupDate => 'Pickup date';

  @override
  String get windowFrom => 'From';

  @override
  String get windowTo => 'To';

  @override
  String get setLocation => 'Set location';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get locationNotSet => 'Location not set';

  @override
  String get addressLabel => 'Address';

  @override
  String get landmarkOptional => 'Landmark (optional)';

  @override
  String get senderName => 'Sender name';

  @override
  String get senderMobile => 'Sender mobile';

  @override
  String get goodsType => 'Goods type';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get quantity => 'Quantity';

  @override
  String get unit => 'Unit';

  @override
  String get weightTonnes => 'Approx. weight (tonnes)';

  @override
  String get vehicleType => 'Vehicle type';

  @override
  String get receiverName => 'Receiver name';

  @override
  String get receiverMobile => 'Receiver mobile';

  @override
  String get freightPaidBy => 'Freight paid by';

  @override
  String get paidByMe => 'Me';

  @override
  String get paidByReceiver => 'Receiver';

  @override
  String get amountInr => 'Amount (₹)';

  @override
  String suggestedRange(String min, String max) {
    return 'Similar trips: $min – $max';
  }

  @override
  String estimateLine(String km, String hours, String eta) {
    return '$km · $hours h drive · Delivery by $eta';
  }

  @override
  String get offerEveryone => 'Everyone';

  @override
  String get offerWishlistFirst => 'Wish list first (15 min, then everyone)';

  @override
  String get offerWishlistOnly => 'Wish list only';

  @override
  String get reviewTitle => 'Review';

  @override
  String postingChargeNote(String amount) {
    return 'Posting charge $amount — charged only when a driver accepts';
  }

  @override
  String get confirmPost => 'Post load';

  @override
  String get posted => 'Load posted';

  @override
  String get saveChanges => 'Save changes';

  @override
  String topUpToPost(String amount) {
    return 'Top up $amount to post';
  }

  @override
  String get editLoad => 'Edit';

  @override
  String get cancelLoad => 'Cancel load';

  @override
  String get cancelReason => 'Reason';

  @override
  String get noteLabel => 'Note';

  @override
  String get cancelOutcomeFree =>
      'No charges. Your Trust Score is not affected.';

  @override
  String cancelOutcomeKept(String points) {
    return 'Charges are kept. Trust Score $points unless the other party was at fault.';
  }

  @override
  String get cancelSupportOnly => 'After pickup, cancel only through Support.';

  @override
  String get postAgain => 'Post again';

  @override
  String get timeline => 'Timeline';

  @override
  String get deliveryEstimate => 'Delivery estimate';

  @override
  String get ongoingLoads => 'Ongoing loads';

  @override
  String get noLoads => 'No loads yet';

  @override
  String get unitBags => 'Bags';

  @override
  String get unitCrates => 'Crates';

  @override
  String get unitBoxes => 'Boxes';

  @override
  String get unitTonnes => 'Tonnes';

  @override
  String get unitLitres => 'Litres';

  @override
  String get vehOpenBody => 'Open body';

  @override
  String get vehClosedBody => 'Closed body';

  @override
  String get vehContainer => 'Container';

  @override
  String get vehRefrigerated => 'Refrigerated';

  @override
  String get vehTanker => 'Tanker';

  @override
  String get vehAny => 'Any';

  @override
  String get crPlansChanged => 'My plans changed';

  @override
  String get crGoodsNotReady => 'Goods not ready';

  @override
  String get crFoundOtherTruck => 'Found another truck';

  @override
  String get crDriverNotReachable => 'Driver not reachable';

  @override
  String get crDriverDidNotCome => 'Driver did not come';

  @override
  String get crDriverAskedMore => 'Driver asked for more money';

  @override
  String get crTruckBreakdown => 'Truck breakdown';

  @override
  String get crEmergency => 'Emergency';

  @override
  String get crShipperChangedDetails => 'Shipper changed the details';

  @override
  String get crAmountNotAgreed => 'Amount not agreed';

  @override
  String get crTooFar => 'Too far';

  @override
  String get crOther => 'Other';

  @override
  String get loadDetails => 'Load details';

  @override
  String get sender => 'Sender';

  @override
  String get receiver => 'Receiver';

  @override
  String get onDuty => 'On duty';

  @override
  String get offDuty => 'Off duty';

  @override
  String get goOnDutyHint =>
      'You are currently unavailable for new trip suggestions. Go on duty to receive suitable trips.';

  @override
  String get myTruck => 'My truck';

  @override
  String get addTruck => 'Add my truck';

  @override
  String get truckNumber => 'Truck number';

  @override
  String get capacityTonnes => 'Capacity (tonnes)';

  @override
  String get truckAvailable => 'Available';

  @override
  String get truckAllocated => 'Allocated';

  @override
  String get truckOnTrip => 'On trip';

  @override
  String get truckDocumentsPending => 'Documents pending';

  @override
  String get truckInactive => 'Inactive';

  @override
  String get truckDocuments => 'Truck documents';

  @override
  String invitationFrom(String org) {
    return '$org invited you to drive for them';
  }

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String suggestionsAvailable(int count) {
    return '$count trip suggestions';
  }

  @override
  String get expiringDocs => 'Documents expiring soon';

  @override
  String get locker => 'Document locker';

  @override
  String truckAssignedBy(String org) {
    return 'Truck assigned by $org';
  }

  @override
  String get openTrip => 'Open current trip';

  @override
  String get noTruckYet => 'No truck yet';

  @override
  String get invitations => 'Organization invitations';

  @override
  String get sortNearest => 'Nearest pickup';

  @override
  String get sortAmount => 'Highest payment';

  @override
  String get sortEarliest => 'Earliest pickup';

  @override
  String get acceptTrip => 'Accept trip';

  @override
  String get acceptConfirmTitle => 'Accept this trip?';

  @override
  String acceptConfirmBody(String amount, String charge) {
    return 'Amount $amount. Trip charge $charge is deducted now.';
  }

  @override
  String get rejectTrip => 'Not interested';

  @override
  String get rejectWhy => 'Why not?';

  @override
  String get rrTooFar => 'Too far';

  @override
  String get rrLowAmount => 'Amount too low';

  @override
  String get rrWrongTruck => 'Wrong truck';

  @override
  String get preferredTag => 'Preferred by this shipper';

  @override
  String toPickup(String km, int minutes) {
    return '$km away · $minutes min to pickup';
  }

  @override
  String get topUpToSeeTrips => 'Top up to see trips';

  @override
  String get noSuggestions =>
      'No trips available at the moment. New opportunities will appear here when suitable loads are available.';

  @override
  String get driverSection => 'Driver';

  @override
  String get callAction => 'Call';

  @override
  String get tripAccepted => 'Trip accepted';

  @override
  String get stepReachedPickup => 'Reached pickup';

  @override
  String get stepEnterPickupOtp => 'Enter pickup OTP';

  @override
  String get stepReachedDrop => 'Reached destination';

  @override
  String get stepEnterDeliveryOtp => 'Enter delivery OTP';

  @override
  String get navigate => 'Navigate';

  @override
  String get requestAmount => 'Request fare revision';

  @override
  String amountUsed(int used, int limit) {
    return '$used of $limit used';
  }

  @override
  String get amountPendingWait => 'Waiting for the shipper\'s answer';

  @override
  String get newAmount => 'New amount (₹)';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get sendAction => 'Send';

  @override
  String get cancelTrip => 'Cancel trip';

  @override
  String outsideRadiusTitle(int meters) {
    return 'You are $meters m from the pin';
  }

  @override
  String get outsideRadiusBody => 'Tell us why you are not at the pin.';

  @override
  String get otpAskSender => 'Ask the sender for the 6-digit code';

  @override
  String get otpAskReceiver => 'Ask the receiver for the 6-digit code';

  @override
  String otpSentToMobile(String mobile) {
    return 'Sent to $mobile';
  }

  @override
  String get cantGetOtp => 'Can\'t get OTP?';

  @override
  String get helpNote => 'What happened?';

  @override
  String get helpSent => 'Help request sent. Tranix will call you.';

  @override
  String get noActiveTrip => 'No active trip. Accept a suggestion to start.';

  @override
  String get locationExplainTitle =>
      'Share your location while on duty and on trips';

  @override
  String get dutyLocationNotice => 'On duty · finding loads near you';

  @override
  String get locationExplainBody =>
      'While you are on duty, Tranix updates your location when you move, so you get loads near you. During a trip, the shipper and receiver can see the truck. A notification shows while it is on. Going off duty stops it.';

  @override
  String get allow => 'Allow';

  @override
  String tripInProgress(String code) {
    return 'Tranix trip $code in progress';
  }

  @override
  String get layerPetrol => 'Petrol';

  @override
  String get layerWeighbridge => 'Weighbridge';

  @override
  String get layerPuncture => 'Puncture';

  @override
  String get layerToll => 'Toll';

  @override
  String get layerRestrictions => 'Restrictions';

  @override
  String noEntryHours(String from, String to) {
    return 'No entry $from–$to';
  }

  @override
  String get amountRequestTitle => 'Amount request';

  @override
  String amountRequestBody(String amount, String reason) {
    return 'Driver asks $amount: $reason';
  }

  @override
  String answerBy(String time) {
    return 'Answer by $time';
  }

  @override
  String get rejectKeepsAmount =>
      'Rejecting keeps the current amount; the trip continues.';

  @override
  String get pickupOtpTitle => 'Pickup OTP';

  @override
  String get deliveryOtpTitle => 'Delivery OTP';

  @override
  String get shareAfterLoading =>
      'Share this code with the driver after loading.';

  @override
  String get shareAfterChecking => 'Share only after checking the goods.';

  @override
  String get liveTracking => 'Live tracking';

  @override
  String lastSeen(String time) {
    return 'Truck seen $time';
  }

  @override
  String get routeNormal => 'On time';

  @override
  String get routeSlow => 'Running slow';

  @override
  String get routeFast => 'Running fast';

  @override
  String etaAt(String time) {
    return 'ETA $time';
  }

  @override
  String get pickupAt => 'Pickup';

  @override
  String get dropAt => 'Drop';

  @override
  String get callSender => 'Call sender';

  @override
  String get callReceiver => 'Call receiver';

  @override
  String get callShipper => 'Call shipper';

  @override
  String get markPaid => 'Mark as paid';

  @override
  String get paymentMode => 'Mode';

  @override
  String get modeCash => 'Cash';

  @override
  String get modeUpi => 'UPI';

  @override
  String get modeBank => 'Bank';

  @override
  String get referenceOptional => 'Reference (optional)';

  @override
  String get confirmReceived => 'Confirm payment received';

  @override
  String get disputePayment => 'Dispute';

  @override
  String get disputeReason => 'What is wrong?';

  @override
  String paidVia(String amount, String mode) {
    return '$amount by $mode';
  }

  @override
  String get thisMonth => 'This month';

  @override
  String tripsCount(int count) {
    return '$count trips';
  }

  @override
  String get agreedTotal => 'Total agreed amount';

  @override
  String get receivedTotal => 'Amount received';

  @override
  String get pendingTotal => 'Amount pending';

  @override
  String rateTitle(String name) {
    return 'Rate $name';
  }

  @override
  String get rateLater => 'Later';

  @override
  String get submitAction => 'Submit';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get howItWorks => 'How it works';

  @override
  String get trustHowBody =>
      'Your score starts at 70 (out of 100). On-time trips, good ratings and on-time payments raise it; late trips, cancellations after acceptance and lost disputes lower it.';

  @override
  String get noEvents => 'No changes yet';

  @override
  String get evOnTime => 'Trip on time';

  @override
  String get evLateDelivery => 'Late delivery';

  @override
  String get evLatePickup => 'Late pickup';

  @override
  String get evCancelled => 'Cancelled after acceptance';

  @override
  String get evRating => 'Rating received';

  @override
  String get evPaymentOnTime => 'Payment on time';

  @override
  String get evDisputeLost => 'Dispute lost';

  @override
  String get evAdmin => 'Adjusted by Tranix';

  @override
  String get evComplaint => 'Verified complaint';

  @override
  String get evDriverCancelled => 'Driver cancelled';

  @override
  String get myList => 'Saved Trucks';

  @override
  String get fromMyTrips => 'Previous Trips';

  @override
  String get findOrganization => 'Find Transporters';

  @override
  String get searchOrgHint => 'Organization name or code';

  @override
  String get addToWishlist => 'Add to wish list';

  @override
  String get addedToWishlist => 'Added to your wish list';

  @override
  String wishlistCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String tripsTogether(int count) {
    return '$count trips together';
  }

  @override
  String get availableNow => 'Available now';

  @override
  String get removeAction => 'Remove';

  @override
  String get wishlistEmptyHint =>
      'Add trucks from your past trips or search verified Organizations.';

  @override
  String get noCandidates =>
      'No trucks or Organizations from your trips to add.';

  @override
  String get chooseEntries => 'Who gets it first';

  @override
  String get manageWishlist => 'Manage wish list';

  @override
  String wishlistFirstBanner(String time) {
    return 'Offered to your wish list until $time, then to everyone.';
  }

  @override
  String get wishlistOnlyBanner => 'Offered only to your wish list.';

  @override
  String get openToEveryone => 'Open to everyone';

  @override
  String trucksCount(int count) {
    return '$count trucks';
  }

  @override
  String get organizationLabel => 'Organization';

  @override
  String get noResults => 'No results';

  @override
  String get idNumberInvalid => 'Does not match the chosen ID type';

  @override
  String get addFarmer => 'Add farmer';

  @override
  String get editFarmer => 'Edit farmer';

  @override
  String get aadhaarLast4Optional => 'Aadhaar last 4 digits (optional)';

  @override
  String get aadhaarLast4Invalid => 'Enter only the last 4 digits';

  @override
  String get landAcresOptional => 'Land holding in acres (optional)';

  @override
  String get farmerConsent =>
      'The farmer agreed to share these details with Tranix';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get inactive => 'Inactive';

  @override
  String get noFarmers => 'No farmers yet. Add your first farmer.';

  @override
  String get searchFarmers => 'Search by name, mobile or village';

  @override
  String get postForFarmer => 'Create Request for a Farmer';

  @override
  String get chooseFarmer => 'Choose a farmer';

  @override
  String postedFor(String name) {
    return 'Posted for $name';
  }

  @override
  String get allFarmers => 'All farmers';

  @override
  String get senderLockedFarmer =>
      'The farmer is the sender and gets the pickup OTP.';

  @override
  String get activeTrips => 'Active trips';

  @override
  String get shippersPreferYou => 'Shippers who prefer you';

  @override
  String get idleLabel => 'Idle';

  @override
  String get docsExpiringSoon => 'Documents expiring in 30 days';

  @override
  String get notAllocated => 'Not allocated';

  @override
  String get addOrgTruck => 'Register Truck';

  @override
  String get inviteDriver => 'Invite driver';

  @override
  String get invitedLabel => 'Invited — waiting to join';

  @override
  String get allocateAction => 'Assign Truck';

  @override
  String get pauseAction => 'Pause';

  @override
  String get resumeAction => 'Resume';

  @override
  String get pausedLabel => 'Paused';

  @override
  String get removeAllocation => 'Remove allocation';

  @override
  String get performanceTitle => 'Performance';

  @override
  String onTimePct(int pct) {
    return '$pct% on time';
  }

  @override
  String get earnedLabel => 'Earned';

  @override
  String get cancellationsLabel => 'Cancellations';

  @override
  String get byDriver => 'By driver';

  @override
  String get byTruck => 'By truck';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get csvSaved => 'Trips saved as CSV';

  @override
  String lastSeenAt(String time) {
    return 'Last seen $time';
  }

  @override
  String get noLiveLocation => 'No live location (not on a trip)';

  @override
  String get chooseTruck => 'Choose a truck';

  @override
  String get chooseDriver => 'Choose a driver';

  @override
  String get deactivateTruck => 'Deactivate truck';

  @override
  String get noTrucksYet => 'No trucks yet. Add your first truck.';

  @override
  String get noDriversYet => 'No drivers yet. Invite your first driver.';

  @override
  String get noTrips => 'No trips yet';

  @override
  String get allItems => 'All';

  @override
  String get incomingLoads => 'Incoming loads';

  @override
  String get noIncomingLoads => 'No loads on the way to you.';

  @override
  String get receiptTitle => 'Confirm Delivery';

  @override
  String get receiptPhotos =>
      'Upload 1–5 photos of the received goods or delivery receipt.';

  @override
  String get conditionFull => 'Received in full';

  @override
  String get conditionDamage => 'Shortage or damage';

  @override
  String get remarksLabel => 'Remarks';

  @override
  String get remarksRequired => 'Describe the shortage or damage';

  @override
  String get receiptSent => 'Delivery confirmation submitted successfully.';

  @override
  String expectedDelivery(String time) {
    return 'Expected $time';
  }

  @override
  String get newTicket => 'New request';

  @override
  String get noTickets => 'No support requests yet.';

  @override
  String get ticketType => 'Type';

  @override
  String get ticketComplaint => 'Complaint';

  @override
  String get ticketFeedback => 'Feedback';

  @override
  String get ticketWallet => 'Wallet';

  @override
  String get ticketPaymentDispute => 'Payment dispute';

  @override
  String get ticketOthers => 'Others';

  @override
  String get otherTopic => 'What is it about?';

  @override
  String get tripOptional => 'Trip (optional)';

  @override
  String get tripRequired => 'Trip';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get photosUpTo3 => 'Photos (up to 3)';

  @override
  String get writeMessage => 'Write a message';

  @override
  String get reopenAction => 'Reopen';

  @override
  String get ticketOpen => 'Open';

  @override
  String get ticketClosed => 'Closed';

  @override
  String closedReason(String reason) {
    return 'Closed: $reason';
  }

  @override
  String get youLabel => 'You';

  @override
  String get tranixSupport => 'Tranix support';

  @override
  String get ticketCreated => 'Request sent. Tranix support will reply here.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get draftNotice => 'Draft — pending legal review';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Tranix will delete your account and personal data after any active trips and payments are closed. Records the law requires are kept.';

  @override
  String get deleteReason => 'Reason (optional)';

  @override
  String get deleteRequested =>
      'Request sent. Tranix support will confirm here.';

  @override
  String get searchPlace => 'Search a place or address';

  @override
  String get serverAddress => 'Server';

  @override
  String get serverAddressHint =>
      'Paste the address you were given, e.g. abc.ngrok-free.dev. Leave empty for the default.';

  @override
  String get windowInPast => 'Pickup time has already passed';

  @override
  String get windowEndBeforeStart => 'End time must be after start time';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get replaceDraftBody => 'This replaces the load you were filling in.';

  @override
  String get loadMore => 'Load more';

  @override
  String get landAcresInvalid => 'Enter land in acres, e.g. 2.5';

  @override
  String get changeNumber => 'Change number';

  @override
  String get notAllowedOnTrip => 'Not possible during a trip';

  @override
  String get errorAccountNotFound =>
      'This number is not registered. Sign up first.';

  @override
  String get registerFirstHint =>
      'Register first to get an OTP and start using Tranix.';

  @override
  String get registerNow => 'Register now';

  @override
  String get alreadyRegisteredHint => 'Sign in with this number instead.';

  @override
  String get pickMonthYear => 'Select MM/YYYY';

  @override
  String get validityMonthHint => 'Month and year printed on the document';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionStart => 'Start';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionView => 'View';

  @override
  String get requiredTag => 'Required';

  @override
  String get optionalTag => 'Optional';

  @override
  String get requiredLegend => 'Fields marked * are required';

  @override
  String get stepDone => 'Completed · 100%';

  @override
  String get stepNotDone => 'Not done · 0%';

  @override
  String get verifyStepsTitle => 'Steps to get verified';

  @override
  String overallProgress(int percent) {
    return 'Profile $percent% complete';
  }

  @override
  String stepsLeft(int count) {
    return '$count required step(s) left';
  }

  @override
  String get stepBasicsTitle => 'Name and address';

  @override
  String get stepBasicsHint => 'Your full name and address with PIN code.';

  @override
  String get stepPhotoHint => '1 clear photo of your face · JPG or PNG.';

  @override
  String get stepIdHint =>
      'Any ONE: PAN card, Voter ID or Driving licence · 1–3 files (front and back).';

  @override
  String get stepRoleHint =>
      'Details about your account. Fields marked * are required.';

  @override
  String get stepLicenceHint =>
      'Driving licence, front and back · 1–3 files · licence number and valid-until month.';

  @override
  String get stepCertHint => 'Registration certificate · 1–3 files.';

  @override
  String get fileRules => 'JPG, PNG or PDF · max 10 MB each';

  @override
  String get optionalDocsTitle => 'Other documents';

  @override
  String get optionalDocsHint =>
      'Not needed for verification. You can add a GST certificate if you have one.';

  @override
  String get reviewAndSubmit => 'Review & submit';

  @override
  String get completeStepsToSubmit =>
      'Finish every required step to review and submit.';

  @override
  String get verifyReviewTitle => 'Check your details';

  @override
  String get reviewIntro =>
      'Our team checks these details against your documents. Make sure everything is correct, then submit.';

  @override
  String get confirmDetailsCorrect =>
      'I confirm these details and documents are correct';

  @override
  String get submittedForVerification => 'Submitted for verification';

  @override
  String get whatToUpload => 'What to upload';

  @override
  String filesCount(int count, int max) {
    return '$count of $max files';
  }

  @override
  String maxFilesReached(int max) {
    return 'You can attach up to $max file(s)';
  }

  @override
  String get addFile => 'Add file';

  @override
  String get uploadedDocument => 'Uploaded document';

  @override
  String get editToChange => 'Tap Edit to change this document.';

  @override
  String get replaceFilesHint =>
      'Remove the old file and add the new one, then save.';

  @override
  String get savedFile => 'Saved file';

  @override
  String get noValue => 'Not given';

  @override
  String get addTruckDriver => 'Add truck / driver';

  @override
  String get workedWithBefore => 'Worked with before';

  @override
  String get findKnownDriver => 'Find a driver I know';

  @override
  String get findKnownDriverHint =>
      'Enter the full truck number (e.g. TN57AB1234) or the driver\'s 10-digit mobile. Only verified drivers are shown.';

  @override
  String get truckOrMobile => 'Truck number or driver mobile';

  @override
  String get noKnownDriverFound =>
      'No verified driver found. Check the number and try again.';

  @override
  String get addAction => 'Add';

  @override
  String welcomeLpTitle(String name) {
    return 'Welcome, $name';
  }

  @override
  String get welcomeLpBody =>
      'Tranix finds verified trucks for your goods and lets you follow every trip until delivery.';

  @override
  String get welcomeLp1 =>
      'Post a load and get matched with nearby verified drivers';

  @override
  String get welcomeLp2 =>
      'Track the truck live and share the delivery OTP with the receiver';

  @override
  String get welcomeLp3 => 'Keep favourite trucks in your wish list';

  @override
  String welcomeFnTitle(String name) {
    return 'Welcome, $name';
  }

  @override
  String get welcomeFnBody =>
      'Move your farmers\' produce with verified trucks and keep every farmer informed.';

  @override
  String get welcomeFn1 => 'Add your farmers once and post loads for them';

  @override
  String get welcomeFn2 =>
      'Farmers get the pickup OTP and a tracking link by SMS';

  @override
  String get welcomeFn3 => 'Track every trip until delivery';

  @override
  String welcomeDriverTitle(String name) {
    return 'Welcome, $name';
  }

  @override
  String get welcomeDriverBody =>
      'Find loads near you, accept the ones that suit your truck and get paid for every trip.';

  @override
  String get welcomeDriver1 => 'Go on duty to receive trip suggestions';

  @override
  String get welcomeDriver2 => 'Use the OTP at pickup and delivery';

  @override
  String get welcomeDriver3 => 'Keep your licence and truck documents valid';

  @override
  String welcomeOrgTitle(String name) {
    return 'Welcome, $name';
  }

  @override
  String get welcomeOrgBody =>
      'Manage your fleet, assign drivers and track transportation activities from one place.';

  @override
  String get welcomeOrg1 => 'Add trucks and invite your drivers';

  @override
  String get welcomeOrg2 => 'Allocate a truck to each driver';

  @override
  String get welcomeOrg3 => 'Follow trips and earnings in one place';

  @override
  String welcomeReceiverTitle(String name) {
    return 'Welcome, $name';
  }

  @override
  String get welcomeReceiverBody =>
      'See the goods coming to you, know when they arrive and confirm delivery.';

  @override
  String get welcomeReceiver1 => 'Track incoming loads live';

  @override
  String get welcomeReceiver2 =>
      'Give the delivery OTP only when the goods reach you';

  @override
  String get welcomeReceiver3 =>
      'Report the condition of the goods with photos';

  @override
  String get searchLabel => 'Search';

  @override
  String get searchDrivers => 'Name, mobile or truck';

  @override
  String get searchTrucks => 'Truck number or driver';

  @override
  String get searchTrips => 'Code, goods or place';

  @override
  String get searchLoads => 'Search by Load ID, commodity or location';

  @override
  String get noMatches => 'Nothing matches your search or filters';

  @override
  String get clearFilters => 'Clear search';

  @override
  String get filterInvited => 'Invited';

  @override
  String get docsVerified => 'Documents verified';

  @override
  String get docsExpiring => 'Expiring soon';

  @override
  String get docsExpired => 'Expired';

  @override
  String get noDocuments => 'No documents';

  @override
  String get viewTransactions => 'Transactions';

  @override
  String get pendingActions => 'Needs your attention';

  @override
  String get noPendingActions => 'Nothing needs your attention';

  @override
  String get alertUnallocated => 'Drivers without a truck';

  @override
  String get operationsTitle => 'Operations summary';

  @override
  String get totalLabel => 'Total';

  @override
  String get recentTrips => 'Recent trips';

  @override
  String get viewAll => 'View all';

  @override
  String get filterActive => 'Active';

  @override
  String get paymentLabel => 'Payment';

  @override
  String get tripDetails => 'Trip details';

  @override
  String get trackingTitle => 'Tracking';

  @override
  String get assignedDriver => 'Driver';

  @override
  String get assignedTruck => 'Truck';

  @override
  String get pickupTimeLabel => 'Pickup';

  @override
  String get amountLabel => 'Amount';

  @override
  String get navIncoming => 'Incoming Loads';

  @override
  String get incomingLoadsHint =>
      'View loads coming to you, track ongoing deliveries and confirm receipt.';

  @override
  String get filterAwaitingPickup => 'Before pickup';

  @override
  String get filterInTransit => 'In transit';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortDefault => 'Default order';

  @override
  String get sortEtaSoonest => 'Arriving first';

  @override
  String get sortNewest => 'Pickup date (newest)';

  @override
  String get sortOldest => 'Oldest pickup';

  @override
  String get actionTrack => 'Track Load';

  @override
  String get actionShowOtp => 'Show delivery OTP';

  @override
  String get actionViewDetails => 'View Load Details';

  @override
  String photoCount(int count) {
    return '$count of 5 photos';
  }

  @override
  String get photoRequired => 'Add at least one photo to submit';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get addNote => 'Add a note (optional)';

  @override
  String get confirmReceiptTitle => 'Confirm delivery?';

  @override
  String get confirmReceiptBody =>
      'Please check that the goods received and the uploaded photos are correct. Once submitted, the confirmation is recorded against this load.';

  @override
  String get postNewLoad => 'Post a New Load';

  @override
  String get postTransportRequest => 'Post a Transport Request';

  @override
  String get myLoads => 'My Loads';

  @override
  String get myActiveRequests => 'My Active Requests';

  @override
  String get tabOngoingTrips => 'Ongoing Trips';

  @override
  String get tabActiveLoads => 'Active Loads';

  @override
  String get tabRecentActivity => 'Recent Activity';

  @override
  String get emptyOngoing =>
      'No trips are running. A load appears here once a driver accepts it.';

  @override
  String get emptyActive =>
      'No loads are waiting for a driver. Post a load to find one.';

  @override
  String get emptyActivity => 'No recent trip updates yet.';

  @override
  String get navLoadHistory => 'Load History';

  @override
  String get viewLoadDetails => 'View Load Details';

  @override
  String get paymentPaidDriver => 'Marked paid, please confirm';

  @override
  String get pickupDetailsTitle => 'Pickup Details';

  @override
  String get senderInfoTitle => 'Sender Information';

  @override
  String get goodsDetailsTitle => 'Goods Details';

  @override
  String get dropDetailsTitle => 'Drop Details';

  @override
  String get receiverInfoTitle => 'Receiver Information';

  @override
  String get paymentDetailsTitle => 'Payment Details';

  @override
  String get offerPrefsTitle => 'Offer Preferences';

  @override
  String get stepDetails => 'Details';

  @override
  String get stepReview => 'Review';

  @override
  String get stepPosted => 'Posted';

  @override
  String get histAll => 'All';

  @override
  String get histCompleted => 'Completed';

  @override
  String get histCancelled => 'Cancelled';

  @override
  String get searchByLoadId => 'Search by Load ID';

  @override
  String get dateRange => 'Date range';

  @override
  String get clearDates => 'Clear dates';

  @override
  String get partialResults =>
      'Showing loaded records only. Tap Load more to search older ones.';

  @override
  String get emptyHistory =>
      'No finished loads yet. Delivered and cancelled loads appear here.';

  @override
  String get searchWishlist => 'Truck, driver or transporter';

  @override
  String get filterTrucks => 'Trucks';

  @override
  String get filterTransporters => 'Transporters';

  @override
  String savedCount(int count) {
    return '$count saved';
  }

  @override
  String get grpPersonal => 'Personal information';

  @override
  String get grpVehicle => 'Vehicle and documents';

  @override
  String get grpDocuments => 'Documents';

  @override
  String get grpAccount => 'Account and security';

  @override
  String get grpPrefs => 'Preferences';

  @override
  String get menuPersonal => 'Personal details';

  @override
  String get menuPersonalDesc =>
      'View and update your name, email and address.';

  @override
  String get menuAccount => 'Account information';

  @override
  String get menuAccountDesc => 'Manage the details of your account type.';

  @override
  String get menuDocs => 'Personal documents';

  @override
  String get menuDocsDesc => 'Upload and manage your identity documents.';

  @override
  String get menuVerify => 'Identity verification';

  @override
  String get menuVehicle => 'My vehicle';

  @override
  String get menuVehicleDesc => 'Manage truck details and vehicle documents.';

  @override
  String get menuSaved => 'Saved documents';

  @override
  String get menuSavedDesc => 'Access your stored transport documents.';

  @override
  String get menuWallet => 'My wallet';

  @override
  String get menuWalletDesc => 'View balance and transaction history.';

  @override
  String get menuNotifications => 'Notifications';

  @override
  String get menuNotificationsDesc =>
      'Read your trip, wallet and account alerts.';

  @override
  String get menuMobile => 'Update mobile number';

  @override
  String get menuMobileDesc => 'Change your sign-in number with an OTP.';

  @override
  String get menuLanguage => 'App language';

  @override
  String get menuLanguageDesc => 'Choose English, Tamil or Hindi.';

  @override
  String get signOutTitle => 'Sign out of Tranix?';

  @override
  String get signOutBody =>
      'You will need your mobile number and an OTP to sign in again.';

  @override
  String profileComplete(int percent) {
    return 'Profile completion: $percent%';
  }

  @override
  String get profileAllDone => 'All required details are filled in.';

  @override
  String get profileMissing =>
      'Open verification to see what is still missing.';

  @override
  String trustScoreOf(int score) {
    return 'Trust Score: $score/100';
  }

  @override
  String get trustExplain =>
      'The trust score starts at 70 and shows reliability on Tranix. It changes with trips finished on time, late pickup or delivery, cancellations, ratings, upheld complaints, payment confirmations and disputes, and adjustments by Tranix.';

  @override
  String get onDutyHint => 'You are available to receive trip suggestions.';

  @override
  String get bannerOnDuty =>
      'You are on duty. Explore available trips matching your vehicle.';

  @override
  String get declineAction => 'Decline';

  @override
  String invitedOn(String date) {
    return 'Invited on $date';
  }

  @override
  String get viewSuggestions => 'View suggestions';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String get renewUpload => 'Renew / Upload';

  @override
  String get viewTrip => 'View trip';

  @override
  String get pickupLabel => 'Pickup';

  @override
  String get dropLabel => 'Delivery';

  @override
  String get goodsLabel => 'Goods';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get weightLabel => 'Total weight';

  @override
  String get agreedPayment => 'Agreed trip payment';

  @override
  String get shipperTrust => 'Shipper trust score';

  @override
  String get preferredExplain => 'This shipper saved you in their wish list.';

  @override
  String get tripProgress => 'Trip progress';

  @override
  String get stageAccepted => 'Trip accepted';

  @override
  String get stageAtPickup => 'Reached pickup';

  @override
  String get stageLoaded => 'Loading completed';

  @override
  String get stageTransit => 'In transit';

  @override
  String get stageAtDrop => 'Reached destination';

  @override
  String get stageDone => 'Delivery completed';

  @override
  String get startNavigation => 'Start navigation';

  @override
  String get confirmLoading => 'Confirm loading completed';

  @override
  String get confirmDeliveryDone => 'Confirm delivery completed';

  @override
  String get viewTripSummary => 'View trip summary';

  @override
  String get tripDone => 'Delivery completed. The trip is now in your history.';

  @override
  String get roadHelp => 'Nearby help and road information';

  @override
  String get totalTrips => 'Total trips';

  @override
  String get searchTripId => 'Search by trip ID';

  @override
  String get tripStatusLabel => 'Trip status';

  @override
  String get chooseMonth => 'Choose month';

  @override
  String get vehicleRegNumber => 'Vehicle registration number';

  @override
  String get bodyType => 'Body type';

  @override
  String get loadCapacity => 'Load capacity (tonnes)';

  @override
  String get saveVehicle => 'Save vehicle details';

  @override
  String get truckDocsWhyTitle => 'Why are truck documents needed?';

  @override
  String get truckDocsWhy =>
      'Keep your vehicle registration and insurance documents updated to remain eligible for load assignments.';

  @override
  String validUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get docMeaningApproved => 'Document verified';

  @override
  String get docMeaningPending => 'Verification in progress';

  @override
  String get docMeaningRejected => 'Upload a corrected document';

  @override
  String get docMeaningExpiring => 'Renewal required soon';

  @override
  String get docMeaningExpired => 'Upload a valid document';

  @override
  String get previewAction => 'Preview';

  @override
  String get replaceAction => 'Replace';

  @override
  String get orgOverview => 'Organisation Overview';

  @override
  String get orgPurpose =>
      'Manage your fleet, assign drivers and track transportation activities from one place.';

  @override
  String get whatCanYouDo => 'What can you do here?';

  @override
  String get availableTrucks => 'Available trucks';

  @override
  String get availableDrivers => 'Available drivers';

  @override
  String get pendingCount => 'Pending actions';

  @override
  String get totalTrucks => 'Total trucks';

  @override
  String get totalDrivers => 'Total drivers';

  @override
  String get alertVerification => 'Drivers pending verification';

  @override
  String get filterPendingVerification => 'Pending Verification';

  @override
  String get addInviteDriver => 'Add / Invite Driver';

  @override
  String get addInviteHint =>
      'Add an existing driver or invite a new driver to join your organisation.';

  @override
  String get invitedSection => 'Invited, not yet joined';

  @override
  String get viewTripHistory => 'View Trip History';

  @override
  String get viewDriverDetails => 'View Driver Details';

  @override
  String get registerTruckHint =>
      'Register your organisation\'s vehicle and upload the required documents to make it available for transportation.';

  @override
  String get vehicleInfo => 'Vehicle information';

  @override
  String get viewTripsBy => 'View Trips By';

  @override
  String get allTrips => 'All Trips';

  @override
  String get filterAccepted => 'Accepted';

  @override
  String get tripInfo => 'Trip information';

  @override
  String get pickupDelivery => 'Pickup and delivery';

  @override
  String get loadInfo => 'Load information';

  @override
  String get paymentInfo => 'Payment information';

  @override
  String get contactInfo => 'Contact information';

  @override
  String get receiptSubmitted => 'Delivery confirmation';

  @override
  String get receiptExplain =>
      'Please verify the received goods and submit delivery confirmation with supporting photos.';

  @override
  String get proofTitle => 'Delivery proof';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseGallery => 'Choose from gallery';

  @override
  String get conditionQuestion =>
      'What is the condition of the received goods?';

  @override
  String get conditionFullDesc =>
      'All goods received in the expected quantity and condition.';

  @override
  String get conditionDamageDesc =>
      'Some goods are missing or received in damaged condition.';

  @override
  String get issueType => 'Issue type';

  @override
  String get issueShortage => 'Shortage';

  @override
  String get issueDamaged => 'Damaged goods';

  @override
  String get issueBoth => 'Both';

  @override
  String get expectedQty => 'Expected quantity';

  @override
  String get receivedQty => 'Received quantity';

  @override
  String get damagedQty => 'Damaged quantity';

  @override
  String get issueDescription => 'Description of the issue';

  @override
  String get extraRemarks => 'Additional remarks (optional)';

  @override
  String get extraRemarksHint =>
      'Enter any additional details about the delivery...';

  @override
  String get confirmDeliveryAction => 'Confirm Delivery';

  @override
  String get filterNegotiation => 'Rate Negotiation';

  @override
  String get sortDelivery => 'Delivery date';

  @override
  String get sortSoonest => 'Nearest pickup date';

  @override
  String get assignedDriverTitle => 'Assigned Driver';

  @override
  String get callDriver => 'Call Driver';

  @override
  String deliveredAt(String date) {
    return 'Delivered on $date';
  }

  @override
  String createdOn(String date) {
    return 'Created on $date';
  }

  @override
  String get freightPaidByLine => 'Freight paid by';

  @override
  String get rateHistory => 'Rate negotiation history';

  @override
  String accountKind(String role) {
    return '$role account';
  }

  @override
  String get routeMapAction => 'View on map';
}
