import 'package:zolan/core/copy/account_copy.dart';

enum DeleteReason {
  noLongerNeeded(AccountCopy.reasonNoLongerNeeded),
  switching(AccountCopy.reasonSwitching),
  mistake(AccountCopy.reasonMistake),
  notSatisfied(AccountCopy.reasonNotSatisfied),
  trouble(AccountCopy.reasonTrouble),
  others(AccountCopy.reasonOthers);

  const DeleteReason(this.label);

  final String label;

  bool get isOthers => this == DeleteReason.others;
}
