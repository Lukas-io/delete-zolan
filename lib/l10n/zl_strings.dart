import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'zl_strings_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ZlStrings
/// returned by `ZlStrings.of(context)`.
///
/// Applications need to include `ZlStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/zl_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ZlStrings.localizationsDelegates,
///   supportedLocales: ZlStrings.supportedLocales,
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
/// be consistent with the languages listed in the ZlStrings.supportedLocales
/// property.
abstract class ZlStrings {
  ZlStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ZlStrings of(BuildContext context) {
    return Localizations.of<ZlStrings>(context, ZlStrings)!;
  }

  static const LocalizationsDelegate<ZlStrings> delegate = _ZlStringsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @accountHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountHomeTitle;

  /// No description provided for @accountPersonalDetailsRow.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get accountPersonalDetailsRow;

  /// No description provided for @accountPersonalDetailsRowBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal details'**
  String get accountPersonalDetailsRowBody;

  /// No description provided for @accountBeneficiariesRow.
  ///
  /// In en, this message translates to:
  /// **'Beneficiaries'**
  String get accountBeneficiariesRow;

  /// No description provided for @accountBeneficiariesRowBody.
  ///
  /// In en, this message translates to:
  /// **'Saved international beneficiaries'**
  String get accountBeneficiariesRowBody;

  /// No description provided for @accountVerificationRow.
  ///
  /// In en, this message translates to:
  /// **'Account verification'**
  String get accountVerificationRow;

  /// No description provided for @accountVerificationRowBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get accountVerificationRowBody;

  /// No description provided for @accountSecurityRow.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get accountSecurityRow;

  /// No description provided for @accountSecurityRowBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your security settings'**
  String get accountSecurityRowBody;

  /// No description provided for @accountNotificationRow.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get accountNotificationRow;

  /// No description provided for @accountNotificationRowBody.
  ///
  /// In en, this message translates to:
  /// **'Transfers, payments and account activities'**
  String get accountNotificationRowBody;

  /// No description provided for @accountActivityRow.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountActivityRow;

  /// No description provided for @accountActivityRowBody.
  ///
  /// In en, this message translates to:
  /// **'Keep track of your account.'**
  String get accountActivityRowBody;

  /// No description provided for @accountSupportRow.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get accountSupportRow;

  /// No description provided for @accountSupportRowBody.
  ///
  /// In en, this message translates to:
  /// **'Get support or send feedback'**
  String get accountSupportRowBody;

  /// No description provided for @accountTermsRowBody.
  ///
  /// In en, this message translates to:
  /// **'Know your rights. Stay informed.'**
  String get accountTermsRowBody;

  /// No description provided for @accountLogoutRow.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accountLogoutRow;

  /// No description provided for @accountLogoutRowBody.
  ///
  /// In en, this message translates to:
  /// **'Log out of your account'**
  String get accountLogoutRowBody;

  /// No description provided for @accountDeleteRow.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get accountDeleteRow;

  /// No description provided for @accountBusinessDetailsRow.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get accountBusinessDetailsRow;

  /// No description provided for @accountBusinessDetailsRowBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your business details'**
  String get accountBusinessDetailsRowBody;

  /// No description provided for @accountTeamRow.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get accountTeamRow;

  /// No description provided for @accountTeamRowBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your team members'**
  String get accountTeamRowBody;

  /// No description provided for @accountStatementRow.
  ///
  /// In en, this message translates to:
  /// **'Account statement'**
  String get accountStatementRow;

  /// No description provided for @accountStatementRowBody.
  ///
  /// In en, this message translates to:
  /// **'Generate account statement.'**
  String get accountStatementRowBody;

  /// No description provided for @accountSwitchToBusinessRow.
  ///
  /// In en, this message translates to:
  /// **'Switch to Zolan Business'**
  String get accountSwitchToBusinessRow;

  /// No description provided for @accountSwitchToBusinessRowBody.
  ///
  /// In en, this message translates to:
  /// **'Access business payments'**
  String get accountSwitchToBusinessRowBody;

  /// No description provided for @accountSwitchToIndividualRow.
  ///
  /// In en, this message translates to:
  /// **'Switch to Zolan Individual'**
  String get accountSwitchToIndividualRow;

  /// No description provided for @accountSwitchToIndividualRowBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal payments'**
  String get accountSwitchToIndividualRowBody;

  /// No description provided for @accountBusinessDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Details'**
  String get accountBusinessDetailsTitle;

  /// No description provided for @accountBusinessSection.
  ///
  /// In en, this message translates to:
  /// **'BUSINESS DETAILS'**
  String get accountBusinessSection;

  /// No description provided for @accountBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get accountBusinessName;

  /// No description provided for @accountRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Business registration number (CAC number)'**
  String get accountRegistrationNumber;

  /// No description provided for @accountIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get accountIndustry;

  /// No description provided for @accountChangeIndustryTitle.
  ///
  /// In en, this message translates to:
  /// **'Change industry'**
  String get accountChangeIndustryTitle;

  /// No description provided for @accountSelectPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get accountSelectPlaceholder;

  /// No description provided for @accountSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get accountSave;

  /// No description provided for @accountLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get accountLogoutTitle;

  /// No description provided for @accountLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get accountLogoutBody;

  /// No description provided for @accountLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get accountLogoutConfirm;

  /// No description provided for @accountPersonalDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get accountPersonalDetailsTitle;

  /// No description provided for @accountFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get accountFirstName;

  /// No description provided for @accountLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get accountLastName;

  /// No description provided for @accountEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get accountEmailAddress;

  /// No description provided for @accountPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get accountPhoneNumber;

  /// No description provided for @accountCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get accountCountry;

  /// No description provided for @accountAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get accountAddress;

  /// No description provided for @accountPersonalSection.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL DETAILS'**
  String get accountPersonalSection;

  /// No description provided for @accountAddressSection.
  ///
  /// In en, this message translates to:
  /// **'RESIDENTIAL ADDRESS'**
  String get accountAddressSection;

  /// No description provided for @accountContactSection.
  ///
  /// In en, this message translates to:
  /// **'CONTACT DETAILS'**
  String get accountContactSection;

  /// No description provided for @accountNextOfKin.
  ///
  /// In en, this message translates to:
  /// **'Next of Kin'**
  String get accountNextOfKin;

  /// No description provided for @accountNotSet.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get accountNotSet;

  /// No description provided for @accountChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose Photo'**
  String get accountChoosePhoto;

  /// No description provided for @accountTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get accountTakePhoto;

  /// No description provided for @accountChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get accountChooseFromLibrary;

  /// No description provided for @accountChangePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get accountChangePhotoLabel;

  /// No description provided for @accountChangeAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Change house address'**
  String get accountChangeAddressTitle;

  /// No description provided for @accountHouseNumber.
  ///
  /// In en, this message translates to:
  /// **'House Number'**
  String get accountHouseNumber;

  /// No description provided for @accountStreetName.
  ///
  /// In en, this message translates to:
  /// **'Street Name'**
  String get accountStreetName;

  /// No description provided for @accountCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get accountCity;

  /// No description provided for @accountState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get accountState;

  /// No description provided for @accountPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get accountPostalCode;

  /// No description provided for @accountUtilityBill.
  ///
  /// In en, this message translates to:
  /// **'Utility bill'**
  String get accountUtilityBill;

  /// No description provided for @accountUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get accountUploadFile;

  /// No description provided for @accountUploadFormats.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG'**
  String get accountUploadFormats;

  /// No description provided for @accountSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get accountSaveAddress;

  /// No description provided for @accountAddressReverification.
  ///
  /// In en, this message translates to:
  /// **'Address saved. Proof of address is back in review.'**
  String get accountAddressReverification;

  /// No description provided for @accountEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get accountEmailLabel;

  /// No description provided for @accountRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get accountRelationship;

  /// No description provided for @accountRelationshipPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select relationship'**
  String get accountRelationshipPlaceholder;

  /// No description provided for @accountPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not open your photos'**
  String get accountPhotoFailed;

  /// No description provided for @accountBankAccountRow.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get accountBankAccountRow;

  /// No description provided for @accountBankAccountRowBody.
  ///
  /// In en, this message translates to:
  /// **'Manage your linked accounts'**
  String get accountBankAccountRowBody;

  /// No description provided for @accountBankAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get accountBankAccountsTitle;

  /// No description provided for @accountRemoveBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove bank account'**
  String get accountRemoveBankAccount;

  /// No description provided for @accountTermsAndPrivacyRow.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy Policy'**
  String get accountTermsAndPrivacyRow;

  /// No description provided for @accountDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get accountDeleteConfirmTitle;

  /// No description provided for @accountDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Type \'delete\' below to confirm that you really want to delete your account'**
  String get accountDeleteConfirmBody;

  /// No description provided for @accountDeleteConfirmWord.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get accountDeleteConfirmWord;

  /// No description provided for @accountDeleteConfirmPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get accountDeleteConfirmPlaceholder;

  /// No description provided for @accountBeneficiariesTitle.
  ///
  /// In en, this message translates to:
  /// **'Beneficiaries'**
  String get accountBeneficiariesTitle;

  /// No description provided for @accountBeneficiariesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Beneficiary'**
  String get accountBeneficiariesEmptyTitle;

  /// No description provided for @accountBeneficiariesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your recipient will appear here'**
  String get accountBeneficiariesEmptyBody;

  /// No description provided for @accountAddBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Add to beneficiary'**
  String get accountAddBeneficiary;

  /// No description provided for @accountBeneficiaryMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get accountBeneficiaryMoreTitle;

  /// No description provided for @accountRemoveRecipient.
  ///
  /// In en, this message translates to:
  /// **'Remove recipient'**
  String get accountRemoveRecipient;

  /// No description provided for @accountRemoveRecipientBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove this recipient'**
  String get accountRemoveRecipientBody;

  /// No description provided for @accountVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Account verification'**
  String get accountVerificationTitle;

  /// No description provided for @accountSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get accountSecurityTitle;

  /// No description provided for @accountChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get accountChangePassword;

  /// No description provided for @accountChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change Zolan PIN'**
  String get accountChangePin;

  /// No description provided for @accountPinLoginOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get accountPinLoginOffTitle;

  /// No description provided for @accountPinLoginOffBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN to log in with your password instead.'**
  String get accountPinLoginOffBody;

  /// No description provided for @accountChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get accountChangePasswordTitle;

  /// No description provided for @accountChangePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Minimum of 8 characters'**
  String get accountChangePasswordHint;

  /// No description provided for @accountCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accountCurrentPasswordLabel;

  /// No description provided for @accountCurrentPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accountCurrentPasswordPlaceholder;

  /// No description provided for @accountNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountNewPasswordLabel;

  /// No description provided for @accountNewPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountNewPasswordPlaceholder;

  /// No description provided for @accountConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get accountConfirmPasswordLabel;

  /// No description provided for @accountConfirmPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get accountConfirmPasswordPlaceholder;

  /// No description provided for @accountPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get accountPasswordMismatch;

  /// No description provided for @accountPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password does not meet the requirements.'**
  String get accountPasswordTooShort;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get accountPasswordChanged;

  /// No description provided for @accountCurrentPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get accountCurrentPinTitle;

  /// No description provided for @accountCurrentPinBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your current 6 digit PIN'**
  String get accountCurrentPinBody;

  /// No description provided for @accountNewPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new PIN'**
  String get accountNewPinTitle;

  /// No description provided for @accountNewPinBody.
  ///
  /// In en, this message translates to:
  /// **'Enter a new 6 digit PIN'**
  String get accountNewPinBody;

  /// No description provided for @accountConfirmPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get accountConfirmPinTitle;

  /// No description provided for @accountConfirmPinBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the same pin you just created'**
  String get accountConfirmPinBody;

  /// No description provided for @accountPinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your current PIN is incorrect.'**
  String get accountPinIncorrect;

  /// No description provided for @accountPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get accountPinMismatch;

  /// No description provided for @accountPinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get accountPinChanged;

  /// No description provided for @accountNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountNotificationsTitle;

  /// No description provided for @accountActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Account activity'**
  String get accountActivityTitle;

  /// No description provided for @accountStatementOfAccount.
  ///
  /// In en, this message translates to:
  /// **'Statement of Account'**
  String get accountStatementOfAccount;

  /// No description provided for @accountTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get accountTransactionHistory;

  /// No description provided for @accountStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get accountStartDate;

  /// No description provided for @accountEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get accountEndDate;

  /// No description provided for @accountDatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'DD-MM-YYYY'**
  String get accountDatePlaceholder;

