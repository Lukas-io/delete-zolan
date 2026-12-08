import 'package:get/get.dart';
import 'package:zolan/core/config/zl_env.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/mock_bank_account_repository.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/mock_business_repository.dart';
import 'package:zolan/core/data/config_repository.dart';
import 'package:zolan/core/data/mock_config_repository.dart';
import 'package:zolan/core/data/device_repository.dart';
import 'package:zolan/core/data/mock_device_repository.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_kyb_verifier.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/payee_repository.dart';
import 'package:zolan/core/data/mock_payee_repository.dart';
import 'package:zolan/core/data/payment_catalog_repository.dart';
import 'package:zolan/core/data/mock_payment_catalog_repository.dart';
import 'package:zolan/core/data/permissions_repository.dart';
import 'package:zolan/core/data/mock_permissions_repository.dart';
import 'package:zolan/core/data/referral_repository.dart';
import 'package:zolan/core/data/mock_referral_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/mock_session_repository.dart';
import 'package:zolan/core/data/team_repository.dart';
import 'package:zolan/core/data/mock_team_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/mock_transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/mock_user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/mock_wallet_repository.dart';

abstract final class ZlData {
  static void register() {
    if (!ZlEnv.usesMocks) {
      throw StateError('No live data layer is registered yet. Build with USE_MOCKS or add the live repositories.');
    }
    final ledger = MockLedger();
    final store = MockAccountStore();
    Get.put<MockLedger>(ledger, permanent: true);
    Get.put<MockAccountStore>(store, permanent: true);
    final session = MockSessionRepository(store, ledger);
    Get.put<SessionRepository>(session, permanent: true);
    Get.put<DeviceRepository>(MockDeviceRepository(session), permanent: true);
    Get.put<UserRepository>(MockUserRepository(store, ledger), permanent: true);
    Get.put<WalletRepository>(MockWalletRepository(ledger, store, session.verifyPin), permanent: true);
    Get.put<BankAccountRepository>(
      MockBankAccountRepository(session.verifyPin, () => store.user.fullName),
      permanent: true,
    );
    Get.put<ReferralRepository>(MockReferralRepository(store), permanent: true);
    Get.put<PermissionsRepository>(MockPermissionsRepository(store), permanent: true);
    Get.put<ConfigRepository>(const MockConfigRepository(), permanent: true);
    Get.put<PayeeRepository>(const MockPayeeRepository(), permanent: true);
    Get.put<PaymentCatalogRepository>(const MockPaymentCatalogRepository(), permanent: true);
    Get.put<TransactionRepository>(MockTransactionRepository(ledger), permanent: true);
    final verifier = MockKybVerifier(store, ledger);
    Get.put<MockKybVerifier>(verifier, permanent: true);
    Get.put<BusinessRepository>(MockBusinessRepository(store, verifier), permanent: true);
    Get.put<TeamRepository>(MockTeamRepository(store), permanent: true);
  }
}
