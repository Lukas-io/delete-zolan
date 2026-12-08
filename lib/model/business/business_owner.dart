import 'package:zolan/model/business/business_document.dart';

class BusinessOwner {
  const BusinessOwner({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneDialCode,
    required this.phone,
    required this.dateOfBirth,
    required this.genderId,
    required this.residentialAddress,
    required this.ownershipPercent,
    required this.idDocumentTypeId,
    required this.isDirector,
    required this.isPoliticallyExposed,
    this.idDocument,
  });

  final String id;
  final String fullName;
  final String email;
  final String phoneDialCode;
  final String phone;
  final DateTime dateOfBirth;
  final String genderId;
  final String residentialAddress;
  final double ownershipPercent;
  final String idDocumentTypeId;
  final bool isDirector;
  final bool isPoliticallyExposed;
  final BusinessDocument? idDocument;

  BusinessOwner copyWith({String? id}) {
    return BusinessOwner(
      id: id ?? this.id,
      fullName: fullName,
      email: email,
      phoneDialCode: phoneDialCode,
      phone: phone,
      dateOfBirth: dateOfBirth,
      genderId: genderId,
      residentialAddress: residentialAddress,
      ownershipPercent: ownershipPercent,
      idDocumentTypeId: idDocumentTypeId,
      isDirector: isDirector,
      isPoliticallyExposed: isPoliticallyExposed,
      idDocument: idDocument,
    );
  }
}