  /// No description provided for @accountDownloadStatement.
  ///
  /// In en, this message translates to:
  /// **'Download statement'**
  String get accountDownloadStatement;

  /// No description provided for @accountSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get accountSupportTitle;

  /// No description provided for @accountSupportPhone.
  ///
  /// In en, this message translates to:
  /// **'+2348144237401'**
  String get accountSupportPhone;

  /// No description provided for @accountSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'support@zolan.com'**
  String get accountSupportEmail;

  /// No description provided for @accountSupportWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Whatsapp'**
  String get accountSupportWhatsapp;

  /// No description provided for @accountSupportFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get accountSupportFacebook;

  /// No description provided for @accountSupportInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get accountSupportInstagram;

  /// No description provided for @accountSupportTwitter.
  ///
  /// In en, this message translates to:
  /// **'Twitter'**
  String get accountSupportTwitter;

  /// No description provided for @accountSupportPhoneUrl.
  ///
  /// In en, this message translates to:
  /// **'tel:+2348144237401'**
  String get accountSupportPhoneUrl;

  /// No description provided for @accountSupportEmailUrl.
  ///
  /// In en, this message translates to:
  /// **'mailto:support@zolan.com'**
  String get accountSupportEmailUrl;

  /// No description provided for @accountSupportWhatsappUrl.
  ///
  /// In en, this message translates to:
  /// **'https://wa.me/2348144237401'**
  String get accountSupportWhatsappUrl;

  /// No description provided for @accountSupportFacebookUrl.
  ///
  /// In en, this message translates to:
  /// **'https://facebook.com/zolan'**
  String get accountSupportFacebookUrl;

  /// No description provided for @accountSupportInstagramUrl.
  ///
  /// In en, this message translates to:
  /// **'https://instagram.com/zolan'**
  String get accountSupportInstagramUrl;

  /// No description provided for @accountSupportTwitterUrl.
  ///
  /// In en, this message translates to:
  /// **'https://x.com/zolan'**
  String get accountSupportTwitterUrl;

  /// No description provided for @accountTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get accountTermsTitle;

  /// No description provided for @accountPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get accountPrivacyTitle;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteIntroBefore.
  ///
  /// In en, this message translates to:
  /// **'We\'re sorry to see you go, '**
  String get accountDeleteIntroBefore;

  /// No description provided for @accountDeleteIntroAfter.
  ///
  /// In en, this message translates to:
  /// **'. To continue, please let us know why you\'d like to delete your account:'**
  String get accountDeleteIntroAfter;

  /// No description provided for @authForgotEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get authForgotEmailTitle;

  /// No description provided for @authForgotEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit verification code to this email'**
  String get authForgotEmailSubtitle;

  /// No description provided for @authForgotEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authForgotEmailLabel;

  /// No description provided for @authForgotEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authForgotEmailPlaceholder;

  /// No description provided for @authForgotEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'This email is invalid'**
  String get authForgotEmailInvalid;

  /// No description provided for @authForgotRequestOtp.
  ///
  /// In en, this message translates to:
  /// **'Request OTP'**
  String get authForgotRequestOtp;

  /// No description provided for @authForgotOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authForgotOtpTitle;

  /// No description provided for @authForgotResendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive a code?'**
  String get authForgotResendPrompt;

  /// No description provided for @authForgotResendAction.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get authForgotResendAction;

  /// No description provided for @authForgotOtpIncorrect.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Try again.'**
  String get authForgotOtpIncorrect;

  /// No description provided for @authForgotResendSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get authForgotResendSent;

  /// No description provided for @authForgotNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get authForgotNewPasswordTitle;

  /// No description provided for @authForgotNewPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Minimum of 8 characters'**
  String get authForgotNewPasswordSubtitle;

  /// No description provided for @authForgotNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authForgotNewPasswordLabel;

  /// No description provided for @authForgotNewPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authForgotNewPasswordPlaceholder;

  /// No description provided for @authForgotConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authForgotConfirmPasswordLabel;

  /// No description provided for @authForgotConfirmPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authForgotConfirmPasswordPlaceholder;

  /// No description provided for @authForgotPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password does not meet the requirements.'**
  String get authForgotPasswordTooShort;

  /// No description provided for @authForgotPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authForgotPasswordMismatch;

  /// No description provided for @authForgotSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'New password created successfully'**
  String get authForgotSuccessTitle;

  /// No description provided for @authForgotSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'You can now log in with your new password.'**
  String get authForgotSuccessBody;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Zolan'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your log in details to continue'**
  String get authLoginSubtitle;

  /// No description provided for @authLoginIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authLoginIdentifierLabel;

  /// No description provided for @authLoginIdentifierPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authLoginIdentifierPlaceholder;

  /// No description provided for @authLoginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authLoginForgotPassword;

  /// No description provided for @authLoginNewUserPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you a new user?'**
  String get authLoginNewUserPrompt;

  /// No description provided for @authLoginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authLoginCreateAccount;

  /// No description provided for @authLoginLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLoginLogIn;

  /// No description provided for @authLoginFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Zolan'**
  String get authLoginFallbackName;

  /// No description provided for @authLoginPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your passcode to log in'**
  String get authLoginPinSubtitle;

  /// No description provided for @authLoginPinForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password ?'**
  String get authLoginPinForgotPassword;

  /// No description provided for @authLoginNotYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Not your account?'**
  String get authLoginNotYourAccount;

  /// No description provided for @authLoginLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get authLoginLogOut;

  /// No description provided for @authLoginPinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passcode. Please try again.'**
  String get authLoginPinIncorrect;

  /// No description provided for @authOnboardingAsiaTitle.
  ///
  /// In en, this message translates to:
  /// **'Send money to Asia'**
  String get authOnboardingAsiaTitle;

  /// No description provided for @authOnboardingAsiaBody.
  ///
  /// In en, this message translates to:
  /// **'Send money to China, India, Indonesia, the Philippines and other Asian countries with ease.'**
  String get authOnboardingAsiaBody;

  /// No description provided for @authOnboardingGloballyTitle.
  ///
  /// In en, this message translates to:
  /// **'Send money globally'**
  String get authOnboardingGloballyTitle;

  /// No description provided for @authOnboardingGloballyBody.
  ///
  /// In en, this message translates to:
  /// **'Make international payments and send USD and EUR across borders.'**
  String get authOnboardingGloballyBody;

  /// No description provided for @authOnboardingAfricaTitle.
  ///
  /// In en, this message translates to:
  /// **'Send money across Africa'**
  String get authOnboardingAfricaTitle;

  /// No description provided for @authOnboardingAfricaBody.
  ///
  /// In en, this message translates to:
  /// **'Send money from one African country to another quickly and seamlessly.'**
  String get authOnboardingAfricaBody;

  /// No description provided for @authOnboardingStablecoinsTitle.
  ///
  /// In en, this message translates to:
  /// **'Send and receive Stablecoins'**
  String get authOnboardingStablecoinsTitle;

  /// No description provided for @authOnboardingStablecoinsBody.
  ///
  /// In en, this message translates to:
  /// **'Hold, convert, send and receive USDT and USDC with ease.'**
  String get authOnboardingStablecoinsBody;

  /// No description provided for @authOnboardingCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authOnboardingCreateAccount;

  /// No description provided for @authOnboardingOpenBusiness.
  ///
  /// In en, this message translates to:
  /// **'Open business'**
  String get authOnboardingOpenBusiness;

  /// No description provided for @authOnboardingLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authOnboardingLogIn;

  /// No description provided for @authOnboardingPersonalTab.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get authOnboardingPersonalTab;

  /// No description provided for @authOnboardingBusinessTab.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get authOnboardingBusinessTab;

  /// No description provided for @authOnboardingSuppliersTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay suppliers anywhere'**
  String get authOnboardingSuppliersTitle;

  /// No description provided for @authOnboardingSuppliersBody.
  ///
  /// In en, this message translates to:
  /// **'Send money across Africa, to Asia, the UK, the US, and Europe, all from one business account.'**
  String get authOnboardingSuppliersBody;

  /// No description provided for @authOnboardingRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'See your rate before you pay'**
  String get authOnboardingRatesTitle;

  /// No description provided for @authOnboardingRatesBody.
  ///
  /// In en, this message translates to:
  /// **'Fund your wallet in local currency or stablecoins. Enjoy upfront rates, clear fees, and locked-in payouts.'**
  String get authOnboardingRatesBody;

  /// No description provided for @authOnboardingAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Get paid in USD, GBP, and EUR'**
  String get authOnboardingAccountsTitle;

  /// No description provided for @authOnboardingAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'Receive payments from customers and partners abroad into dedicated foreign currency accounts.'**
  String get authOnboardingAccountsBody;

  /// No description provided for @authOnboardingGbpCode.
  ///
  /// In en, this message translates to:
  /// **'GBP'**
  String get authOnboardingGbpCode;

  /// No description provided for @authOnboardingGbpAmount.
  ///
  /// In en, this message translates to:
  /// **'u00a31,274.00'**
  String get authOnboardingGbpAmount;

  /// No description provided for @authOnboardingEurCode.
  ///
  /// In en, this message translates to:
  /// **'EUR'**
  String get authOnboardingEurCode;

  /// No description provided for @authOnboardingEurAmount.
  ///
  /// In en, this message translates to:
  /// **'u20ac890.12'**
  String get authOnboardingEurAmount;

  /// No description provided for @authOnboardingUsdCode.
  ///
  /// In en, this message translates to:
  /// **'USD'**
  String get authOnboardingUsdCode;

  /// No description provided for @authOnboardingUsdAmount.
  ///
  /// In en, this message translates to:
  /// **'\$2,344.00'**
  String get authOnboardingUsdAmount;

  /// No description provided for @authOnboardingUsdAccountMask.
  ///
  /// In en, this message translates to:
  /// **'u2022u2022u2022u2022 9074'**
  String get authOnboardingUsdAccountMask;

  /// No description provided for @authOnboardingTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Your team, your approvals'**
  String get authOnboardingTeamTitle;

  /// No description provided for @authOnboardingTeamBody.
  ///
  /// In en, this message translates to:
  /// **'Invite your team, set who can do what, and approve payments right from your phone.'**
  String get authOnboardingTeamBody;

  /// No description provided for @authOnboardingCreateAccountSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authOnboardingCreateAccountSheetTitle;

  /// No description provided for @authOnboardingLogInSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authOnboardingLogInSheetTitle;

  /// No description provided for @authOnboardingContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authOnboardingContinueWithApple;

  /// No description provided for @authOnboardingContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authOnboardingContinueWithGoogle;

  /// No description provided for @authOnboardingContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get authOnboardingContinueWithEmail;

  /// No description provided for @authOnboardingLogInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Login with Apple'**
  String get authOnboardingLogInWithApple;

  /// No description provided for @authOnboardingLogInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Login with Google'**
  String get authOnboardingLogInWithGoogle;

  /// No description provided for @authOnboardingLogInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Login with Email'**
  String get authOnboardingLogInWithEmail;

  /// No description provided for @authOnboardingSocialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This sign in option is not available yet.'**
  String get authOnboardingSocialUnavailable;

  /// No description provided for @authOnboardingPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'What kind of account would you like to open today?'**
  String get authOnboardingPickerTitle;

  /// No description provided for @authOnboardingIndividualTitle.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get authOnboardingIndividualTitle;

  /// No description provided for @authOnboardingIndividualBody.
  ///
  /// In en, this message translates to:
  /// **'Send and receive money in your own name.'**
  String get authOnboardingIndividualBody;

  /// No description provided for @authOnboardingIndividualNote.
  ///
  /// In en, this message translates to:
  /// **'Personal verification (KYC) with your ID'**
  String get authOnboardingIndividualNote;

  /// No description provided for @authOnboardingBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Registered business'**
  String get authOnboardingBusinessTitle;

  /// No description provided for @authOnboardingBusinessBody.
  ///
  /// In en, this message translates to:
  /// **'Pay and get paid in your company\'s name.'**
  String get authOnboardingBusinessBody;

  /// No description provided for @authOnboardingBusinessSelectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Account'**
  String get authOnboardingBusinessSelectedTitle;

  /// No description provided for @authOnboardingBusinessSelectedBody.
  ///
  /// In en, this message translates to:
  /// **'Send money directly to your recipient\'s bank account.'**
  String get authOnboardingBusinessSelectedBody;

  /// No description provided for @authOnboardingBusinessVerificationNote.
  ///
  /// In en, this message translates to:
  /// **'Business verification (KYB) with company registration documents'**
  String get authOnboardingBusinessVerificationNote;

  /// No description provided for @authOnboardingBusinessTeamNote.
  ///
  /// In en, this message translates to:
  /// **'Invite your team and set payment approvals'**
  String get authOnboardingBusinessTeamNote;

