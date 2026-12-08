import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_owner.dart';

class OwnerDraft {
  const OwnerDraft({
    this.id,
    this.fullName = '',
    this.email = '',
    this.phoneDialCode = '+234',
    this.phone = '',
    this.dateOfBirth,
    this.genderId,
    this.residentialAddress = '',
    this.ownership = '',
    this.idDocumentTypeId,
    this.idDocument,
    this.isDirector,
    this.isPoliticallyExposed,
  });

  factory OwnerDraft.from(BusinessOwner owner) {
    return OwnerDraft(
      id: owner.id,
      fullName: owner.fullName,
      email: owner.email,
      phoneDialCode: owner.phoneDialCode,
      phone: owner.phone,
      dateOfBirth: owner.dateOfBirth,
      genderId: owner.genderId,
      residentialAddress: owner.residentialAddress,
      ownership: _formatPercent(owner.ownershipPercent),
      idDocumentTypeId: owner.idDocumentTypeId,
      idDocument: owner.idDocument,
      isDirector: owner.isDirector,
      isPoliticallyExposed: owner.isPoliticallyExposed,
    );
  }

  final String? id;
  final String fullName;
  final String email;
  final String phoneDialCode;
  final String phone;
  final DateTime? dateOfBirth;
  final String? genderId;
  final String residentialAddress;
  final String ownership;
  final String? idDocumentTypeId;
  final BusinessDocument? idDocument;
  final bool? isDirector;
  final bool? isPoliticallyExposed;

  bool get isEditing => id != null;

  bool get isPristine =>
      fullName.isEmpty &&
      email.isEmpty &&
      phone.isEmpty &&
      dateOfBirth == null &&
      genderId == null &&
      residentialAddress.isEmpty &&
      ownership.isEmpty &&
      idDocumentTypeId == null &&
      idDocument == null &&
      isDirector == null &&
      isPoliticallyExposed == null;

  bool get isComplete =>
      fullName.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      phone.trim().isNotEmpty &&
      dateOfBirth != null &&
      genderId != null &&
      residentialAddress.trim().isNotEmpty &&
      double.tryParse(ownership.trim()) != null &&
      idDocumentTypeId != null &&
      idDocument != null &&
      isDirector != null &&
      isPoliticallyExposed != null;

  BusinessOwner toOwner() {
    return BusinessOwner(
      id: id ?? '',
      fullName: fullName.trim(),
      email: email.trim(),
      phoneDialCode: phoneDialCode,
      phone: phone.trim(),
      dateOfBirth: dateOfBirth!,
      genderId: genderId!,
      residentialAddress: residentialAddress.trim(),
      ownershipPercent: double.parse(ownership.trim()),
      idDocumentTypeId: idDocumentTypeId!,
      isDirector: isDirector!,
      isPoliticallyExposed: isPoliticallyExposed!,
      idDocument: idDocument,
    );
  }

  OwnerDraft copyWith({
    String? fullName,
    String? email,
    String? phoneDialCode,
    String? phone,
    DateTime? dateOfBirth,
    String? genderId,
    String? residentialAddress,
    String? ownership,
    String? idDocumentTypeId,
    BusinessDocument? idDocument,
    bool clearIdDocument = false,
    bool? isDirector,
    bool? isPoliticallyExposed,
  }) {
    return OwnerDraft(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneDialCode: phoneDialCode ?? this.phoneDialCode,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      genderId: genderId ?? this.genderId,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      ownership: ownership ?? this.ownership,
      idDocumentTypeId: idDocumentTypeId ?? this.idDocumentTypeId,
      idDocument: clearIdDocument ? null : idDocument ?? this.idDocument,
      isDirector: isDirector ?? this.isDirector,
      isPoliticallyExposed: isPoliticallyExposed ?? this.isPoliticallyExposed,
    );
  }

  static String _formatPercent(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();
}
