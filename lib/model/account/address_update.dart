import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/user_profile.dart';

class AddressUpdate {
  const AddressUpdate({required this.profile, this.kyc});

  final UserProfile profile;
  final KycState? kyc;

  bool get reopensAddressReview => kyc != null;
}