  /// No description provided for @authOnboardingPickerHintLead.
  ///
  /// In en, this message translates to:
  /// **'Not sure? If your company is officially registered with the government, choose '**
  String get authOnboardingPickerHintLead;

  /// No description provided for @authSignupSupporting.
  ///
  /// In en, this message translates to:
  /// **'Create your account to send, receive and hold money across borders.'**
  String get authSignupSupporting;

  /// No description provided for @authSignupGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authSignupGenericError;

  /// No description provided for @authSignupNationalityTitle.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get authSignupNationalityTitle;

  /// No description provided for @authSignupCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get authSignupCountryLabel;

  /// No description provided for @authSignupCountryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get authSignupCountryPlaceholder;

  /// No description provided for @authSignupCountrySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get authSignupCountrySheetTitle;

  /// No description provided for @authSignupEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get authSignupEmailTitle;

  /// No description provided for @authSignupEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authSignupEmailLabel;

  /// No description provided for @authSignupEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authSignupEmailPlaceholder;

  /// No description provided for @authSignupEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authSignupEmailInvalid;

  /// No description provided for @authSignupEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'The email address you entered has been used'**
  String get authSignupEmailTaken;

  /// No description provided for @authSignupOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authSignupOtpTitle;

  /// No description provided for @authSignupResendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive a code?'**
  String get authSignupResendPrompt;

  /// No description provided for @authSignupResendAction.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get authSignupResendAction;

  /// No description provided for @authSignupInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid code'**
  String get authSignupInvalidCode;

  /// No description provided for @authSignupResendSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get authSignupResendSent;

  /// No description provided for @authSignupBusinessDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Business details'**
  String get authSignupBusinessDetailsTitle;

  /// No description provided for @authSignupBusinessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get authSignupBusinessNameLabel;

  /// No description provided for @authSignupBusinessNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get authSignupBusinessNamePlaceholder;

  /// No description provided for @authSignupMiddleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Middle Name'**
  String get authSignupMiddleNameLabel;

  /// No description provided for @authSignupMiddleNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Middle Name'**
  String get authSignupMiddleNamePlaceholder;

  /// No description provided for @authSignupInterestLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do on Zolan?'**
  String get authSignupInterestLabel;

  /// No description provided for @authSignupReferralLabel.
  ///
  /// In en, this message translates to:
  /// **'How did you hear about Zolan?'**
  String get authSignupReferralLabel;

  /// No description provided for @authSignupSelectPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get authSignupSelectPlaceholder;

  /// No description provided for @authSignupDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get authSignupDetailsTitle;

  /// No description provided for @authSignupFirstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get authSignupFirstNameLabel;

  /// No description provided for @authSignupFirstNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get authSignupFirstNamePlaceholder;

  /// No description provided for @authSignupLastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authSignupLastNameLabel;

  /// No description provided for @authSignupLastNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authSignupLastNamePlaceholder;

  /// No description provided for @authSignupPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authSignupPhoneLabel;

  /// No description provided for @authSignupPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authSignupPhonePlaceholder;

  /// No description provided for @authSignupPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get authSignupPhoneInvalid;

  /// No description provided for @authSignupDialSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Select country code'**
  String get authSignupDialSheetTitle;

  /// No description provided for @authSignupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get authSignupPasswordTitle;

  /// No description provided for @authSignupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authSignupPasswordLabel;

  /// No description provided for @authSignupConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authSignupConfirmPasswordLabel;

  /// No description provided for @authSignupConfirmPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authSignupConfirmPasswordPlaceholder;

  /// No description provided for @authSignupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authSignupPasswordMismatch;

  /// No description provided for @authSignupRuleMinLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum of 8 characters'**
  String get authSignupRuleMinLength;

  /// No description provided for @authSignupRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get authSignupRuleUppercase;

  /// No description provided for @authSignupRuleLowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase'**
  String get authSignupRuleLowercase;

  /// No description provided for @authSignupRuleLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get authSignupRuleLetter;

  /// No description provided for @authSignupRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get authSignupRuleNumber;

  /// No description provided for @authSignupRuleSymbol.
  ///
  /// In en, this message translates to:
  /// **'Special characters'**
  String get authSignupRuleSymbol;

  /// No description provided for @authSignupSentenceUppercase.
  ///
  /// In en, this message translates to:
  /// **'Must include an uppercase letter'**
  String get authSignupSentenceUppercase;

  /// No description provided for @authSignupSentenceLowercase.
  ///
  /// In en, this message translates to:
  /// **'Must include a lowercase letter'**
  String get authSignupSentenceLowercase;

  /// No description provided for @authSignupSentenceLetter.
  ///
  /// In en, this message translates to:
  /// **'Must include a letter'**
  String get authSignupSentenceLetter;

  /// No description provided for @authSignupSentenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Must include a number'**
  String get authSignupSentenceNumber;

  /// No description provided for @authSignupSentenceSymbol.
  ///
  /// In en, this message translates to:
  /// **'Must include a symbol (\$?!,% etc)'**
  String get authSignupSentenceSymbol;

  /// No description provided for @authSignupPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new PIN'**
  String get authSignupPinTitle;

  /// No description provided for @authSignupPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new 6-digit code'**
  String get authSignupPinSubtitle;

  /// No description provided for @authSignupPinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get authSignupPinConfirmTitle;

  /// No description provided for @authSignupPinConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the same pin you just created'**
  String get authSignupPinConfirmSubtitle;

  /// No description provided for @authSignupPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Try again.'**
  String get authSignupPinMismatch;

  /// No description provided for @authSignupSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN created successfully'**
  String get authSignupSuccessTitle;

  /// No description provided for @authSignupSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your transaction PIN is ready.'**
  String get authSignupSuccessBody;

  /// No description provided for @authSignupNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get authSignupNotificationsTitle;

  /// No description provided for @authSignupNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll receive personalised notifications about transactions and account changes'**
  String get authSignupNotificationsBody;

  /// No description provided for @authSignupNotificationsEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get authSignupNotificationsEnable;

  /// No description provided for @authSignupNotificationsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip now'**
  String get authSignupNotificationsSkip;

  /// No description provided for @authSignupAccountCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully'**
  String get authSignupAccountCreatedTitle;

  /// No description provided for @authSignupStartExploring.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get authSignupStartExploring;

  /// No description provided for @authSignupAccountCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'You have successfully created your account'**
  String get authSignupAccountCreatedBody;

  /// No description provided for @convertAmountToConvert.
  ///
  /// In en, this message translates to:
  /// **'Amount we\'ll convert'**
  String get convertAmountToConvert;

  /// No description provided for @convertAmountToReceive.
  ///
  /// In en, this message translates to:
  /// **'Amount you will receive'**
  String get convertAmountToReceive;

  /// No description provided for @convertTodaysRate.
  ///
  /// In en, this message translates to:
  /// **'Today\'s rate'**
  String get convertTodaysRate;

  /// No description provided for @convertNoRate.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get convertNoRate;

  /// No description provided for @convertFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get convertFees;

  /// No description provided for @convertAmountWeSend.
  ///
  /// In en, this message translates to:
  /// **'Amount we\'ll send'**
  String get convertAmountWeSend;

  /// No description provided for @convertInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get convertInsufficientBalance;

  /// No description provided for @convertSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversion successful'**
  String get convertSuccessTitle;

  /// No description provided for @convertSuccessBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'Your money has been converted and is now in your wallet.'**
  String get convertSuccessBodyPlain;

  /// No description provided for @commonAppName.
  ///
  /// In en, this message translates to:
  /// **'Zolan'**
  String get commonAppName;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonContinueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinueLabel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get commonClearAll;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @commonShowBalance.
  ///
  /// In en, this message translates to:
  /// **'Show balance'**
  String get commonShowBalance;

  /// No description provided for @commonHideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide balance'**
  String get commonHideBalance;

  /// No description provided for @commonBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonBackspace;

  /// No description provided for @commonSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonSomethingWentWrong;

  /// No description provided for @commonPageLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We could not load this page. Check your connection and try again.'**
  String get commonPageLoadFailedBody;

  /// No description provided for @commonLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link'**
  String get commonLinkUnavailable;

  /// No description provided for @commonFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open this file'**
  String get commonFileUnavailable;

  /// No description provided for @commonSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get commonSelectCountry;

  /// No description provided for @commonSelectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get commonSelectCurrency;

  /// No description provided for @commonGetAccount.
  ///
  /// In en, this message translates to:
  /// **'Get account'**
  String get commonGetAccount;

  /// No description provided for @commonEmptyTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get commonEmptyTransactionsTitle;

  /// No description provided for @commonEmptyTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Your transaction will appear here'**
  String get commonEmptyTransactionsBody;

  /// No description provided for @commonStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get commonStatusSuccess;

  /// No description provided for @commonStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get commonStatusPending;

  /// No description provided for @commonStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get commonStatusFailed;

  /// No description provided for @commonTabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get commonTabHome;

  /// No description provided for @commonTabRates.
  ///
  /// In en, this message translates to:
  /// **'Rates'**
  String get commonTabRates;

  /// No description provided for @commonTabPayment.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonTabPayment;

  /// No description provided for @commonTabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get commonTabAccount;

  /// No description provided for @commonPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get commonPhoneLabel;

  /// No description provided for @commonPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get commonPhonePlaceholder;

  /// No description provided for @commonPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get commonPasswordLabel;

  /// No description provided for @commonPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get commonPasswordPlaceholder;

  /// No description provided for @debugTitle.
  ///
  /// In en, this message translates to:
  /// **'Security switches'**
  String get debugTitle;

  /// No description provided for @debugEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Open security switches'**
  String get debugEntryLabel;

  /// No description provided for @debugReset.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get debugReset;

  /// No description provided for @debugResetNote.
  ///
  /// In en, this message translates to:
  /// **'Switches also reset on every launch.'**
  String get debugResetNote;

  /// No description provided for @debugSectionSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get debugSectionSession;

  /// No description provided for @debugSectionDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get debugSectionDevice;

  /// No description provided for @debugSectionPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get debugSectionPayments;

  /// No description provided for @debugSectionKyc.
  ///
  /// In en, this message translates to:
  /// **'KYC'**
  String get debugSectionKyc;

  /// No description provided for @debugSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get debugSectionApp;

  /// No description provided for @debugSectionScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen and permissions'**
  String get debugSectionScreen;

  /// No description provided for @debugSessionOutcome.
  ///
  /// In en, this message translates to:
  /// **'Session outcome'**
  String get debugSessionOutcome;

  /// No description provided for @debugPersistSession.
  ///
  /// In en, this message translates to:
  /// **'Persist session'**
  String get debugPersistSession;

  /// No description provided for @debugLockTimeout.
  ///
  /// In en, this message translates to:
  /// **'Lock timeout'**
  String get debugLockTimeout;

  /// No description provided for @debugPinLockAfter.
  ///
  /// In en, this message translates to:
  /// **'PIN lock after wrong attempts'**
  String get debugPinLockAfter;

  /// No description provided for @debugDeviceIntegrity.
  ///
  /// In en, this message translates to:
  /// **'Device integrity'**
  String get debugDeviceIntegrity;

  /// No description provided for @debugIsNewDevice.
  ///
  /// In en, this message translates to:
  /// **'New device'**
  String get debugIsNewDevice;

  /// No description provided for @debugSendOutcome.
  ///
  /// In en, this message translates to:
  /// **'Send outcome'**
  String get debugSendOutcome;

  /// No description provided for @debugKycReview.
  ///
  /// In en, this message translates to:
  /// **'KYC review result'**
  String get debugKycReview;

  /// No description provided for @debugKycSubmitFails.
  ///
  /// In en, this message translates to:
  /// **'KYC submit fails'**
  String get debugKycSubmitFails;

  /// No description provided for @debugPayeeName.
  ///
  /// In en, this message translates to:
  /// **'Payee name'**
  String get debugPayeeName;

  /// No description provided for @debugDisabledChannels.
  ///
  /// In en, this message translates to:
  /// **'Disabled channels'**
  String get debugDisabledChannels;

  /// No description provided for @debugForceUpdate.
  ///
  /// In en, this message translates to:
  /// **'Force update'**
  String get debugForceUpdate;

  /// No description provided for @debugMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get debugMaintenance;

  /// No description provided for @debugBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get debugBiometrics;

  /// No description provided for @debugForceCaptured.
  ///
  /// In en, this message translates to:
  /// **'Force screen capture'**
  String get debugForceCaptured;

  /// No description provided for @debugPermissionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Permissions unavailable'**
  String get debugPermissionsUnavailable;

