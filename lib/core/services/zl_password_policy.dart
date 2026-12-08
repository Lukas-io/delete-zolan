import 'package:get/get.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/model/auth/password_policy.dart';

class ZlPasswordPolicy {
  ZlPasswordPolicy(this._repository);

  final SessionRepository _repository;

  final Rxn<PasswordPolicy> policy = Rxn<PasswordPolicy>();

  List<PasswordRule> get rules => policy.value?.rules ?? const [];

  Future<void> load() async {
    if (policy.value != null) return;
    policy.value = await _repository.getPasswordPolicy();
  }

  bool isMet(PasswordRule rule, String password) => policy.value?.isMet(rule, password) ?? false;

  bool isSatisfiedBy(String password) => policy.value?.isSatisfiedBy(password) ?? false;
}
