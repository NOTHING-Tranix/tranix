// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'ट्रानिक्स';

  @override
  String get tagline => 'सत्यापित सड़क माल ढुलाई';

  @override
  String get actionRetry => 'फिर से कोशिश करें';

  @override
  String get actionOk => 'ठीक है';

  @override
  String get actionCancel => 'रद्द करें';

  @override
  String get actionConfirm => 'पुष्टि करें';

  @override
  String get actionSignUp => 'साइन अप करें';

  @override
  String get actionSignIn => 'साइन इन करें';

  @override
  String get actionSignOut => 'साइन आउट करें';

  @override
  String get actionContinue => 'आगे बढ़ें';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get stateLoading => 'लोड हो रहा है…';

  @override
  String get stateEmpty => 'अभी यहाँ कुछ नहीं है';

  @override
  String get stateOffline => 'आप ऑफ़लाइन हैं। कुछ जानकारी पुरानी हो सकती है।';

  @override
  String get comingSoon => 'यह स्क्रीन जल्द आ रही है।';

  @override
  String get demoTitle => 'डेमो (नमूना डेटा)';

  @override
  String demoOpenAs(String role) {
    return '$role के रूप में खोलें';
  }

  @override
  String get roleLoadProvider => 'लोड प्रदाता';

  @override
  String get roleFarmerNetwork => 'किसान नेटवर्क';

  @override
  String get roleDriver => 'ड्राइवर';

  @override
  String get roleOrganization => 'संगठन';

  @override
  String get roleReceiver => 'प्राप्तकर्ता';

  @override
  String get roleAdmin => 'एडमिन';

  @override
  String get navHome => 'होम';

  @override
  String get navTracking => 'ट्रैकिंग';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navWishlist => 'पसंदीदा सूची';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get navFarmers => 'किसान';

  @override
  String get navSuggestions => 'सुझाव';

  @override
  String get navCurrentTrip => 'मौजूदा यात्रा';

  @override
  String get navDashboard => 'डैशबोर्ड';

  @override
  String get navTrucks => 'ट्रक';

  @override
  String get navDrivers => 'ड्राइवर';

  @override
  String get navTrips => 'यात्राएँ';

  @override
  String get navLoads => 'लोड';

  @override
  String get navNotifications => 'सूचनाएँ';

  @override
  String get loadStatusNotAccepted => 'स्वीकार नहीं हुआ';

  @override
  String get loadStatusAccepted => 'स्वीकार हुआ';

  @override
  String get loadStatusAmountNegotiation => 'राशि अनुरोध';

  @override
  String get loadStatusWaitingForPickup => 'पिकअप का इंतज़ार';

  @override
  String get loadStatusLocationReached => 'पिकअप स्थान पर पहुँचे';

  @override
  String get loadStatusPickedUp => 'माल उठाया गया';

  @override
  String get loadStatusTraveling => 'रास्ते में';

  @override
  String get loadStatusArrivedDestination => 'गंतव्य पर पहुँचे';

  @override
  String get loadStatusDelivered => 'डिलीवर हुआ';

  @override
  String get loadStatusCancelled => 'रद्द हुआ';

  @override
  String get paymentStatusPending => 'भुगतान बाकी';

  @override
  String get paymentStatusPaid => 'भुगतान हुआ';

  @override
  String get paymentStatusConfirmed => 'भुगतान की पुष्टि हुई';

  @override
  String get paymentStatusDisputed => 'विवादित';

  @override
  String get statusUnknown => 'अज्ञात';

  @override
  String get walletBalance => 'वॉलेट बैलेंस';

  @override
  String get trustScore => 'ट्रस्ट स्कोर';

  @override
  String get verificationBanner => 'शुरू करने के लिए सत्यापन पूरा करें';

  @override
  String get errorValidationFailed => 'कृपया चिह्नित फ़ील्ड जाँचें।';

  @override
  String get errorUnauthenticated => 'कृपया फिर से साइन इन करें।';

  @override
  String get errorTokenExpired =>
      'आपका सत्र समाप्त हो गया। कृपया फिर से साइन इन करें।';

  @override
  String get errorForbidden => 'आप यह नहीं कर सकते।';

  @override
  String get errorNotVerified => 'यह करने के लिए सत्यापन पूरा करें।';

  @override
  String get errorNotFound => 'यह नहीं मिला।';

  @override
  String get errorOtpInvalid => 'गलत OTP। जाँचकर फिर से कोशिश करें।';

  @override
  String get errorOtpExpired => 'यह OTP समाप्त हो गया। नया OTP माँगें।';

  @override
  String get errorOtpLocked => 'बहुत सारी गलत कोशिशें। 15 मिनट बाद कोशिश करें।';

  @override
  String get errorMobileInUse =>
      'इस नंबर पर पहले से खाता है। कृपया साइन इन करें।';

  @override
  String get errorInsufficientBalance =>
      'वॉलेट बैलेंस कम है। कृपया टॉप अप करें।';

  @override
  String get errorLoadTaken => 'किसी दूसरे ड्राइवर ने ले लिया।';

  @override
  String get errorInvalidState => 'यह अभी नहीं किया जा सकता।';

  @override
  String get errorRevisionLimitReached =>
      'इस यात्रा के सभी राशि अनुरोध इस्तेमाल हो चुके हैं।';

  @override
  String get errorRevisionPending =>
      'एक राशि अनुरोध पहले से जवाब का इंतज़ार कर रहा है।';

  @override
  String get errorAllocationConflict => 'यह ड्राइवर या ट्रक पहले से आवंटित है।';

  @override
  String get errorWishlistFull => 'आपकी पसंदीदा सूची भर गई है।';

  @override
  String get errorWishlistEmpty =>
      'आपकी पसंदीदा सूची में से कोई यह लोड नहीं ले सकता। सबको ऑफ़र करें या चुनाव बदलें।';

  @override
  String get errorRateLimited => 'बहुत सारी कोशिशें। कृपया थोड़ा रुकें।';

  @override
  String get errorNetwork => 'इंटरनेट कनेक्शन नहीं है। फिर से कोशिश करें।';

  @override
  String get errorTimeout => 'सर्वर बहुत समय ले रहा है। फिर से कोशिश करें।';

  @override
  String get errorGeneric => 'कुछ गलत हो गया। फिर से कोशिश करें।';

  @override
  String get mobileLabel => 'मोबाइल नंबर';

  @override
  String get mobileInvalid => 'सही 10 अंकों का मोबाइल नंबर डालें';

  @override
  String get nameLabel => 'पूरा नाम';

  @override
  String get nameInvalid => 'नाम 2 से 60 अक्षरों का होना चाहिए';

  @override
  String get roleQuestion => 'मैं हूँ';

  @override
  String get roleRequired => 'चुनें कि आप कौन हैं';

  @override
  String get consentText =>
      'मैं उपयोग की शर्तें और गोपनीयता नीति स्वीकार करता/करती हूँ';

  @override
  String get consentRequired => 'आगे बढ़ने के लिए स्वीकार करें';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get otpTitle => 'OTP डालें';

  @override
  String otpSentTo(String mobile) {
    return '+91 $mobile पर 6 अंकों का कोड भेजा गया';
  }

  @override
  String resendIn(int seconds) {
    return '$seconds सेकंड में फिर से भेजें';
  }

  @override
  String get resendOtp => 'OTP फिर से भेजें';

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get signInInstead => 'साइन इन करें';

  @override
  String get noAccount => 'ट्रानिक्स पर नए हैं? साइन अप करें';

  @override
  String get completeProfileBanner =>
      'शुरू करने के लिए अपनी प्रोफ़ाइल पूरी करें';

  @override
  String get otpSent => 'OTP भेजा गया';

  @override
  String get photo => 'फ़ोटो';

  @override
  String get addPhoto => 'फ़ोटो जोड़ें';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get pdfFile => 'PDF फ़ाइल';

  @override
  String get basicDetails => 'नाम, ईमेल और पता';

  @override
  String get emailLabel => 'ईमेल (वैकल्पिक)';

  @override
  String get emailInvalid => 'सही ईमेल डालें';

  @override
  String get address => 'पता';

  @override
  String get addressLine => 'मकान / गली';

  @override
  String get village => 'गाँव / शहर';

  @override
  String get district => 'ज़िला';

  @override
  String get state => 'राज्य';

  @override
  String get pinCode => 'पिन कोड';

  @override
  String get pinInvalid => '6 अंकों का पिन कोड डालें';

  @override
  String get fieldRequired => 'ज़रूरी';

  @override
  String get save => 'सेव करें';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get language => 'भाषा';

  @override
  String get roleDetails => 'खाते का विवरण';

  @override
  String get idProof => 'पहचान पत्र';

  @override
  String get documents => 'दस्तावेज़';

  @override
  String get changeMobile => 'मोबाइल नंबर बदलें';

  @override
  String get newMobile => 'नया मोबाइल नंबर';

  @override
  String get verificationTitle => 'सत्यापन';

  @override
  String get submitForVerification => 'सत्यापन के लिए भेजें';

  @override
  String get statusNotSubmitted => 'नहीं भेजा गया';

  @override
  String get statusUnderReview => 'जाँच जारी है';

  @override
  String get statusVerified => 'सत्यापित';

  @override
  String get statusNotVerified => 'सत्यापित नहीं';

  @override
  String underReviewInfo(int hours) {
    return 'हम आपका विवरण जाँच रहे हैं। इसमें आमतौर पर लगभग $hours घंटे लगते हैं।';
  }

  @override
  String get notVerifiedInfo => 'कुछ दस्तावेज़ फिर से अपलोड करने होंगे।';

  @override
  String get verifiedInfo =>
      'आप सत्यापित हैं। अब आप सभी सुविधाएँ इस्तेमाल कर सकते हैं।';

  @override
  String get notSubmittedInfo =>
      'नीचे दी गई सभी चीज़ें पूरी करें, फिर सत्यापन के लिए भेजें।';

  @override
  String get checkUpdates => 'अपडेट देखें';

  @override
  String get uploadAgain => 'फिर से अपलोड करें';

  @override
  String get docPan => 'पैन कार्ड';

  @override
  String get docVoterId => 'वोटर आईडी';

  @override
  String get docDrivingLicence => 'ड्राइविंग लाइसेंस';

  @override
  String get docPhoto => 'फ़ोटो';

  @override
  String get docFnRegistrationCert => 'पंजीकरण प्रमाणपत्र';

  @override
  String get docOrgRegistrationCert => 'पंजीकरण प्रमाणपत्र';

  @override
  String get docGstCert => 'GST प्रमाणपत्र';

  @override
  String get docAadhaar => 'आधार (ऑफ़लाइन जाँच)';

  @override
  String get docRc => 'RC बुक';

  @override
  String get docInsurance => 'बीमा';

  @override
  String get docNationalPermit => 'नेशनल परमिट';

  @override
  String get documentType => 'दस्तावेज़';

  @override
  String get docNumber => 'दस्तावेज़ नंबर';

  @override
  String get expiresOn => 'मान्य तिथि तक';

  @override
  String get chooseFile => 'फ़ाइल चुनें';

  @override
  String uploading(int percent) {
    return 'अपलोड हो रहा है… $percent%';
  }

  @override
  String fileChosen(int count) {
    return '$count फ़ाइल चुनी गई';
  }

  @override
  String get docPending => 'जाँच बाकी';

  @override
  String get docApproved => 'स्वीकृत';

  @override
  String get docRejected => 'अस्वीकृत';

  @override
  String rejectedReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String expiresOnDate(String date) {
    return '$date तक मान्य';
  }

  @override
  String get addDocument => 'दस्तावेज़ जोड़ें';

  @override
  String get completeVerificationTitle => 'सत्यापन पूरा करें';

  @override
  String get completeVerificationBody =>
      'यह करने के लिए सत्यापित खाता ज़रूरी है। अपनी प्रोफ़ाइल पूरी करें और सत्यापन के लिए भेजें।';

  @override
  String get goToProfile => 'प्रोफ़ाइल पर जाएँ';

  @override
  String get accountType => 'खाते का प्रकार';

  @override
  String get individual => 'व्यक्तिगत';

  @override
  String get business => 'व्यवसाय';

  @override
  String get businessName => 'व्यवसाय का नाम';

  @override
  String get businessNameOptional => 'व्यवसाय का नाम (वैकल्पिक)';

  @override
  String get gstinOptional => 'GSTIN (वैकल्पिक)';

  @override
  String get panOptional => 'PAN (वैकल्पिक)';

  @override
  String get networkName => 'नेटवर्क का नाम';

  @override
  String get registrationNumber => 'पंजीकरण नंबर';

  @override
  String get idType => 'आईडी का प्रकार';

  @override
  String get idNumber => 'आईडी नंबर';

  @override
  String get contactPerson => 'संपर्क व्यक्ति';

  @override
  String get licenceNumber => 'लाइसेंस नंबर';

  @override
  String get licenceValidUntil => 'लाइसेंस कब तक मान्य';

  @override
  String get vehicleClasses => 'वाहन श्रेणियाँ (जैसे HGMV, LMV)';

  @override
  String get emergencyContact => 'आपातकालीन संपर्क (वैकल्पिक)';

  @override
  String get orgName => 'संगठन का नाम';

  @override
  String get pickDate => 'तारीख चुनें';

  @override
  String get wallet => 'वॉलेट';

  @override
  String get support => 'सहायता';

  @override
  String get mobileChanged => 'मोबाइल नंबर बदल दिया गया';

  @override
  String postingChargeIs(int amount) {
    return 'पोस्टिंग शुल्क ₹$amount';
  }

  @override
  String tripChargeIs(int amount) {
    return 'यात्रा शुल्क ₹$amount';
  }

  @override
  String get lowBalanceWarning =>
      'बैलेंस कम है। इस्तेमाल जारी रखने के लिए टॉप अप करें।';

  @override
  String get topUp => 'टॉप अप';

  @override
  String get otherAmount => 'दूसरी राशि (₹)';

  @override
  String get amountInvalid => 'राशि डालें';

  @override
  String get transactions => 'लेन-देन';

  @override
  String get allTypes => 'सभी';

  @override
  String get txnTopup => 'टॉप अप';

  @override
  String get txnPostingCharge => 'पोस्टिंग शुल्क';

  @override
  String get txnTripCharge => 'यात्रा शुल्क';

  @override
  String get txnRefund => 'रिफ़ंड';

  @override
  String get txnAdminCredit => 'ट्रानिक्स क्रेडिट';

  @override
  String get month => 'महीना';

  @override
  String get downloadStatement => 'स्टेटमेंट डाउनलोड करें';

  @override
  String get statementSaved => 'स्टेटमेंट सेव हो गया';

  @override
  String get noTransactions => 'अभी कोई लेन-देन नहीं';

  @override
  String get openingPayment => 'ब्राउज़र में भुगतान पूरा करें, फिर वापस आएँ।';

  @override
  String get tabTrips => 'यात्राएँ';

  @override
  String get tabWallet => 'वॉलेट';

  @override
  String get tabTranix => 'ट्रानिक्स';

  @override
  String get tabAccount => 'खाता';

  @override
  String get markAllRead => 'सभी पढ़ा हुआ करें';

  @override
  String get noNotifications => 'कोई सूचना नहीं';

  @override
  String get latestTranixMessage => 'ट्रानिक्स की ओर से';

  @override
  String get latestTripUpdate => 'ताज़ा यात्रा अपडेट';

  @override
  String get postLoad => 'लोड पोस्ट करें';

  @override
  String get pickupSection => 'पिकअप';

  @override
  String get goodsSection => 'माल';

  @override
  String get dropSection => 'ड्रॉप';

  @override
  String get receiverSection => 'प्राप्तकर्ता';

  @override
  String get paymentSection => 'भुगतान';

  @override
  String get offerTo => 'किसे ऑफ़र करें';

  @override
  String get pickupDate => 'पिकअप की तारीख';

  @override
  String get windowFrom => 'से';

  @override
  String get windowTo => 'तक';

  @override
  String get setLocation => 'स्थान चुनें';

  @override
  String get useCurrentLocation => 'मेरा मौजूदा स्थान इस्तेमाल करें';

  @override
  String get locationNotSet => 'स्थान नहीं चुना गया';

  @override
  String get addressLabel => 'पता';

  @override
  String get landmarkOptional => 'पहचान चिह्न (वैकल्पिक)';

  @override
  String get senderName => 'भेजने वाले का नाम';

  @override
  String get senderMobile => 'भेजने वाले का मोबाइल';

  @override
  String get goodsType => 'माल का प्रकार';

  @override
  String get descriptionOptional => 'विवरण (वैकल्पिक)';

  @override
  String get quantity => 'मात्रा';

  @override
  String get unit => 'इकाई';

  @override
  String get weightTonnes => 'अनुमानित वज़न (टन)';

  @override
  String get vehicleType => 'वाहन का प्रकार';

  @override
  String get receiverName => 'प्राप्तकर्ता का नाम';

  @override
  String get receiverMobile => 'प्राप्तकर्ता का मोबाइल';

  @override
  String get freightPaidBy => 'भाड़ा कौन देगा';

  @override
  String get paidByMe => 'मैं';

  @override
  String get paidByReceiver => 'प्राप्तकर्ता';

  @override
  String get amountInr => 'राशि (₹)';

  @override
  String suggestedRange(String min, String max) {
    return 'मिलती-जुलती यात्राएँ: $min – $max';
  }

  @override
  String estimateLine(String km, String hours, String eta) {
    return '$km · $hours घंटे का सफ़र · $eta तक डिलीवरी';
  }

  @override
  String get offerEveryone => 'सभी को';

  @override
  String get offerWishlistFirst => 'पहले पसंदीदा सूची (15 मिनट, फिर सभी को)';

  @override
  String get offerWishlistOnly => 'सिर्फ़ पसंदीदा सूची';

  @override
  String get reviewTitle => 'जाँचें';

  @override
  String postingChargeNote(String amount) {
    return 'पोस्टिंग शुल्क $amount — सिर्फ़ ड्राइवर के स्वीकार करने पर कटेगा';
  }

  @override
  String get confirmPost => 'लोड पोस्ट करें';

  @override
  String get posted => 'लोड पोस्ट हो गया';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String topUpToPost(String amount) {
    return 'पोस्ट करने के लिए $amount टॉप अप करें';
  }

  @override
  String get editLoad => 'बदलें';

  @override
  String get cancelLoad => 'लोड रद्द करें';

  @override
  String get cancelReason => 'कारण';

  @override
  String get noteLabel => 'नोट';

  @override
  String get cancelOutcomeFree =>
      'कोई शुल्क नहीं। आपके ट्रस्ट स्कोर पर असर नहीं।';

  @override
  String cancelOutcomeKept(String points) {
    return 'शुल्क वापस नहीं होगा। दूसरे पक्ष की गलती न हो तो ट्रस्ट स्कोर $points।';
  }

  @override
  String get cancelSupportOnly =>
      'पिकअप के बाद रद्द करना सिर्फ़ सहायता के ज़रिए।';

  @override
  String get postAgain => 'फिर से पोस्ट करें';

  @override
  String get timeline => 'समयरेखा';

  @override
  String get deliveryEstimate => 'डिलीवरी का अनुमान';

  @override
  String get ongoingLoads => 'चालू लोड';

  @override
  String get noLoads => 'अभी कोई लोड नहीं';

  @override
  String get unitBags => 'बोरी';

  @override
  String get unitCrates => 'क्रेट';

  @override
  String get unitBoxes => 'डिब्बे';

  @override
  String get unitTonnes => 'टन';

  @override
  String get unitLitres => 'लीटर';

  @override
  String get vehOpenBody => 'ओपन बॉडी';

  @override
  String get vehClosedBody => 'क्लोज़्ड बॉडी';

  @override
  String get vehContainer => 'कंटेनर';

  @override
  String get vehRefrigerated => 'रेफ़्रिजरेटेड';

  @override
  String get vehTanker => 'टैंकर';

  @override
  String get vehAny => 'कोई भी';

  @override
  String get crPlansChanged => 'मेरी योजना बदल गई';

  @override
  String get crGoodsNotReady => 'माल तैयार नहीं';

  @override
  String get crFoundOtherTruck => 'दूसरा ट्रक मिल गया';

  @override
  String get crDriverNotReachable => 'ड्राइवर से संपर्क नहीं हो रहा';

  @override
  String get crDriverDidNotCome => 'ड्राइवर नहीं आया';

  @override
  String get crDriverAskedMore => 'ड्राइवर ने ज़्यादा पैसे माँगे';

  @override
  String get crTruckBreakdown => 'ट्रक खराब';

  @override
  String get crEmergency => 'आपातकाल';

  @override
  String get crShipperChangedDetails => 'भेजने वाले ने विवरण बदला';

  @override
  String get crAmountNotAgreed => 'राशि पर सहमति नहीं';

  @override
  String get crTooFar => 'बहुत दूर';

  @override
  String get crOther => 'अन्य';

  @override
  String get loadDetails => 'लोड का विवरण';

  @override
  String get sender => 'भेजने वाला';

  @override
  String get receiver => 'प्राप्तकर्ता';

  @override
  String get onDuty => 'ड्यूटी पर';

  @override
  String get offDuty => 'ड्यूटी से बाहर';

  @override
  String get goOnDutyHint => 'यात्रा सुझाव पाने के लिए ड्यूटी पर आएँ';

  @override
  String get myTruck => 'मेरा ट्रक';

  @override
  String get addTruck => 'मेरा ट्रक जोड़ें';

  @override
  String get truckNumber => 'ट्रक नंबर';

  @override
  String get capacityTonnes => 'क्षमता (टन)';

  @override
  String get truckAvailable => 'उपलब्ध';

  @override
  String get truckAllocated => 'आवंटित';

  @override
  String get truckOnTrip => 'यात्रा पर';

  @override
  String get truckDocumentsPending => 'दस्तावेज़ बाकी';

  @override
  String get truckInactive => 'निष्क्रिय';

  @override
  String get truckDocuments => 'ट्रक के दस्तावेज़';

  @override
  String invitationFrom(String org) {
    return '$org ने आपको ड्राइवर के रूप में बुलाया है';
  }

  @override
  String get accept => 'स्वीकार करें';

  @override
  String get reject => 'अस्वीकार करें';

  @override
  String suggestionsAvailable(int count) {
    return '$count यात्रा सुझाव';
  }

  @override
  String get expiringDocs => 'जल्द समाप्त होने वाले दस्तावेज़';

  @override
  String get locker => 'दस्तावेज़ लॉकर';

  @override
  String truckAssignedBy(String org) {
    return '$org द्वारा दिया गया ट्रक';
  }

  @override
  String get openTrip => 'मौजूदा यात्रा खोलें';

  @override
  String get noTruckYet => 'अभी कोई ट्रक नहीं';

  @override
  String get invitations => 'संगठन के निमंत्रण';

  @override
  String get sortNearest => 'सबसे पास';

  @override
  String get sortAmount => 'राशि';

  @override
  String get sortEarliest => 'सबसे पहले';

  @override
  String get acceptTrip => 'स्वीकार करें';

  @override
  String get acceptConfirmTitle => 'यह यात्रा स्वीकार करें?';

  @override
  String acceptConfirmBody(String amount, String charge) {
    return 'राशि $amount। यात्रा शुल्क $charge अभी कटेगा।';
  }

  @override
  String get rejectTrip => 'रुचि नहीं';

  @override
  String get rejectWhy => 'क्यों नहीं?';

  @override
  String get rrTooFar => 'बहुत दूर';

  @override
  String get rrLowAmount => 'राशि कम है';

  @override
  String get rrWrongTruck => 'गलत ट्रक';

  @override
  String get preferredTag => 'यह शिपर आपको पसंद करता है';

  @override
  String toPickup(String km, int minutes) {
    return '$km दूर · पिकअप तक $minutes मिनट';
  }

  @override
  String get topUpToSeeTrips => 'यात्राएँ देखने के लिए टॉप अप करें';

  @override
  String get noSuggestions => 'अभी कोई यात्रा नहीं। कुछ मिनटों में नई आएँगी।';

  @override
  String get driverSection => 'ड्राइवर';

  @override
  String get callAction => 'कॉल करें';

  @override
  String get tripAccepted => 'यात्रा स्वीकार हुई';

  @override
  String get stepReachedPickup => 'पिकअप पर पहुँचा';

  @override
  String get stepEnterPickupOtp => 'पिकअप OTP डालें';

  @override
  String get stepReachedDrop => 'गंतव्य पर पहुँचा';

  @override
  String get stepEnterDeliveryOtp => 'डिलीवरी OTP डालें';

  @override
  String get navigate => 'रास्ता दिखाएँ';

  @override
  String get requestAmount => 'नई राशि माँगें';

  @override
  String amountUsed(int used, int limit) {
    return '$limit में से $used इस्तेमाल';
  }

  @override
  String get amountPendingWait => 'शिपर के जवाब का इंतज़ार';

  @override
  String get newAmount => 'नई राशि (₹)';

  @override
  String get reasonLabel => 'कारण';

  @override
  String get sendAction => 'भेजें';

  @override
  String get cancelTrip => 'यात्रा रद्द करें';

  @override
  String outsideRadiusTitle(int meters) {
    return 'आप पिन से $meters मी दूर हैं';
  }

  @override
  String get outsideRadiusBody => 'बताएँ कि आप पिन पर क्यों नहीं हैं।';

  @override
  String get otpAskSender => 'भेजने वाले से 6 अंकों का कोड माँगें';

  @override
  String get otpAskReceiver => 'प्राप्तकर्ता से 6 अंकों का कोड माँगें';

  @override
  String otpSentToMobile(String mobile) {
    return '$mobile पर भेजा गया';
  }

  @override
  String get cantGetOtp => 'OTP नहीं मिल रहा?';

  @override
  String get helpNote => 'क्या हुआ?';

  @override
  String get helpSent => 'सहायता अनुरोध भेजा गया। ट्रानिक्स आपको कॉल करेगा।';

  @override
  String get noActiveTrip =>
      'कोई चालू यात्रा नहीं। शुरू करने के लिए सुझाव स्वीकार करें।';

  @override
  String get locationExplainTitle =>
      'ड्यूटी और यात्रा के दौरान अपना स्थान साझा करें';

  @override
  String get dutyLocationNotice => 'ड्यूटी पर · आपके पास के लोड खोज रहे हैं';

  @override
  String get locationExplainBody =>
      'ड्यूटी पर रहते हुए, आपके चलने पर ट्रानिक्स आपका स्थान अपडेट करता है, ताकि आपको पास के लोड मिलें। यात्रा के दौरान शिपर और प्राप्तकर्ता ट्रक देख सकते हैं। तब एक सूचना दिखती रहती है। ड्यूटी बंद करने पर यह रुक जाता है।';

  @override
  String get allow => 'अनुमति दें';

  @override
  String tripInProgress(String code) {
    return 'ट्रानिक्स यात्रा $code जारी है';
  }

  @override
  String get layerPetrol => 'पेट्रोल';

  @override
  String get layerWeighbridge => 'धर्मकांटा';

  @override
  String get layerPuncture => 'पंक्चर';

  @override
  String get layerToll => 'टोल';

  @override
  String get layerRestrictions => 'प्रतिबंध';

  @override
  String noEntryHours(String from, String to) {
    return 'प्रवेश बंद $from–$to';
  }

  @override
  String get amountRequestTitle => 'राशि अनुरोध';

  @override
  String amountRequestBody(String amount, String reason) {
    return 'ड्राइवर $amount माँग रहा है: $reason';
  }

  @override
  String answerBy(String time) {
    return '$time तक जवाब दें';
  }

  @override
  String get rejectKeepsAmount =>
      'अस्वीकार करने पर मौजूदा राशि रहेगी; यात्रा जारी रहेगी।';

  @override
  String get pickupOtpTitle => 'पिकअप OTP';

  @override
  String get deliveryOtpTitle => 'डिलीवरी OTP';

  @override
  String get shareAfterLoading =>
      'माल लोड होने के बाद यह कोड ड्राइवर को बताएँ।';

  @override
  String get shareAfterChecking => 'माल जाँचने के बाद ही बताएँ।';

  @override
  String get liveTracking => 'लाइव ट्रैकिंग';

  @override
  String lastSeen(String time) {
    return 'ट्रक $time पर दिखा';
  }

  @override
  String get routeNormal => 'समय पर';

  @override
  String get routeSlow => 'धीमा';

  @override
  String get routeFast => 'तेज़';

  @override
  String etaAt(String time) {
    return 'पहुँचने का समय $time';
  }

  @override
  String get pickupAt => 'पिकअप';

  @override
  String get dropAt => 'ड्रॉप';

  @override
  String get callSender => 'भेजने वाले को कॉल करें';

  @override
  String get callReceiver => 'प्राप्तकर्ता को कॉल करें';

  @override
  String get callShipper => 'शिपर को कॉल करें';

  @override
  String get markPaid => 'भुगतान हुआ दर्ज करें';

  @override
  String get paymentMode => 'तरीका';

  @override
  String get modeCash => 'नकद';

  @override
  String get modeUpi => 'UPI';

  @override
  String get modeBank => 'बैंक';

  @override
  String get referenceOptional => 'संदर्भ (वैकल्पिक)';

  @override
  String get confirmReceived => 'मिला — पुष्टि करें';

  @override
  String get disputePayment => 'विवाद';

  @override
  String get disputeReason => 'क्या गलत है?';

  @override
  String paidVia(String amount, String mode) {
    return '$amount - $mode';
  }

  @override
  String get thisMonth => 'इस महीने';

  @override
  String tripsCount(int count) {
    return '$count यात्राएँ';
  }

  @override
  String get agreedTotal => 'तय राशि';

  @override
  String get receivedTotal => 'मिला';

  @override
  String get pendingTotal => 'बाकी';

  @override
  String rateTitle(String name) {
    return '$name को रेट करें';
  }

  @override
  String get rateLater => 'बाद में';

  @override
  String get submitAction => 'जमा करें';

  @override
  String get commentOptional => 'टिप्पणी (वैकल्पिक)';

  @override
  String get howItWorks => 'यह कैसे काम करता है';

  @override
  String get trustHowBody =>
      'आपका स्कोर 70 (100 में से) से शुरू होता है। समय पर यात्रा, अच्छी रेटिंग और समय पर भुगतान इसे बढ़ाते हैं; देरी, स्वीकार के बाद रद्द करना और विवाद हारना इसे घटाते हैं।';

  @override
  String get noEvents => 'अभी कोई बदलाव नहीं';

  @override
  String get evOnTime => 'समय पर यात्रा';

  @override
  String get evLateDelivery => 'देर से डिलीवरी';

  @override
  String get evLatePickup => 'देर से पिकअप';

  @override
  String get evCancelled => 'स्वीकार के बाद रद्द';

  @override
  String get evRating => 'रेटिंग मिली';

  @override
  String get evPaymentOnTime => 'समय पर भुगतान';

  @override
  String get evDisputeLost => 'विवाद हारा';

  @override
  String get evAdmin => 'ट्रानिक्स द्वारा बदलाव';

  @override
  String get evComplaint => 'पुष्ट शिकायत';

  @override
  String get evDriverCancelled => 'ड्राइवर ने रद्द किया';

  @override
  String get myList => 'मेरी सूची';

  @override
  String get fromMyTrips => 'मेरी यात्राओं से';

  @override
  String get findOrganization => 'संगठन खोजें';

  @override
  String get searchOrgHint => 'संगठन का नाम या कोड';

  @override
  String get addToWishlist => 'पसंद सूची में जोड़ें';

  @override
  String get addedToWishlist => 'पसंद सूची में जोड़ा गया';

  @override
  String wishlistCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String tripsTogether(int count) {
    return '$count यात्राएँ साथ';
  }

  @override
  String get availableNow => 'अभी उपलब्ध';

  @override
  String get removeAction => 'हटाएँ';

  @override
  String get wishlistEmptyHint =>
      'अपनी पिछली यात्राओं से ट्रक जोड़ें या सत्यापित संगठन खोजें।';

  @override
  String get noCandidates => 'आपकी यात्राओं से जोड़ने के लिए कुछ नहीं।';

  @override
  String get chooseEntries => 'पहले किसे मिले';

  @override
  String get manageWishlist => 'पसंद सूची संभालें';

  @override
  String wishlistFirstBanner(String time) {
    return '$time तक सिर्फ़ आपकी पसंद सूची को, फिर सभी को।';
  }

  @override
  String get wishlistOnlyBanner => 'सिर्फ़ आपकी पसंद सूची को।';

  @override
  String get openToEveryone => 'सभी के लिए खोलें';

  @override
  String trucksCount(int count) {
    return '$count ट्रक';
  }

  @override
  String get organizationLabel => 'संगठन';

  @override
  String get noResults => 'कोई परिणाम नहीं';

  @override
  String get idNumberInvalid => 'चुने गए ID प्रकार से मेल नहीं खाता';

  @override
  String get addFarmer => 'किसान जोड़ें';

  @override
  String get editFarmer => 'किसान बदलें';

  @override
  String get aadhaarLast4Optional => 'आधार के आखिरी 4 अंक (वैकल्पिक)';

  @override
  String get aadhaarLast4Invalid => 'सिर्फ़ आखिरी 4 अंक डालें';

  @override
  String get landAcresOptional => 'ज़मीन एकड़ में (वैकल्पिक)';

  @override
  String get farmerConsent =>
      'किसान ने ये जानकारी ट्रानिक्स से साझा करने की सहमति दी';

  @override
  String get deactivate => 'निष्क्रिय करें';

  @override
  String get inactive => 'निष्क्रिय';

  @override
  String get noFarmers => 'अभी कोई किसान नहीं। पहला किसान जोड़ें।';

  @override
  String get searchFarmers => 'नाम, मोबाइल या गाँव से खोजें';

  @override
  String get postForFarmer => 'किसान के लिए पोस्ट करें';

  @override
  String get chooseFarmer => 'किसान चुनें';

  @override
  String postedFor(String name) {
    return '$name के लिए';
  }

  @override
  String get allFarmers => 'सभी किसान';

  @override
  String get senderLockedFarmer =>
      'किसान ही भेजने वाला है और पिकअप OTP उसे मिलेगा।';

  @override
  String get activeTrips => 'चालू यात्राएँ';

  @override
  String get shippersPreferYou => 'आपको पसंद करने वाले शिपर';

  @override
  String get idleLabel => 'खाली';

  @override
  String get docsExpiringSoon => '30 दिन में समाप्त होने वाले दस्तावेज़';

  @override
  String get notAllocated => 'आवंटित नहीं';

  @override
  String get addOrgTruck => 'ट्रक जोड़ें';

  @override
  String get inviteDriver => 'ड्राइवर को बुलाएँ';

  @override
  String get invitedLabel => 'बुलाया गया — जुड़ने का इंतज़ार';

  @override
  String get allocateAction => 'ट्रक आवंटित करें';

  @override
  String get pauseAction => 'रोकें';

  @override
  String get resumeAction => 'फिर शुरू करें';

  @override
  String get pausedLabel => 'रुका हुआ';

  @override
  String get removeAllocation => 'आवंटन हटाएँ';

  @override
  String get performanceTitle => 'प्रदर्शन';

  @override
  String onTimePct(int pct) {
    return '$pct% समय पर';
  }

  @override
  String get earnedLabel => 'कमाई';

  @override
  String get cancellationsLabel => 'रद्द';

  @override
  String get byDriver => 'ड्राइवर के अनुसार';

  @override
  String get byTruck => 'ट्रक के अनुसार';

  @override
  String get exportCsv => 'CSV निर्यात';

  @override
  String get csvSaved => 'यात्राएँ CSV में सहेजी गईं';

  @override
  String lastSeenAt(String time) {
    return 'आखिरी बार $time';
  }

  @override
  String get noLiveLocation => 'लाइव लोकेशन नहीं (यात्रा पर नहीं)';

  @override
  String get chooseTruck => 'ट्रक चुनें';

  @override
  String get chooseDriver => 'ड्राइवर चुनें';

  @override
  String get deactivateTruck => 'ट्रक निष्क्रिय करें';

  @override
  String get noTrucksYet => 'अभी कोई ट्रक नहीं। पहला ट्रक जोड़ें।';

  @override
  String get noDriversYet => 'अभी कोई ड्राइवर नहीं। पहले ड्राइवर को बुलाएँ।';

  @override
  String get noTrips => 'अभी कोई यात्रा नहीं';

  @override
  String get allItems => 'सभी';

  @override
  String get incomingLoads => 'आने वाले लोड';

  @override
  String get noIncomingLoads => 'आपकी ओर कोई लोड नहीं आ रहा।';

  @override
  String get receiptTitle => 'डिलीवरी रसीद';

  @override
  String get receiptPhotos => 'रसीद फ़ोटो (1 से 5)';

  @override
  String get conditionFull => 'पूरा मिला';

  @override
  String get conditionDamage => 'कमी या नुकसान';

  @override
  String get remarksLabel => 'टिप्पणी';

  @override
  String get remarksRequired => 'कमी या नुकसान बताएँ';

  @override
  String get receiptSent => 'रसीद भेज दी गई';

  @override
  String expectedDelivery(String time) {
    return 'अनुमानित $time';
  }

  @override
  String get newTicket => 'नया अनुरोध';

  @override
  String get noTickets => 'अभी कोई सहायता अनुरोध नहीं।';

  @override
  String get ticketType => 'प्रकार';

  @override
  String get ticketComplaint => 'शिकायत';

  @override
  String get ticketFeedback => 'सुझाव';

  @override
  String get ticketWallet => 'वॉलेट';

  @override
  String get ticketPaymentDispute => 'भुगतान विवाद';

  @override
  String get ticketOthers => 'अन्य';

  @override
  String get otherTopic => 'किस बारे में?';

  @override
  String get tripOptional => 'यात्रा (वैकल्पिक)';

  @override
  String get tripRequired => 'यात्रा';

  @override
  String get descriptionLabel => 'विवरण';

  @override
  String get photosUpTo3 => 'फ़ोटो (3 तक)';

  @override
  String get writeMessage => 'संदेश लिखें';

  @override
  String get reopenAction => 'फिर खोलें';

  @override
  String get ticketOpen => 'खुला';

  @override
  String get ticketClosed => 'बंद';

  @override
  String closedReason(String reason) {
    return 'बंद: $reason';
  }

  @override
  String get youLabel => 'आप';

  @override
  String get tranixSupport => 'ट्रानिक्स सहायता';

  @override
  String get ticketCreated => 'अनुरोध भेजा गया। जवाब यहीं आएगा।';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get termsOfUse => 'उपयोग की शर्तें';

  @override
  String get draftNotice => 'मसौदा — कानूनी समीक्षा बाकी';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountBody =>
      'चालू यात्राएँ और भुगतान पूरे होने के बाद ट्रानिक्स आपका खाता और निजी डेटा हटा देगा। कानून के अनुसार ज़रूरी रिकॉर्ड रखे जाएँगे।';

  @override
  String get deleteReason => 'कारण (वैकल्पिक)';

  @override
  String get deleteRequested =>
      'अनुरोध भेजा गया। सहायता टीम यहीं पुष्टि करेगी।';

  @override
  String get searchPlace => 'जगह या पता खोजें';

  @override
  String get serverAddress => 'सर्वर';

  @override
  String get serverAddressHint =>
      'आपको दिया गया पता चिपकाएँ, जैसे abc.ngrok-free.dev. डिफ़ॉल्ट के लिए खाली छोड़ें।';

  @override
  String get windowInPast => 'पिकअप का समय पहले ही निकल चुका है';

  @override
  String get windowEndBeforeStart => 'समाप्ति समय शुरुआत के बाद होना चाहिए';

  @override
  String get areYouSure => 'क्या आप निश्चित हैं?';

  @override
  String get replaceDraftBody => 'इससे वह लोड बदल जाएगा जो आप भर रहे थे।';

  @override
  String get loadMore => 'और दिखाएँ';

  @override
  String get landAcresInvalid => 'ज़मीन एकड़ में दर्ज करें, जैसे 2.5';

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String get notAllowedOnTrip => 'यात्रा के दौरान यह संभव नहीं है';

  @override
  String get errorAccountNotFound => 'इस नंबर से कोई ट्रानिक्स खाता नहीं है।';

  @override
  String get registerFirstHint =>
      'OTP पाने और ट्रानिक्स इस्तेमाल करने के लिए पहले रजिस्टर करें।';

  @override
  String get registerNow => 'अभी रजिस्टर करें';

  @override
  String get alreadyRegisteredHint => 'इस नंबर से साइन इन करें।';

  @override
  String get pickMonthYear => 'MM/YYYY चुनें';

  @override
  String get validityMonthHint => 'दस्तावेज़ पर छपा महीना और साल';

  @override
  String get pressBackAgainToExit => 'बाहर निकलने के लिए फिर से बैक दबाएँ';

  @override
  String get actionEdit => 'बदलें';

  @override
  String get actionStart => 'शुरू करें';

  @override
  String get actionRemove => 'हटाएँ';

  @override
  String get actionView => 'देखें';

  @override
  String get requiredTag => 'ज़रूरी';

  @override
  String get optionalTag => 'वैकल्पिक';

  @override
  String get requiredLegend => '* वाले फ़ील्ड ज़रूरी हैं';

  @override
  String get stepDone => 'पूरा · 100%';

  @override
  String get stepNotDone => 'बाकी · 0%';

  @override
  String get verifyStepsTitle => 'सत्यापन के चरण';

  @override
  String overallProgress(int percent) {
    return 'प्रोफ़ाइल $percent% पूरी';
  }

  @override
  String stepsLeft(int count) {
    return '$count ज़रूरी चरण बाकी';
  }

  @override
  String get stepBasicsTitle => 'नाम और पता';

  @override
  String get stepBasicsHint => 'आपका पूरा नाम और पिन कोड के साथ पता।';

  @override
  String get stepPhotoHint => 'आपके चेहरे की 1 साफ़ फ़ोटो · JPG या PNG।';

  @override
  String get stepIdHint =>
      'कोई एक: पैन कार्ड, वोटर आईडी या ड्राइविंग लाइसेंस · 1–3 फ़ाइलें (आगे और पीछे)।';

  @override
  String get stepRoleHint => 'आपके खाते का विवरण। * वाले फ़ील्ड ज़रूरी हैं।';

  @override
  String get stepLicenceHint =>
      'ड्राइविंग लाइसेंस, आगे और पीछे · 1–3 फ़ाइलें · लाइसेंस नंबर और वैधता का महीना।';

  @override
  String get stepCertHint => 'पंजीकरण प्रमाणपत्र · 1–3 फ़ाइलें।';

  @override
  String get fileRules => 'JPG, PNG या PDF · हर फ़ाइल अधिकतम 10 MB';

  @override
  String get optionalDocsTitle => 'अन्य दस्तावेज़';

  @override
  String get optionalDocsHint =>
      'सत्यापन के लिए ज़रूरी नहीं। GST प्रमाणपत्र हो तो जोड़ सकते हैं।';

  @override
  String get reviewAndSubmit => 'जाँचें और जमा करें';

  @override
  String get completeStepsToSubmit =>
      'जाँचने और जमा करने के लिए सभी ज़रूरी चरण पूरे करें।';

  @override
  String get verifyReviewTitle => 'अपना विवरण जाँचें';

  @override
  String get reviewIntro =>
      'हमारी टीम इन विवरणों को आपके दस्तावेज़ों से मिलाती है। सब सही है, यह देखकर जमा करें।';

  @override
  String get confirmDetailsCorrect =>
      'मैं पुष्टि करता/करती हूँ कि ये विवरण और दस्तावेज़ सही हैं';

  @override
  String get submittedForVerification => 'सत्यापन के लिए जमा किया गया';

  @override
  String get whatToUpload => 'क्या अपलोड करें';

  @override
  String filesCount(int count, int max) {
    return '$max में से $count फ़ाइलें';
  }

  @override
  String maxFilesReached(int max) {
    return 'आप अधिकतम $max फ़ाइल जोड़ सकते हैं';
  }

  @override
  String get addFile => 'फ़ाइल जोड़ें';

  @override
  String get uploadedDocument => 'अपलोड किया गया दस्तावेज़';

  @override
  String get editToChange => 'इस दस्तावेज़ को बदलने के लिए बदलें दबाएँ।';

  @override
  String get replaceFilesHint => 'पुरानी फ़ाइल हटाएँ, नई जोड़ें, फिर सेव करें।';

  @override
  String get savedFile => 'सेव की गई फ़ाइल';

  @override
  String get noValue => 'नहीं दिया';

  @override
  String get addTruckDriver => 'ट्रक / ड्राइवर जोड़ें';

  @override
  String get workedWithBefore => 'पहले साथ काम किया';

  @override
  String get findKnownDriver => 'जाने-पहचाने ड्राइवर को खोजें';

  @override
  String get findKnownDriverHint =>
      'पूरा ट्रक नंबर (जैसे TN57AB1234) या ड्राइवर का 10 अंकों का मोबाइल डालें। केवल सत्यापित ड्राइवर दिखेंगे।';

  @override
  String get truckOrMobile => 'ट्रक नंबर या ड्राइवर मोबाइल';

  @override
  String get noKnownDriverFound =>
      'कोई सत्यापित ड्राइवर नहीं मिला। नंबर जाँचकर फिर कोशिश करें।';

  @override
  String get addAction => 'जोड़ें';

  @override
  String welcomeLpTitle(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get welcomeLpBody =>
      'ट्रानिक्स आपके माल के लिए सत्यापित ट्रक ढूँढता है और डिलीवरी तक हर ट्रिप पर नज़र रखने देता है।';

  @override
  String get welcomeLp1 => 'लोड पोस्ट करें और पास के सत्यापित ड्राइवर पाएँ';

  @override
  String get welcomeLp2 =>
      'ट्रक को लाइव ट्रैक करें और रिसीवर को डिलीवरी OTP दें';

  @override
  String get welcomeLp3 => 'पसंदीदा ट्रक विश लिस्ट में रखें';

  @override
  String welcomeFnTitle(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get welcomeFnBody =>
      'अपने किसानों की उपज सत्यापित ट्रकों से भेजें और हर किसान को जानकारी देते रहें।';

  @override
  String get welcomeFn1 =>
      'अपने किसान एक बार जोड़ें और उनके लिए लोड पोस्ट करें';

  @override
  String get welcomeFn2 =>
      'किसानों को पिकअप OTP और ट्रैकिंग लिंक SMS से मिलता है';

  @override
  String get welcomeFn3 => 'डिलीवरी तक हर ट्रिप ट्रैक करें';

  @override
  String welcomeDriverTitle(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get welcomeDriverBody =>
      'पास के लोड खोजें, अपने ट्रक के लायक लोड स्वीकार करें और हर ट्रिप का भुगतान पाएँ।';

  @override
  String get welcomeDriver1 => 'ट्रिप सुझाव पाने के लिए ड्यूटी पर आएँ';

  @override
  String get welcomeDriver2 => 'पिकअप और डिलीवरी पर OTP इस्तेमाल करें';

  @override
  String get welcomeDriver3 => 'अपना लाइसेंस और ट्रक दस्तावेज़ वैध रखें';

  @override
  String welcomeOrgTitle(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get welcomeOrgBody =>
      'अपना बेड़ा ट्रानिक्स पर चलाएँ: आपके ट्रक और ड्राइवरों को लोड मिलते हैं और आप हर ट्रिप देखते हैं।';

  @override
  String get welcomeOrg1 => 'ट्रक जोड़ें और ड्राइवरों को आमंत्रित करें';

  @override
  String get welcomeOrg2 => 'हर ड्राइवर को एक ट्रक दें';

  @override
  String get welcomeOrg3 => 'ट्रिप और कमाई एक जगह देखें';

  @override
  String welcomeReceiverTitle(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get welcomeReceiverBody =>
      'आपके पास आ रहा माल देखें, कब पहुँचेगा जानें और डिलीवरी की पुष्टि करें।';

  @override
  String get welcomeReceiver1 => 'आने वाले लोड लाइव ट्रैक करें';

  @override
  String get welcomeReceiver2 => 'माल पहुँचने पर ही डिलीवरी OTP दें';

  @override
  String get welcomeReceiver3 => 'फ़ोटो के साथ माल की हालत बताएँ';

  @override
  String get searchLabel => 'खोजें';

  @override
  String get searchDrivers => 'नाम, मोबाइल या ट्रक';

  @override
  String get searchTrucks => 'ट्रक नंबर या ड्राइवर';

  @override
  String get searchTrips => 'कोड, माल या जगह';

  @override
  String get searchLoads => 'कोड, माल या जगह';

  @override
  String get noMatches => 'खोज या फ़िल्टर से कुछ नहीं मिला';

  @override
  String get clearFilters => 'खोज हटाएँ';

  @override
  String get filterInvited => 'आमंत्रित';

  @override
  String get docsVerified => 'दस्तावेज़ सत्यापित';

  @override
  String get docsExpiring => 'जल्द समाप्त';

  @override
  String get docsExpired => 'समाप्त';

  @override
  String get noDocuments => 'कोई दस्तावेज़ नहीं';

  @override
  String get viewTransactions => 'लेन-देन';

  @override
  String get pendingActions => 'ध्यान देने योग्य';

  @override
  String get noPendingActions => 'ध्यान देने के लिए कुछ नहीं';

  @override
  String get alertUnallocated => 'बिना ट्रक वाले ड्राइवर';

  @override
  String get operationsTitle => 'संचालन सारांश';

  @override
  String get totalLabel => 'कुल';

  @override
  String get recentTrips => 'हाल की यात्राएँ';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get filterActive => 'सक्रिय';

  @override
  String get paymentLabel => 'भुगतान';

  @override
  String get tripDetails => 'यात्रा विवरण';

  @override
  String get trackingTitle => 'ट्रैकिंग';

  @override
  String get assignedDriver => 'ड्राइवर';

  @override
  String get assignedTruck => 'ट्रक';

  @override
  String get pickupTimeLabel => 'पिकअप';

  @override
  String get amountLabel => 'राशि';

  @override
  String get navIncoming => 'आने वाले';

  @override
  String get incomingLoadsHint =>
      'आपके पास आ रहा माल। ट्रैक करने और डिलीवरी की पुष्टि के लिए लोड खोलें।';

  @override
  String get filterAwaitingPickup => 'पिकअप से पहले';

  @override
  String get filterInTransit => 'रास्ते में';

  @override
  String get sortBy => 'क्रम';

  @override
  String get sortDefault => 'डिफ़ॉल्ट क्रम';

  @override
  String get sortEtaSoonest => 'पहले पहुँचने वाले';

  @override
  String get sortNewest => 'नया पिकअप';

  @override
  String get sortOldest => 'पुराना पिकअप';

  @override
  String get actionTrack => 'लोड ट्रैक करें';

  @override
  String get actionShowOtp => 'डिलीवरी OTP देखें';

  @override
  String get actionViewDetails => 'विवरण देखें';

  @override
  String photoCount(int count) {
    return '5 में से $count फ़ोटो';
  }

  @override
  String get photoRequired => 'जमा करने के लिए कम से कम एक फ़ोटो जोड़ें';

  @override
  String get removePhoto => 'फ़ोटो हटाएँ';

  @override
  String get addNote => 'नोट जोड़ें (वैकल्पिक)';

  @override
  String get confirmReceiptTitle => 'डिलीवरी रसीद जमा करें?';

  @override
  String get confirmReceiptBody =>
      'इस लोड की रसीद केवल एक बार भेजी जा सकती है।';
}