  /// No description provided for @debugMismatchedAddress.
  ///
  /// In en, this message translates to:
  /// **'Mismatched deposit address'**
  String get debugMismatchedAddress;

  /// No description provided for @debugConvertDisabled.
  ///
  /// In en, this message translates to:
  /// **'Convert switched off'**
  String get debugConvertDisabled;

  /// No description provided for @debugUsdAccountComingSoon.
  ///
  /// In en, this message translates to:
  /// **'USD account coming soon'**
  String get debugUsdAccountComingSoon;

  /// No description provided for @debugSimulateDeposit.
  ///
  /// In en, this message translates to:
  /// **'Simulate NGN deposit'**
  String get debugSimulateDeposit;

  /// No description provided for @debugConfigNotice.
  ///
  /// In en, this message translates to:
  /// **'Server notice'**
  String get debugConfigNotice;

  /// No description provided for @debugTwoFactorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Two-factor code invalid'**
  String get debugTwoFactorInvalidCode;

  /// No description provided for @debugSectionBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get debugSectionBusiness;

  /// No description provided for @debugKybSubmitFails.
  ///
  /// In en, this message translates to:
  /// **'Business verification submit fails'**
  String get debugKybSubmitFails;

  /// No description provided for @debugKybAutoVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify business after review delay'**
  String get debugKybAutoVerify;

  /// No description provided for @debugVerifyBusinessNow.
  ///
  /// In en, this message translates to:
  /// **'Verify business now'**
  String get debugVerifyBusinessNow;

  /// No description provided for @debugTeamAddFails.
  ///
  /// In en, this message translates to:
  /// **'Add team member fails'**
  String get debugTeamAddFails;

  /// No description provided for @debugTeamEmpty.
  ///
  /// In en, this message translates to:
  /// **'Team is empty'**
  String get debugTeamEmpty;

  /// No description provided for @debugIntegrityResponse.
  ///
  /// In en, this message translates to:
  /// **'Integrity response (set in code)'**
  String get debugIntegrityResponse;

  /// No description provided for @debugDeniedActions.
  ///
  /// In en, this message translates to:
  /// **'Denied actions'**
  String get debugDeniedActions;

  /// No description provided for @debugAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get debugAllowed;

  /// No description provided for @debugSeconds5.
  ///
  /// In en, this message translates to:
  /// **'5 s'**
  String get debugSeconds5;

  /// No description provided for @debugSeconds60.
  ///
  /// In en, this message translates to:
  /// **'60 s'**
  String get debugSeconds60;

  /// No description provided for @debugAttempts2.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get debugAttempts2;

  /// No description provided for @debugAttempts5.
  ///
  /// In en, this message translates to:
  /// **'5'**
  String get debugAttempts5;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get deviceTitle;

  /// No description provided for @deviceThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get deviceThisDevice;

  /// No description provided for @devicePlatformIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone'**
  String get devicePlatformIos;

  /// No description provided for @devicePlatformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get devicePlatformAndroid;

  /// No description provided for @deviceRevoke.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get deviceRevoke;

  /// No description provided for @deviceRevokeOthers.
  ///
  /// In en, this message translates to:
  /// **'Remove all other devices'**
  String get deviceRevokeOthers;

  /// No description provided for @deviceEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No other devices'**
  String get deviceEmptyTitle;

  /// No description provided for @deviceEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You are only signed in on this device.'**
  String get deviceEmptyBody;

  /// No description provided for @deviceRevokeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this device?'**
  String get deviceRevokeSheetTitle;

  /// No description provided for @deviceRevokeSheetBody.
  ///
  /// In en, this message translates to:
  /// **'It will be signed out and will need to sign in again.'**
  String get deviceRevokeSheetBody;

  /// No description provided for @deviceRevokeOthersSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove all other devices?'**
  String get deviceRevokeOthersSheetTitle;

  /// No description provided for @deviceRevokeOthersSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Every device except this one will be signed out.'**
  String get deviceRevokeOthersSheetBody;

  /// No description provided for @deviceRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get deviceRevokeConfirm;

  /// No description provided for @devicePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get devicePinTitle;

  /// No description provided for @devicePinBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN to remove devices.'**
  String get devicePinBody;

  /// No description provided for @devicePinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your PIN is incorrect.'**
  String get devicePinIncorrect;

  /// No description provided for @deviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'Device removed'**
  String get deviceRevoked;

  /// No description provided for @deviceRevokedOthers.
  ///
  /// In en, this message translates to:
  /// **'Other devices removed'**
  String get deviceRevokedOthers;

  /// No description provided for @guardKybRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your business'**
  String get guardKybRequiredTitle;

  /// No description provided for @guardKybRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'In order to proceed, we need you to complete our KYB process'**
  String get guardKybRequiredBody;

  /// No description provided for @guardKybRequiredAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get guardKybRequiredAction;

  /// No description provided for @guardChannelDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get guardChannelDisabledTitle;

  /// No description provided for @guardChannelDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'This option is switched off at the moment. Try again later.'**
  String get guardChannelDisabledBody;

  /// No description provided for @guardChannelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get guardChannelUnavailable;

  /// No description provided for @guardDeviceRestrictedTitle.
  ///
  /// In en, this message translates to:
  /// **'This device is restricted'**
  String get guardDeviceRestrictedTitle;

  /// No description provided for @guardDeviceRestrictedBody.
  ///
  /// In en, this message translates to:
  /// **'Money actions are not available on this device. Contact support if you think this is a mistake.'**
  String get guardDeviceRestrictedBody;

  /// No description provided for @guardUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not check your access'**
  String get guardUnavailableTitle;

  /// No description provided for @guardUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm what you can do right now. Check your connection and try again.'**
  String get guardUnavailableBody;

  /// No description provided for @guardMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Zolan is down for maintenance'**
  String get guardMaintenanceTitle;

  /// No description provided for @guardMaintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'We are making improvements. Please try again shortly.'**
  String get guardMaintenanceBody;

  /// No description provided for @guardUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Zolan to continue'**
  String get guardUpdateTitle;

  /// No description provided for @guardUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Install the latest version from the official store.'**
  String get guardUpdateBody;

  /// No description provided for @guardUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get guardUpdateAction;

  /// No description provided for @guardRestrictedBanner.
  ///
  /// In en, this message translates to:
  /// **'This device is restricted. Money actions are not available.'**
  String get guardRestrictedBanner;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi,'**
  String get homeGreeting;

  /// No description provided for @homeTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get homeTotalBalance;

  /// No description provided for @homeHiddenBalance.
  ///
  /// In en, this message translates to:
  /// **'\$******'**
  String get homeHiddenBalance;

  /// No description provided for @homeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get homeSend;

  /// No description provided for @homeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAdd;

  /// No description provided for @homeConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get homeConvert;

  /// No description provided for @homeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get homeWallet;

  /// No description provided for @homeRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get homeRecentTransactions;

  /// No description provided for @homeRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get homeRewards;

  /// No description provided for @homeSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get homeSupport;

  /// No description provided for @homeBannerAfrica.
  ///
  /// In en, this message translates to:
  /// **'Send money to South Africa, Ghana and Kenya'**
  String get homeBannerAfrica;

  /// No description provided for @homeBannerUsdChina.
  ///
  /// In en, this message translates to:
  /// **'Send USD to China and other corridors OR send USD'**
  String get homeBannerUsdChina;

  /// No description provided for @homeBannerIndia.
  ///
  /// In en, this message translates to:
  /// **'Send money to India'**
  String get homeBannerIndia;

  /// No description provided for @homeBannerStablecoin.
  ///
  /// In en, this message translates to:
  /// **'You can now hold, send & receive USDT and USDC on Zolan'**
  String get homeBannerStablecoin;

  /// No description provided for @homeNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotificationsTitle;

  /// No description provided for @homeNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notification'**
  String get homeNoNotifications;

  /// No description provided for @homeNoNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Your notification will appear here'**
  String get homeNoNotificationsBody;

  /// No description provided for @homeForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get homeForYou;

  /// No description provided for @homeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get homeGeneral;

  /// No description provided for @homeFirstDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'The first deposit is free'**
  String get homeFirstDepositTitle;

  /// No description provided for @homeFirstDepositBody.
  ///
  /// In en, this message translates to:
  /// **'Add funds by bank transfer with zero charges'**
  String get homeFirstDepositBody;

  /// No description provided for @homeFundWallet.
  ///
  /// In en, this message translates to:
  /// **'Fund my wallet'**
  String get homeFundWallet;

  /// No description provided for @kybVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Account verification'**
  String get kybVerificationTitle;

  /// No description provided for @kybStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get kybStatusVerified;

  /// No description provided for @kybStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get kybStatusUnderReview;

  /// No description provided for @kybBusinessInfoRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Business information'**
  String get kybBusinessInfoRowTitle;

  /// No description provided for @kybBusinessInfoRowBody.
  ///
  /// In en, this message translates to:
  /// **'Provide your business details'**
  String get kybBusinessInfoRowBody;

  /// No description provided for @kybAddressRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Address'**
  String get kybAddressRowTitle;

  /// No description provided for @kybAddressRowBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered business address.'**
  String get kybAddressRowBody;

  /// No description provided for @kybDocumentsRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Document'**
  String get kybDocumentsRowTitle;

  /// No description provided for @kybDocumentsRowBody.
  ///
  /// In en, this message translates to:
  /// **'Upload your business documents.'**
  String get kybDocumentsRowBody;

  /// No description provided for @kybOwnersRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get kybOwnersRowTitle;

  /// No description provided for @kybOwnersRowBody.
  ///
  /// In en, this message translates to:
  /// **'Add team members to manage payment'**
  String get kybOwnersRowBody;

  /// No description provided for @kybVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification completed'**
  String get kybVerifiedTitle;

  /// No description provided for @kybVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Your NGN bank account has been created. You can now view your account details to receive money'**
  String get kybVerifiedBody;

  /// No description provided for @kybDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get kybDone;

  /// No description provided for @kybSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your business is under review'**
  String get kybSubmitted;

  /// No description provided for @kybContinueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get kybContinueLabel;

  /// No description provided for @kybSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get kybSubmit;

  /// No description provided for @kybAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get kybAddNew;

  /// No description provided for @kybLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load your business verification.'**
  String get kybLoadFailed;

  /// No description provided for @kybInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your business information'**
  String get kybInfoTitle;

  /// No description provided for @kybCompanyType.
  ///
  /// In en, this message translates to:
  /// **'Company Type'**
  String get kybCompanyType;

  /// No description provided for @kybCompanyTypePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select type'**
  String get kybCompanyTypePlaceholder;

  /// No description provided for @kybRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'RN Number'**
  String get kybRegistrationNumber;

  /// No description provided for @kybTradingName.
  ///
  /// In en, this message translates to:
  /// **'Trading Name'**
  String get kybTradingName;

  /// No description provided for @kybTradingNameHelper.
  ///
  /// In en, this message translates to:
  /// **'The name your customers know by'**
  String get kybTradingNameHelper;

  /// No description provided for @kybDescription.
  ///
  /// In en, this message translates to:
  /// **'Business Description'**
  String get kybDescription;

  /// No description provided for @kybEmail.
  ///
  /// In en, this message translates to:
  /// **'Business Email'**
  String get kybEmail;

  /// No description provided for @kybTaxId.
  ///
  /// In en, this message translates to:
  /// **'Tax ID'**
  String get kybTaxId;

  /// No description provided for @kybIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get kybIndustry;

  /// No description provided for @kybIndustryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select Industry'**
  String get kybIndustryPlaceholder;

  /// No description provided for @kybPhone.
  ///
  /// In en, this message translates to:
  /// **'Business Phone Number'**
  String get kybPhone;

  /// No description provided for @kybPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'812345678'**
  String get kybPhonePlaceholder;

  /// No description provided for @kybAnnualTurnover.
  ///
  /// In en, this message translates to:
  /// **'Expected monthly income'**
  String get kybAnnualTurnover;

  /// No description provided for @kybIncomeSource.
  ///
  /// In en, this message translates to:
  /// **'Primary source of funds'**
  String get kybIncomeSource;

  /// No description provided for @kybMonthlyVolume.
  ///
  /// In en, this message translates to:
  /// **'Monthly transaction volume'**
  String get kybMonthlyVolume;

  /// No description provided for @kybPayoutCount.
  ///
  /// In en, this message translates to:
  /// **'Expected number of payouts per month'**
  String get kybPayoutCount;

  /// No description provided for @kybWebsite.
  ///
  /// In en, this message translates to:
  /// **'Business Website (Optional)'**
  String get kybWebsite;

