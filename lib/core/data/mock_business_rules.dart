import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/business_owner.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/model/business/team_member.dart';

abstract final class MockBusinessRules {
  static final RegExp _registrationNumber = RegExp(r'^[A-Za-z0-9\-]{6,}$');
  static final RegExp _website = RegExp(r'^(https?://)?[^\s.]+\.[^\s]{2,}$');
  static final RegExp _postalCode = RegExp(r'^[A-Za-z0-9 \-]{3,10}$');

  // TODO(api): GAPS BZ50 field error shape and rules for the Business forms
  static ZlApiException invalid(String message, Map<String, String> fields) {
    return ZlApiException(
      message,
      code: ZlErrorCode.validation,
      statusCode: 400,
      fieldErrors: [for (final entry in fields.entries) ZlFieldError(field: entry.key, message: entry.value)],
    );
  }

  static Map<String, String> profile(BusinessProfile value) => {
    if (!_registrationNumber.hasMatch(value.registrationNumber.trim()))
      'registrationNumber': MockMessages.registrationNumberInvalid,
    if (!ZlEmail.isValid(value.email.trim())) 'email': MockMessages.businessEmailInvalid,
    if (!_isPhone(value.phone)) 'phone': MockMessages.phoneInvalid,
    if (value.website.trim().isNotEmpty && !_website.hasMatch(value.website.trim()))
      'website': MockMessages.websiteInvalid,
  };

  static Map<String, String> address(BusinessAddress value) => {
    if (!_postalCode.hasMatch(value.postalCode.trim())) 'postalCode': MockMessages.postalCodeInvalid,
  };

  static Map<String, String> owner(BusinessOwner value, OwnerRules rules) => {
    if (value.fullName.trim().split(RegExp(r'\s+')).length < 2) 'fullName': MockMessages.fullNameInvalid,
    if (!ZlEmail.isValid(value.email.trim())) 'email': MockMessages.emailInvalid,
    if (!_isPhone(value.phone)) 'phone': MockMessages.phoneInvalid,
    if (value.ownershipPercent < rules.minOwnershipPercent || value.ownershipPercent > rules.maxOwnershipPercent)
      'ownership': MockMessages.ownershipRange(rules.minOwnershipPercent, rules.maxOwnershipPercent),
  };

  static Map<String, String> teamMember(TeamMember value) => {
    if (value.firstName.trim().isEmpty) 'firstName': MockMessages.firstNameRequired,
    if (value.lastName.trim().isEmpty) 'lastName': MockMessages.lastNameRequired,
    if (!ZlEmail.isValid(value.email.trim())) 'email': MockMessages.emailInvalid,
    if (!_isPhone(value.phone)) 'phone': MockMessages.phoneInvalid,
  };

  static bool _isPhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '').length;
    return digits >= 7 && digits <= 11;
  }
}