  /// No description provided for @kybWebsitePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Business Website'**
  String get kybWebsitePlaceholder;

  /// No description provided for @kybSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get kybSelect;

  /// No description provided for @kybCompanyTypeSheet.
  ///
  /// In en, this message translates to:
  /// **'Company Type'**
  String get kybCompanyTypeSheet;

  /// No description provided for @kybIndustrySheet.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get kybIndustrySheet;

  /// No description provided for @kybAnnualTurnoverSheet.
  ///
  /// In en, this message translates to:
  /// **'Annual Turnover'**
  String get kybAnnualTurnoverSheet;

  /// No description provided for @kybIncomeSourceSheet.
  ///
  /// In en, this message translates to:
  /// **'Primary Source of Income'**
  String get kybIncomeSourceSheet;

  /// No description provided for @kybMonthlyVolumeSheet.
  ///
  /// In en, this message translates to:
  /// **'Monthly transaction volume'**
  String get kybMonthlyVolumeSheet;

  /// No description provided for @kybPayoutCountSheet.
  ///
  /// In en, this message translates to:
  /// **'Expected number of payouts per month'**
  String get kybPayoutCountSheet;

  /// No description provided for @kybAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your business address'**
  String get kybAddressTitle;

  /// No description provided for @kybStreet.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get kybStreet;

  /// No description provided for @kybCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get kybCity;

  /// No description provided for @kybState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get kybState;

  /// No description provided for @kybStateSheet.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get kybStateSheet;

  /// No description provided for @kybCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get kybCountry;

  /// No description provided for @kybCountryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get kybCountryPlaceholder;

  /// No description provided for @kybPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get kybPostalCode;

  /// No description provided for @kybProofType.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address type'**
  String get kybProofType;

  /// No description provided for @kybProofTypePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select proof of address type'**
  String get kybProofTypePlaceholder;

  /// No description provided for @kybProofSheet.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address'**
  String get kybProofSheet;

  /// No description provided for @kybProofHelper.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address must show your business address.'**
  String get kybProofHelper;

  /// No description provided for @kybDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload business document'**
  String get kybDocumentsTitle;

  /// No description provided for @kybUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get kybUploadFile;

  /// No description provided for @kybUploadFormats.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG'**
  String get kybUploadFormats;

  /// No description provided for @kybChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get kybChooseFile;

  /// No description provided for @kybTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get kybTakePhoto;

  /// No description provided for @kybChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get kybChooseFromLibrary;

  /// No description provided for @kybChooseFromFile.
  ///
  /// In en, this message translates to:
  /// **'Choose from file'**
  String get kybChooseFromFile;

  /// No description provided for @kybOwnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Who owns or controls this business?'**
  String get kybOwnersTitle;

  /// No description provided for @kybOwnersNotice.
  ///
  /// In en, this message translates to:
  /// **'Regulatory requirements mandate that all individuals owning 25% or more of this business must be declared.'**
  String get kybOwnersNotice;

  /// No description provided for @kybFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get kybFullName;

  /// No description provided for @kybEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get kybEmailAddress;

  /// No description provided for @kybPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get kybPhoneNumber;

  /// No description provided for @kybDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get kybDateOfBirth;

  /// No description provided for @kybDateOfBirthPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'dd/mm/yyyy'**
  String get kybDateOfBirthPlaceholder;

  /// No description provided for @kybGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get kybGender;

  /// No description provided for @kybGenderSheet.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get kybGenderSheet;

  /// No description provided for @kybResidentialAddress.
  ///
  /// In en, this message translates to:
  /// **'Residential Address'**
  String get kybResidentialAddress;

  /// No description provided for @kybOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership %'**
  String get kybOwnership;

  /// No description provided for @kybIdDocumentType.
  ///
  /// In en, this message translates to:
  /// **'ID Document Type'**
  String get kybIdDocumentType;

  /// No description provided for @kybIdDocumentTypePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select ID Document Type'**
  String get kybIdDocumentTypePlaceholder;

  /// No description provided for @kybIdDocumentUpload.
  ///
  /// In en, this message translates to:
  /// **'ID Document'**
  String get kybIdDocumentUpload;

  /// No description provided for @kybIsDirector.
  ///
  /// In en, this message translates to:
  /// **'Are you a director?'**
  String get kybIsDirector;

  /// No description provided for @kybIsPoliticallyExposed.
  ///
  /// In en, this message translates to:
  /// **'Are you a politically exposed person (PEP).'**
  String get kybIsPoliticallyExposed;

  /// No description provided for @kybAddedOwners.
  ///
  /// In en, this message translates to:
  /// **'Owners and directors'**
  String get kybAddedOwners;

  /// No description provided for @kybOwnerAdded.
  ///
  /// In en, this message translates to:
  /// **'Owner saved'**
  String get kybOwnerAdded;

  /// No description provided for @kycYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get kycYes;

  /// No description provided for @kycNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get kycNo;

  /// No description provided for @kycContinueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get kycContinueLabel;

  /// No description provided for @kycTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get kycTryAgain;

  /// No description provided for @kycSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your KYC Verification'**
  String get kycSheetTitle;

  /// No description provided for @kycSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your details to unlock more features and higher transaction limits.'**
  String get kycSheetBody;

  /// No description provided for @kycIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'ID Verification'**
  String get kycIdentityTitle;

  /// No description provided for @kycIdentityBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity with a valid ID.'**
  String get kycIdentityBody;

  /// No description provided for @kycAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof of Address'**
  String get kycAddressTitle;

  /// No description provided for @kycAddressBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm your residential address with a supporting document.'**
  String get kycAddressBody;

  /// No description provided for @kycDueDiligenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Enhanced Due Diligence'**
  String get kycDueDiligenceTitle;

  /// No description provided for @kycDueDiligenceBody.
  ///
  /// In en, this message translates to:
  /// **'Provide additional information for enhanced verification.'**
  String get kycDueDiligenceBody;

  /// No description provided for @kycStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get kycStatusApproved;

  /// No description provided for @kycStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get kycStatusInReview;

  /// No description provided for @kycStatusNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get kycStatusNotVerified;

  /// No description provided for @kycStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get kycStatusRejected;

  /// No description provided for @kycStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get kycStatusLocked;

  /// No description provided for @kycRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'We could not verify these details.'**
  String get kycRejectedBody;

  /// No description provided for @kycLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Complete the previous level first.'**
  String get kycLockedBody;

  /// No description provided for @kycCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your KYC'**
  String get kycCardTitle;

  /// No description provided for @kycCardTitleBusiness.
  ///
  /// In en, this message translates to:
  /// **'Complete your KYB'**
  String get kycCardTitleBusiness;

  /// No description provided for @kycCardBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to unlock secure payments.'**
  String get kycCardBody;

  /// No description provided for @kycCardAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get kycCardAction;

  /// No description provided for @kycCardPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get kycCardPendingTitle;

  /// No description provided for @kycReviewBody.
  ///
  /// In en, this message translates to:
  /// **'We will let you know once your details are reviewed'**
  String get kycReviewBody;

  /// No description provided for @kycCardFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get kycCardFailedTitle;

  /// No description provided for @kycCardFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your details. Try again.'**
  String get kycCardFailedBody;

  /// No description provided for @kycSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Details submitted'**
  String get kycSubmittedTitle;

  /// No description provided for @kycUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get kycUploadFile;

  /// No description provided for @kycUploadFormats.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG'**
  String get kycUploadFormats;

  /// No description provided for @kycUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not read that file. Try another.'**
  String get kycUploadFailed;

  /// No description provided for @kycRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get kycRemoveFile;

  /// No description provided for @lockDevicesRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get lockDevicesRowTitle;

  /// No description provided for @lockFaceId.
  ///
  /// In en, this message translates to:
  /// **'Face ID'**
  String get lockFaceId;

  /// No description provided for @lockTouchId.
  ///
  /// In en, this message translates to:
  /// **'Touch ID'**
  String get lockTouchId;

  /// No description provided for @lockFingerprint.
  ///
  /// In en, this message translates to:
  /// **'fingerprint'**
  String get lockFingerprint;

  /// No description provided for @lockFaceUnlock.
  ///
  /// In en, this message translates to:
  /// **'face unlock'**
  String get lockFaceUnlock;

  /// No description provided for @lockBiometrics.
  ///
  /// In en, this message translates to:
  /// **'biometrics'**
  String get lockBiometrics;

  /// No description provided for @lockEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you to turn on biometric unlock.'**
  String get lockEnableReason;

  /// No description provided for @lockUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Zolan'**
  String get lockUnlockReason;

  /// No description provided for @lockEnableFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock was not turned on.'**
  String get lockEnableFailed;

  /// No description provided for @lockOfferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get lockOfferConfirm;

  /// No description provided for @lockOfferLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get lockOfferLater;

  /// No description provided for @lockLogInWithPin.
  ///
  /// In en, this message translates to:
  /// **'Log in with PIN'**
  String get lockLogInWithPin;

  /// No description provided for @paymentPaymentTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment type'**
  String get paymentPaymentTypeTitle;

  /// No description provided for @paymentRecipientTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are you sending to?'**
  String get paymentRecipientTitle;

  /// No description provided for @paymentSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get paymentSearchPlaceholder;

  /// No description provided for @paymentNoRecipientTitle.
  ///
  /// In en, this message translates to:
  /// **'No recipient'**
  String get paymentNoRecipientTitle;

  /// No description provided for @paymentNoRecipientBody.
  ///
  /// In en, this message translates to:
  /// **'Your recipient will appear here'**
  String get paymentNoRecipientBody;

  /// No description provided for @paymentSendToNewRecipient.
  ///
  /// In en, this message translates to:
  /// **'Send to new recipient'**
  String get paymentSendToNewRecipient;

  /// No description provided for @paymentAllCurrencies.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get paymentAllCurrencies;

  /// No description provided for @paymentAllRecipients.
  ///
  /// In en, this message translates to:
  /// **'All recipients'**
  String get paymentAllRecipients;

  /// No description provided for @paymentMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get paymentMoreTitle;

  /// No description provided for @paymentRemoveRecipientTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove recipient'**
  String get paymentRemoveRecipientTitle;

  /// No description provided for @paymentRemoveRecipientBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove this recipient'**
  String get paymentRemoveRecipientBody;

  /// No description provided for @paymentCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Select their currency'**
  String get paymentCurrencyTitle;

  /// No description provided for @paymentCurrencySearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by country or currency'**
  String get paymentCurrencySearchPlaceholder;

  /// No description provided for @paymentStablecoinGroup.
  ///
  /// In en, this message translates to:
  /// **'Stablecoin'**
  String get paymentStablecoinGroup;

  /// No description provided for @paymentNoCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'No result'**
  String get paymentNoCurrencyTitle;

  /// No description provided for @paymentNoCurrencyBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or code'**
  String get paymentNoCurrencyBody;

  /// No description provided for @paymentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the recipient account details'**
  String get paymentDetailsTitle;

  /// No description provided for @paymentBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get paymentBankName;

  /// No description provided for @paymentNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get paymentNoMatches;

  /// No description provided for @paymentPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paymentPaste;

  /// No description provided for @paymentAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get paymentAccountNumber;

  /// No description provided for @paymentAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get paymentAccountName;

  /// No description provided for @paymentOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get paymentOr;

  /// No description provided for @paymentUploadQr.
  ///
  /// In en, this message translates to:
  /// **'Upload QR Code'**
  String get paymentUploadQr;

  /// No description provided for @paymentUploadQrHint.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG less than 5MB'**
  String get paymentUploadQrHint;

  /// No description provided for @paymentSaveBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Save beneficiary'**
  String get paymentSaveBeneficiary;

  /// No description provided for @paymentRecipientNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your payment went through, but we could not save this recipient'**
  String get paymentRecipientNotSaved;

  /// No description provided for @paymentAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'Amount to Send'**
  String get paymentAmountTitle;

  /// No description provided for @paymentTodaysRate.
  ///
  /// In en, this message translates to:
  /// **'Today\'s rate'**
  String get paymentTodaysRate;

  /// No description provided for @paymentNoRate.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get paymentNoRate;

  /// No description provided for @paymentFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get paymentFees;

  /// No description provided for @paymentAmountWeSend.
  ///
  /// In en, this message translates to:
  /// **'Amount we\'ll send'**
  String get paymentAmountWeSend;

  /// No description provided for @paymentInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance'**
  String get paymentInsufficientBalance;

  /// No description provided for @paymentSelectBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Select balance'**
  String get paymentSelectBalanceTitle;

  /// No description provided for @paymentCashGroup.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCashGroup;

  /// No description provided for @paymentReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Transaction'**
  String get paymentReviewTitle;

  /// No description provided for @paymentAmountToSend.
  ///
  /// In en, this message translates to:
  /// **'Amount to send'**
  String get paymentAmountToSend;

  /// No description provided for @paymentPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentPaymentMethod;

  /// No description provided for @paymentDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get paymentDescriptionLabel;

  /// No description provided for @paymentDescriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get paymentDescriptionPlaceholder;

  /// No description provided for @paymentSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get paymentSend;

  /// No description provided for @paymentPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to approve transaction'**
  String get paymentPinTitle;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer successful!'**
  String get paymentSuccessTitle;

  /// No description provided for @paymentSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer submitted'**
  String get paymentSubmittedTitle;

  /// No description provided for @paymentShareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Share receipt'**
  String get paymentShareReceipt;

  /// No description provided for @paymentFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction failed'**
  String get paymentFailedTitle;

  /// No description provided for @paymentFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete your transfer. Please try again.'**
  String get paymentFailedBody;

  /// No description provided for @paymentSafetyPayeeMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Name does not match'**
  String get paymentSafetyPayeeMismatchTitle;

  /// No description provided for @paymentSafetyPayeeMismatchBody.
  ///
  /// In en, this message translates to:
  /// **'The name on this account is different from the name you entered. Go back and check the details.'**
  String get paymentSafetyPayeeMismatchBody;

  /// No description provided for @paymentSafetyBlockedHint.
  ///
  /// In en, this message translates to:
  /// **'You cannot continue until this is resolved.'**
  String get paymentSafetyBlockedHint;

  /// No description provided for @ratesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rates'**
  String get ratesTitle;

  /// No description provided for @ratesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ratesAll;

  /// No description provided for @ratesGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get ratesGlobal;

  /// No description provided for @ratesAfrica.
  ///
  /// In en, this message translates to:
  /// **'Africa'**
  String get ratesAfrica;

  /// No description provided for @ratesAsia.
  ///
  /// In en, this message translates to:
  /// **'Asia'**
  String get ratesAsia;

  /// No description provided for @ratesRecipientsGet.
  ///
  /// In en, this message translates to:
  /// **'Recipients gets'**
  String get ratesRecipientsGet;

  /// No description provided for @ratesYouPay.
  ///
  /// In en, this message translates to:
  /// **'You pay'**
  String get ratesYouPay;

  /// No description provided for @ratesPayout.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get ratesPayout;

  /// No description provided for @ratesPayoutPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get ratesPayoutPlaceholder;

  /// No description provided for @ratesTodaysRate.
  ///
  /// In en, this message translates to:
  /// **'Today\'s rate'**
  String get ratesTodaysRate;

  /// No description provided for @ratesFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get ratesFees;

  /// No description provided for @ratesAmountWeSend.
  ///
  /// In en, this message translates to:
  /// **'Amount we\'ll send'**
  String get ratesAmountWeSend;

  /// No description provided for @ratesSendMoney.
  ///
  /// In en, this message translates to:
  /// **'Send Money'**
  String get ratesSendMoney;

  /// No description provided for @ratesSendToWhichCurrency.
  ///
  /// In en, this message translates to:
  /// **'Send to which currency?'**
  String get ratesSendToWhichCurrency;

  /// No description provided for @ratesSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by country or currency'**
  String get ratesSearchPlaceholder;

  /// No description provided for @ratesRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get ratesRecent;

  /// No description provided for @ratesWaitlistButton.
  ///
  /// In en, this message translates to:
  /// **'Notify me when it\'s live'**
  String get ratesWaitlistButton;

  /// No description provided for @ratesWaitlistJoined.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist'**
  String get ratesWaitlistJoined;

  /// No description provided for @referralHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Send your referral to friends you\'d like to invite to Zolan.'**
  String get referralHeroBody;

  /// No description provided for @referralCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your referral code'**
  String get referralCodeLabel;

  /// No description provided for @referralCopyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get referralCopyLabel;

  /// No description provided for @referralCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get referralCodeCopied;

  /// No description provided for @referralSignups.
  ///
  /// In en, this message translates to:
  /// **'REFERRED SIGNUPS'**
  String get referralSignups;

  /// No description provided for @referralEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total Earnings'**
  String get referralEarnings;

  /// No description provided for @referralHistory.
  ///
  /// In en, this message translates to:
  /// **'Referrals History'**
  String get referralHistory;

  /// No description provided for @referralEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No referrals'**
  String get referralEmptyTitle;

  /// No description provided for @referralEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends'**
  String get referralEmptyBody;

  /// No description provided for @referralShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get referralShareLink;

  /// No description provided for @referralLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load your referrals'**
  String get referralLoadFailed;

  /// No description provided for @securityCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden while your screen is shared'**
  String get securityCaptureTitle;

  /// No description provided for @securityCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Sensitive details come back when screen recording or mirroring stops.'**
  String get securityCaptureBody;

  /// No description provided for @securityScreenshotNotice.
  ///
  /// In en, this message translates to:
  /// **'Screenshot taken. It shows sensitive details, so keep it private.'**
  String get securityScreenshotNotice;

  /// No description provided for @securityCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy. Try again.'**
  String get securityCopyFailed;

  /// No description provided for @securityAddressNetworkUnknown.
  ///
  /// In en, this message translates to:
  /// **'This address has an unknown network, so it is hidden. Contact support.'**
  String get securityAddressNetworkUnknown;

  /// No description provided for @sessionPinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your PIN is incorrect.'**
  String get sessionPinIncorrect;

  /// No description provided for @sessionDeletePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get sessionDeletePinTitle;

  /// No description provided for @sessionDeletePinBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN to permanently delete your account. This cannot be undone.'**
  String get sessionDeletePinBody;

  /// No description provided for @startupAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Zolan'**
  String get startupAppTitle;

  /// No description provided for @startupTitle.
  ///
  /// In en, this message translates to:
  /// **'Zolan is not set up'**
  String get startupTitle;

  /// No description provided for @startupBody.
  ///
  /// In en, this message translates to:
  /// **'This build is missing its secure server settings. Install the latest version from the official store.'**
  String get startupBody;

  /// No description provided for @stepUpPinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your PIN is incorrect. Try again.'**
  String get stepUpPinIncorrect;

  /// No description provided for @stepUpPinLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many incorrect PIN attempts. You were signed out to protect your account.'**
  String get stepUpPinLocked;

  /// No description provided for @stepUpStepUpAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN again to confirm this transfer.'**
  String get stepUpStepUpAgain;

  /// No description provided for @stepUpMethodUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This action needs a confirmation method this app does not support yet.'**
  String get stepUpMethodUnavailable;

  /// No description provided for @stepUpProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing your transfer'**
  String get stepUpProcessingTitle;

  /// No description provided for @stepUpProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'We are confirming your transfer with the bank. This can take a moment.'**
  String get stepUpProcessingBody;

  /// No description provided for @stepUpProcessingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Processing, please wait'**
  String get stepUpProcessingSubtitle;

  /// No description provided for @stepUpPreviousStillProcessing.
  ///
  /// In en, this message translates to:
  /// **'A previous transfer is still processing. Wait for it to finish.'**
  String get stepUpPreviousStillProcessing;

  /// No description provided for @stepUpPreviewChanged.
  ///
  /// In en, this message translates to:
  /// **'The amounts changed. Review the transfer again.'**
  String get stepUpPreviewChanged;

  /// No description provided for @stepUpPayeeNotVerified.
  ///
  /// In en, this message translates to:
  /// **'The recipient name could not be confirmed. Check the details.'**
  String get stepUpPayeeNotVerified;

  /// No description provided for @stepUpNoticeBlocking.
  ///
  /// In en, this message translates to:
  /// **'This transfer cannot continue right now.'**
  String get stepUpNoticeBlocking;

  /// No description provided for @stepUpTransferNotExecuted.
  ///
  /// In en, this message translates to:
  /// **'The transfer did not go through. You were not charged.'**
  String get stepUpTransferNotExecuted;

  /// No description provided for @stepUpResumedApproved.
  ///
  /// In en, this message translates to:
  /// **'Your earlier transfer went through.'**
  String get stepUpResumedApproved;

  /// No description provided for @stepUpConvertPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to confirm'**
  String get stepUpConvertPinTitle;

  /// No description provided for @stepUpConvertPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this conversion with your PIN.'**
  String get stepUpConvertPinSubtitle;

  /// No description provided for @stepUpAddBankAccountPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this bank account with your PIN.'**
  String get stepUpAddBankAccountPinSubtitle;

  /// No description provided for @stepUpConvertProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing your conversion'**
  String get stepUpConvertProcessingTitle;

  /// No description provided for @stepUpConvertProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'We are confirming your conversion. This can take a moment.'**
  String get stepUpConvertProcessingBody;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTitle;

  /// No description provided for @teamSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get teamSearchPlaceholder;

  /// No description provided for @teamAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add team member'**
  String get teamAddMember;

  /// No description provided for @teamEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No teams'**
  String get teamEmptyTitle;

  /// No description provided for @teamEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a team member'**
  String get teamEmptyBody;

  /// No description provided for @teamDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Team member'**
  String get teamDetailTitle;

  /// No description provided for @teamEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get teamEmail;

  /// No description provided for @teamStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get teamStatus;

  /// No description provided for @teamStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get teamStatusActive;

  /// No description provided for @teamStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get teamStatusBlocked;

  /// No description provided for @teamBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get teamBlock;

  /// No description provided for @teamUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get teamUnblock;

  /// No description provided for @teamEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get teamEdit;

  /// No description provided for @teamRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove team member'**
  String get teamRemoveMember;

  /// No description provided for @teamRemoveMemberBody.
  ///
  /// In en, this message translates to:
  /// **'They will lose access to this business'**
  String get teamRemoveMemberBody;

  /// No description provided for @teamBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block this team member?'**
  String get teamBlockTitle;

  /// No description provided for @teamBlockBody.
  ///
  /// In en, this message translates to:
  /// **'They will not be able to use the business account until you unblock them.'**
  String get teamBlockBody;

  /// No description provided for @teamRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this team member?'**
  String get teamRemoveTitle;

  /// No description provided for @teamRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'They will lose access to the business account. This cannot be undone.'**
  String get teamRemoveBody;

  /// No description provided for @teamRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get teamRemove;

  /// No description provided for @teamAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add team member'**
  String get teamAddTitle;

  /// No description provided for @teamEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit team member'**
  String get teamEditTitle;

  /// No description provided for @teamFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get teamFirstName;

  /// No description provided for @teamLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get teamLastName;

  /// No description provided for @teamEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get teamEmailAddress;

  /// No description provided for @teamPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get teamPhoneNumber;

  /// No description provided for @teamPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'812345678'**
  String get teamPhonePlaceholder;

  /// No description provided for @teamGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get teamGender;

  /// No description provided for @teamRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teamRole;

  /// No description provided for @teamSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get teamSubmit;

  /// No description provided for @teamConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get teamConfirm;

  /// No description provided for @teamAdded.
  ///
  /// In en, this message translates to:
  /// **'Team member added'**
  String get teamAdded;

  /// No description provided for @teamUpdated.
  ///
  /// In en, this message translates to:
  /// **'Team member updated'**
  String get teamUpdated;

  /// No description provided for @teamBlocked.
  ///
  /// In en, this message translates to:
  /// **'Team member blocked'**
  String get teamBlocked;

  /// No description provided for @teamUnblocked.
  ///
  /// In en, this message translates to:
  /// **'Team member unblocked'**
  String get teamUnblocked;

  /// No description provided for @teamRemoved.
  ///
  /// In en, this message translates to:
  /// **'Team member removed'**
  String get teamRemoved;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @transactionsTitleOf.
  ///
  /// In en, this message translates to:
  /// **'{type, select, deposit{Deposit from {counterparty}} withdrawal{Withdrawal to {counterparty}} transfer{Sent to {counterparty}} payment{Payment to {counterparty}} other{{counterparty}}}'**
  String transactionsTitleOf(String type, String counterparty);

  /// No description provided for @transactionsFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get transactionsFilters;

  /// No description provided for @transactionsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get transactionsCurrency;

  /// No description provided for @transactionsType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get transactionsType;

  /// No description provided for @transactionsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionsDate;

  /// No description provided for @transactionsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get transactionsAll;

  /// No description provided for @transactionsAllType.
  ///
  /// In en, this message translates to:
  /// **'All type'**
  String get transactionsAllType;

  /// No description provided for @transactionsConversion.
  ///
  /// In en, this message translates to:
  /// **'Conversion'**
  String get transactionsConversion;

  /// No description provided for @transactionsWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get transactionsWithdrawal;

  /// No description provided for @transactionsFunding.
  ///
  /// In en, this message translates to:
  /// **'Funding'**
  String get transactionsFunding;

  /// No description provided for @transactionsTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transactionsTransfer;

  /// No description provided for @transactionsPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get transactionsPayment;

  /// No description provided for @transactionsAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get transactionsAllTime;

  /// No description provided for @transactionsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get transactionsLastWeek;

  /// No description provided for @transactionsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get transactionsLastMonth;

  /// No description provided for @transactionsCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get transactionsCustom;

  /// No description provided for @transactionsFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transactionsFrom;

  /// No description provided for @transactionsTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transactionsTo;

  /// No description provided for @transactionsDatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'DD-MM-YYYY'**
  String get transactionsDatePlaceholder;

  /// No description provided for @transactionsApplyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply Filter'**
  String get transactionsApplyFilter;

  /// No description provided for @transactionsSummary.
  ///
  /// In en, this message translates to:
  /// **'Transactions summary'**
  String get transactionsSummary;

  /// No description provided for @transactionsRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get transactionsRecipient;

  /// No description provided for @transactionsExchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate'**
  String get transactionsExchangeRate;

  /// No description provided for @transactionsTransactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction type'**
  String get transactionsTransactionType;

  /// No description provided for @transactionsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get transactionsStatus;

  /// No description provided for @transactionsDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get transactionsDateAndTime;

  /// No description provided for @transactionsReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get transactionsReference;

  /// No description provided for @transactionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get transactionsDescription;

  /// No description provided for @transactionsDownloadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Download receipt'**
  String get transactionsDownloadReceipt;

  /// No description provided for @transactionsReportTransaction.
  ///
  /// In en, this message translates to:
  /// **'Report Transactions'**
  String get transactionsReportTransaction;

  /// No description provided for @transactionsReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Zolan receipt'**
  String get transactionsReceiptTitle;

  /// No description provided for @twoFactorRow.
  ///
  /// In en, this message translates to:
  /// **'Two-factor Authentication'**
  String get twoFactorRow;

  /// No description provided for @twoFactorRowOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get twoFactorRowOn;

  /// No description provided for @twoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor Authentication'**
  String get twoFactorTitle;

  /// No description provided for @twoFactorDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download and Open authenticator'**
  String get twoFactorDownloadTitle;

  /// No description provided for @twoFactorDownloadBody.
  ///
  /// In en, this message translates to:
  /// **'E.g Google Authenticator, Microsoft Authenticator'**
  String get twoFactorDownloadBody;

  /// No description provided for @twoFactorEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification code'**
  String get twoFactorEnterTitle;

  /// No description provided for @twoFactorEnterBody.
  ///
  /// In en, this message translates to:
  /// **'Once entered correctly, two-factor authentication will be turned on for your account.'**
  String get twoFactorEnterBody;

  /// No description provided for @twoFactorActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate 2FA'**
  String get twoFactorActivate;

  /// No description provided for @twoFactorDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate 2FA'**
  String get twoFactorDeactivate;

  /// No description provided for @twoFactorDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate 2FA?'**
  String get twoFactorDeactivateTitle;

  /// No description provided for @twoFactorDeactivateBody.
  ///
  /// In en, this message translates to:
  /// **'Your account will be less secure without the extra layer of protection.'**
  String get twoFactorDeactivateBody;

  /// No description provided for @twoFactorDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication turned off'**
  String get twoFactorDeactivated;

  /// No description provided for @twoFactorScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code'**
  String get twoFactorScanTitle;

  /// No description provided for @twoFactorScanBody.
  ///
  /// In en, this message translates to:
  /// **'Open your authenticator app, copy the code or point your camera at the code below.'**
  String get twoFactorScanBody;

  /// No description provided for @twoFactorOrScan.
  ///
  /// In en, this message translates to:
  /// **'Or scan this QR code'**
  String get twoFactorOrScan;

  /// No description provided for @twoFactorCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy setup key'**
  String get twoFactorCopyKey;

  /// No description provided for @twoFactorCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the setup key.'**
  String get twoFactorCopyFailed;

  /// No description provided for @twoFactorContinueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get twoFactorContinueLabel;

  /// No description provided for @twoFactorCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your authenticator code'**
  String get twoFactorCodeTitle;

  /// No description provided for @twoFactorCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digit code generated from the authenticator app'**
  String get twoFactorCodeBody;

  /// No description provided for @twoFactorEnabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication enabled!'**
  String get twoFactorEnabledTitle;

  /// No description provided for @twoFactorEnabledBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is now more secure with an extra layer of protection.'**
  String get twoFactorEnabledBody;

  /// No description provided for @twoFactorDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get twoFactorDone;

  /// No description provided for @walletWalletsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get walletWalletsTitle;

  /// No description provided for @walletCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get walletCash;

  /// No description provided for @walletStablecoin.
  ///
  /// In en, this message translates to:
  /// **'Stablecoin'**
  String get walletStablecoin;

  /// No description provided for @walletSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get walletSend;

  /// No description provided for @walletAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get walletAdd;

  /// No description provided for @walletConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get walletConvert;

  /// No description provided for @walletTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get walletTransactions;

  /// No description provided for @walletGetAddress.
  ///
  /// In en, this message translates to:
  /// **'Get address'**
  String get walletGetAddress;

  /// No description provided for @walletLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load your wallets'**
  String get walletLoadFailed;

  /// No description provided for @walletSelectType.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get walletSelectType;

  /// No description provided for @walletMaintenanceFee.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Fee'**
  String get walletMaintenanceFee;

  /// No description provided for @walletComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get walletComingSoon;

  /// No description provided for @walletAccountCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get walletAccountCreatedTitle;

  /// No description provided for @walletVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get walletVerify;

  /// No description provided for @walletWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get walletWithdraw;

  /// No description provided for @walletAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get walletAccountNumber;

  /// No description provided for @walletAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get walletAccountType;

  /// No description provided for @walletAccountTypeChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get walletAccountTypeChecking;

  /// No description provided for @walletBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get walletBankName;

  /// No description provided for @walletBankAddress.
  ///
  /// In en, this message translates to:
  /// **'Bank address'**
  String get walletBankAddress;

  /// No description provided for @walletBankAddressValue.
  ///
  /// In en, this message translates to:
  /// **'383 Havery Road, AO 3421'**
  String get walletBankAddressValue;

  /// No description provided for @walletAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get walletAccountName;

  /// No description provided for @walletAchRouting.
  ///
  /// In en, this message translates to:
  /// **'ACH Routing'**
  String get walletAchRouting;

  /// No description provided for @walletSwiftCode.
  ///
  /// In en, this message translates to:
  /// **'SWIFT Code'**
  String get walletSwiftCode;

  /// No description provided for @walletIbanCode.
  ///
  /// In en, this message translates to:
  /// **'IBAN Code'**
  String get walletIbanCode;

  /// No description provided for @walletWalletAddress.
  ///
  /// In en, this message translates to:
  /// **'Wallet address'**
  String get walletWalletAddress;

  /// No description provided for @walletShareDetails.
  ///
  /// In en, this message translates to:
  /// **'Share details'**
  String get walletShareDetails;

  /// No description provided for @walletAccountNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Account number copied'**
  String get walletAccountNumberCopied;

  /// No description provided for @walletAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get walletAddressCopied;

  /// No description provided for @walletAddMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Money'**
  String get walletAddMoneyTitle;

  /// No description provided for @walletBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get walletBankTransfer;

  /// No description provided for @walletIHavePaid.
  ///
  /// In en, this message translates to:
  /// **'I have paid'**
  String get walletIHavePaid;

  /// No description provided for @walletKycIncompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your KYC is Incomplete'**
  String get walletKycIncompleteTitle;

  /// No description provided for @walletKycIncompleteBody.
  ///
  /// In en, this message translates to:
  /// **'In order to proceed, we need you to complete our kyc process'**
  String get walletKycIncompleteBody;

  /// No description provided for @walletSelectNetwork.
  ///
  /// In en, this message translates to:
  /// **'Select Network'**
  String get walletSelectNetwork;

  /// No description provided for @walletCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get walletCopyAddress;

  /// No description provided for @walletMinimumDeposit.
  ///
  /// In en, this message translates to:
  /// **'Minimum deposit'**
  String get walletMinimumDeposit;

  /// No description provided for @walletTransactionFee.
  ///
  /// In en, this message translates to:
  /// **'Transaction fee'**
  String get walletTransactionFee;

  /// No description provided for @walletRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get walletRate;

  /// No description provided for @walletDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get walletDuration;

  /// No description provided for @walletQuoteFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not get a rate right now'**
  String get walletQuoteFailed;

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawTitle;

  /// No description provided for @withdrawBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get withdrawBankTransfer;

  /// No description provided for @withdrawSelectAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Select bank account'**
  String get withdrawSelectAccountTitle;

  /// No description provided for @withdrawNoAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'No bank account'**
  String get withdrawNoAccountTitle;

  /// No description provided for @withdrawNoAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added a bank account'**
  String get withdrawNoAccountBody;

  /// No description provided for @withdrawAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add bank account'**
  String get withdrawAddAccount;

  /// No description provided for @withdrawAddAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your bank account'**
  String get withdrawAddAccountTitle;

  /// No description provided for @withdrawAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get withdrawAccountNumber;

  /// No description provided for @withdrawAccountNumberPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get withdrawAccountNumberPlaceholder;

  /// No description provided for @withdrawBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get withdrawBankName;

  /// No description provided for @withdrawBankPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select bank name'**
  String get withdrawBankPlaceholder;

  /// No description provided for @withdrawAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get withdrawAccountName;

  /// No description provided for @withdrawAccountNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get withdrawAccountNamePlaceholder;

  /// No description provided for @withdrawSelectBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Select bank'**
  String get withdrawSelectBankTitle;

  /// No description provided for @withdrawSearchBank.
  ///
  /// In en, this message translates to:
  /// **'Search bank'**
  String get withdrawSearchBank;

  /// No description provided for @withdrawAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get withdrawAmount;

  /// No description provided for @withdrawTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get withdrawTo;

  /// No description provided for @withdrawArrives.
  ///
  /// In en, this message translates to:
  /// **'Arrives'**
  String get withdrawArrives;

  /// No description provided for @withdrawWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawWithdraw;

  /// No description provided for @withdrawPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this withdrawal with your PIN.'**
  String get withdrawPinSubtitle;

  /// No description provided for @withdrawSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer successful!'**
  String get withdrawSuccessTitle;

  /// No description provided for @withdrawShareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Share receipt'**
  String get withdrawShareReceipt;

  /// No description provided for @withdrawProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing your withdrawal'**
  String get withdrawProcessingTitle;

  /// No description provided for @withdrawProcessingBody.
  ///
  /// In en, this message translates to:
  /// **'We are confirming your withdrawal with the bank. This can take a moment.'**
  String get withdrawProcessingBody;

  /// No description provided for @withdrawAccountsFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load your bank accounts'**
  String get withdrawAccountsFailed;

  /// No description provided for @withdrawBanksFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not load the list of banks'**
  String get withdrawBanksFailed;

  /// No description provided for @withdrawSuccessBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'You have withdrawn your money to your bank account.'**
  String get withdrawSuccessBodyPlain;

  /// No description provided for @transactionsConversionPair.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String transactionsConversionPair(String from, String to);

  /// No description provided for @transactionsConversionFallback.
  ///
  /// In en, this message translates to:
  /// **'Currency conversion'**
  String get transactionsConversionFallback;

  /// No description provided for @authForgotOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code that was sent to your {email}'**
  String authForgotOtpSubtitle(String email);

  /// No description provided for @authForgotResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String authForgotResendCountdown(int seconds);

  /// No description provided for @authSignupOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code that was sent to your {email}'**
  String authSignupOtpSubtitle(String email);

  /// No description provided for @authSignupResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String authSignupResendCountdown(int seconds);

  /// No description provided for @authLoginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back, {name}'**
  String authLoginWelcomeBack(String name);

  /// No description provided for @convertBalanceLine.
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount}'**
  String convertBalanceLine(String amount);

  /// No description provided for @convertSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'You converted {from} to {to}. The money is now in your wallet.'**
  String convertSuccessBody(String from, String to);

  /// No description provided for @commonCountryWithDial.
  ///
  /// In en, this message translates to:
  /// **'{country} ({dial})'**
  String commonCountryWithDial(String country, String dial);

  /// No description provided for @deviceLastSeen.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, minutes{Last seen {count} min ago} hours{Last seen {count} h ago} days{Last seen {count} d ago} other{Active now}}'**
  String deviceLastSeen(String unit, int count);

  /// No description provided for @guardIntegrityBanner.
  ///
  /// In en, this message translates to:
  /// **'{level, select, suspicious{This device looks unusual. Some features may be limited.} compromised{This device is rooted or jailbroken, which puts your money at risk.} tampered{This copy of Zolan has been modified. Install it again from the official store.} other{}}'**
  String guardIntegrityBanner(String level);

  /// No description provided for @kybUploadProof.
  ///
  /// In en, this message translates to:
  /// **'Upload {type}'**
  String kybUploadProof(String type);

  /// No description provided for @kybOwnerSummary.
  ///
  /// In en, this message translates to:
  /// **'{role, select, director{{percent}% · Director} other{{percent}%}}'**
  String kybOwnerSummary(String percent, String role);

  /// No description provided for @lockOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in faster with {method}?'**
  String lockOfferTitle(String method);

  /// No description provided for @lockOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Use {method} instead of typing your passcode next time you log in.'**
  String lockOfferBody(String method);

  /// No description provided for @lockLogInWith.
  ///
  /// In en, this message translates to:
  /// **'Log in with {method}'**
  String lockLogInWith(String method);

  /// No description provided for @lockUnlockWith.
  ///
  /// In en, this message translates to:
  /// **'Unlock with {method}'**
  String lockUnlockWith(String method);

  /// No description provided for @paymentFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'{field, select, country{Recipient country} currency{Currency} recipientType{Recipient type} paymentType{Payment type} routingNumber{Routing number} ifsc{IFSC} bankCode{Bank code} iban{Iban} bankName{Bank name} accountType{Account type} accountNumber{Account number} accountName{Account name} firstName{First name} lastName{Last name} recipientName{Recipient name} address{Recipient address} city{Recipient city} state{Recipient state} zip{Recipient zip code} phone{Phone number} network{Network} walletId{Alipay ID (Phone number or email linked to Alipay)} other{Wallet address}}'**
  String paymentFieldLabel(String field);

  /// No description provided for @paymentFieldPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'{field, select, country{Select recipient country} currency{Select currency} paymentType{Select payment type} recipientType{{kind, select, euro{Select recipient type} ghana{Select recipient type} other{Recipient type}}} bankName{{kind, select, ghana{Select bank} other{Select bank name}}} accountType{{kind, select, unitedStates{Account type} other{Select account type}}} network{Select network} other{{label}}}'**
  String paymentFieldPlaceholder(String field, String kind, String label);

  /// No description provided for @paymentSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'{field, select, country{Recipient country} accountType{Account Type} state{Recipient state} other{{label}}}'**
  String paymentSheetTitle(String field, String label);

  /// No description provided for @paymentGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'{group, select, popular{Popular Currency} stablecoin{Stablecoin} global{Global} asia{Asia} other{Africa}}'**
  String paymentGroupTitle(String group);

  /// No description provided for @paymentBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance:{amount}'**
  String paymentBalance(String amount);

  /// No description provided for @paymentRecipientGets.
  ///
  /// In en, this message translates to:
  /// **'{name} gets'**
  String paymentRecipientGets(String name);

  /// No description provided for @paymentSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, bank{Your money has been sent successfully to the recipient\'s bank account.} alipay{Your funds are on their way to the recipient\'s Alipay account.} wechat{Your funds are on their way to the recipient\'s WeChat account.} other{Your funds are on their way to the recipient\'s Crypto wallet account.}}'**
  String paymentSuccessBody(String channel);

  /// No description provided for @paymentSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, alipay{Your funds are on their way to the recipient\'s Alipay account.} wechat{Your funds are on their way to the recipient\'s WeChat account.} bank{Your funds are on their way to the recipient\'s Bank transfer account.} other{Your funds are on their way to the recipient\'s Crypto wallet account.}}'**
  String paymentSubmittedBody(String channel);

  /// No description provided for @paymentChannelLabel.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, bank{Bank transfer} alipay{Alipay} wechat{WeChat Pay} other{Crypto wallet}}'**
  String paymentChannelLabel(String channel);

  /// No description provided for @paymentChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, bank{Bank Account} alipay{Alipay} wechat{WeChat} other{Crypto wallet}}'**
  String paymentChannelTitle(String channel);

  /// No description provided for @paymentChannelBody.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, bank{Send money directly to your recipient\'s bank account.} alipay{Send funds to your Alipay using an Alipay ID or QR Code.} wechat{Send funds to your WeChat using an ID(username) or a QR Code.} other{}}'**
  String paymentChannelBody(String channel);

  /// No description provided for @paymentIdLabel.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, wechat{WeChat ID (@username)} other{Alipay ID (Phone number or email linked to Alipay)}}'**
  String paymentIdLabel(String channel);

  /// No description provided for @paymentIdPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, wechat{WeChat ID} other{Alipay ID}}'**
  String paymentIdPlaceholder(String channel);

  /// No description provided for @paymentReviewIdLabel.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, wechat{WeChat ID} other{Alipay ID}}'**
  String paymentReviewIdLabel(String channel);

  /// No description provided for @paymentReviewMethod.
  ///
  /// In en, this message translates to:
  /// **'{channel, select, wechat{WeChat} alipay{Alipay} bank{Bank transfer} other{Crypto wallet}}'**
  String paymentReviewMethod(String channel);

  /// No description provided for @paymentSafetyNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, firstPayment{First payment} beneficiaryCoolingOff{New recipient} newDeviceCoolingOff{New device} limitExceeded{Limit reached} unusualActivity{Unusual activity} other{Please note}}'**
  String paymentSafetyNoticeTitle(String kind);

  /// No description provided for @ratesWaitlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Payouts to {country} are coming soon'**
  String ratesWaitlistTitle(String country);

  /// No description provided for @ratesWaitlistBody.
  ///
  /// In en, this message translates to:
  /// **'Join the waitlist and we\'ll tell you the day {code} payouts go live. Telling us what you\'d send helps us open it sooner.'**
  String ratesWaitlistBody(String code);

  /// No description provided for @ratesPair.
  ///
  /// In en, this message translates to:
  /// **'{pay}/{receive}'**
  String ratesPair(String pay, String receive);

  /// No description provided for @ratesRateLine.
  ///
  /// In en, this message translates to:
  /// **'{receiveSymbol}1 = {paySymbol}{rate}'**
  String ratesRateLine(String receiveSymbol, String paySymbol, String rate);

  /// No description provided for @referralHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends & earn up to {maxReward}'**
  String referralHeroTitle(String maxReward);

  /// No description provided for @referralShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join me on Zolan and send money across Africa, Asia and the world. Use my code {code} or sign up here: {link}'**
  String referralShareMessage(String code, String link);

  /// No description provided for @sessionEnded.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, expired{Your session has expired. Log in again.} revoked{You were signed out because your session was ended.} otherDevice{You were signed out because your account was opened on another device.} suspended{Your account is suspended. Contact support.} pinLocked{Too many incorrect PIN attempts. You were signed out to protect your account.} deviceRevoked{This device was removed from your account. Log in again.} other{}}'**
  String sessionEnded(String reason);

  /// No description provided for @stepUpRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} seconds.'**
  String stepUpRateLimited(int seconds);

  /// No description provided for @transactionsStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'{status, select, pending{Pending} success{Successful} other{Failed}}'**
  String transactionsStatusLabel(String status);

  /// No description provided for @transactionsToRecipient.
  ///
  /// In en, this message translates to:
  /// **'To {counterparty}'**
  String transactionsToRecipient(String counterparty);

  /// No description provided for @walletBalanceOf.
  ///
  /// In en, this message translates to:
  /// **'{currency} Balance'**
  String walletBalanceOf(String currency);

  /// No description provided for @walletRequestAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Request {currency} account'**
  String walletRequestAccountButton(String currency);

  /// No description provided for @walletRequestWalletButton.
  ///
  /// In en, this message translates to:
  /// **'Get {currency} Wallet'**
  String walletRequestWalletButton(String currency);

  /// No description provided for @walletMaintenanceFeeValue.
  ///
  /// In en, this message translates to:
  /// **'{fee} monthly'**
  String walletMaintenanceFeeValue(String fee);

  /// No description provided for @walletFeeRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{min}%-{max}%'**
  String walletFeeRangeValue(String min, String max);

  /// No description provided for @walletRequestAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Request for {currency} account'**
  String walletRequestAccountTitle(String currency);

  /// No description provided for @walletRequestAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Get paid in {currency} directly to a dedicated {currency} bank account.'**
  String walletRequestAccountBody(String currency);

  /// No description provided for @walletRequestWalletBody.
  ///
  /// In en, this message translates to:
  /// **'Open a {currency} wallet to start receiving {currency}'**
  String walletRequestWalletBody(String currency);

  /// No description provided for @walletAccountCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Your {currency} bank account has been created. You can now view your account details to receive money'**
  String walletAccountCreatedBody(String currency);

  /// No description provided for @walletAddressCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Your address is ready. View your account details to receive {currency}.'**
  String walletAddressCreatedBody(String currency);

  /// No description provided for @walletAccountDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'{currency} Account details'**
  String walletAccountDetailsTitle(String currency);

  /// No description provided for @walletCopied.
  ///
  /// In en, this message translates to:
  /// **'{label} copied'**
  String walletCopied(String label);

  /// No description provided for @walletShareMessage.
  ///
  /// In en, this message translates to:
  /// **'{currency} account details\n{details}'**
  String walletShareMessage(String currency, String details);

  /// No description provided for @walletFeeValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String walletFeeValue(int percent);

  /// No description provided for @walletDurationValue.
  ///
  /// In en, this message translates to:
  /// **'<{seconds} seconds'**
  String walletDurationValue(int seconds);

  /// No description provided for @walletAddAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {currency}'**
  String walletAddAddressTitle(String currency);

  /// No description provided for @walletRateValue.
  ///
  /// In en, this message translates to:
  /// **'1 {currency} = {value}'**
  String walletRateValue(String currency, String value);

  /// No description provided for @withdrawArrivesValue.
  ///
  /// In en, this message translates to:
  /// **'In {minDays}-{maxDays} business days'**
  String withdrawArrivesValue(int minDays, int maxDays);

  /// No description provided for @withdrawNameNote.
  ///
  /// In en, this message translates to:
  /// **'Only add account with the full name {fullName} any other account will be flagged.'**
  String withdrawNameNote(String fullName);

  /// No description provided for @withdrawSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'You have withdrawn {amount} to your {bank} account ending {lastDigits}.'**
  String withdrawSuccessBody(String amount, String bank, String lastDigits);

  /// No description provided for @debugLabel.
  ///
  /// In en, this message translates to:
  /// **'{value, select, ok{OK} expireNext{Expire next} revokeNext{Revoke next} suspendNext{Suspend next} clean{Clean} suspicious{Suspicious} compromised{Compromised} tampered{Tampered} approve{Approve} reject{Reject} fail{Fail} timeoutAfterCommit{Timeout after commit} rateLimited{Rate limited} limitExceeded{Limit exceeded} stepUpRequired{Step-up required} match{Match} mismatch{Mismatch} unresolved{Unresolved} available{Available} unavailable{Unavailable} changed{Changed} send{Send} convert{Convert} addMoney{Add money} createAccount{Create account} addBeneficiary{Add beneficiary} exportStatement{Export statement} withdrawCrypto{Withdraw crypto} kycTierRequired{KYC tier required} channelDisabled{Channel disabled} deviceRestricted{Device restricted} upgradeRequired{Upgrade required} other{{value}}}'**
  String debugLabel(String value);

  /// No description provided for @accountRelationshipSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get accountRelationshipSpouse;

  /// No description provided for @accountRelationshipParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get accountRelationshipParent;

  /// No description provided for @accountRelationshipChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get accountRelationshipChild;

  /// No description provided for @accountRelationshipSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get accountRelationshipSibling;

  /// No description provided for @accountRelationshipRelative.
  ///
  /// In en, this message translates to:
  /// **'Relative'**
  String get accountRelationshipRelative;

  /// No description provided for @accountRelationshipFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get accountRelationshipFriend;

  /// No description provided for @accountRelationshipOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountRelationshipOther;
}

class _ZlStringsDelegate extends LocalizationsDelegate<ZlStrings> {
  const _ZlStringsDelegate();

  @override
  Future<ZlStrings> load(Locale locale) {
    return SynchronousFuture<ZlStrings>(lookupZlStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_ZlStringsDelegate old) => false;
}

ZlStrings lookupZlStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ZlStringsEn();
  }

  throw FlutterError(
    'ZlStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
