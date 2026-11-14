import 'package:get/get.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';

abstract final class ZlData {
  static void register() {
    final ledger = MockLedger();
    final store = MockAccountStore();
    Get.put<MockLedger>(ledger, permanent: true);
    Get.put<MockAccountStore>(store, permanent: true);
    Get.put<SessionRepository>(MockSessionRepository(store), permanent: true);
    Get.put<UserRepository>(MockUserRepository(store, ledger), permanent: true);
    Get.put<WalletRepository>(MockWalletRepository(ledger), permanent: true);
    Get.put<TransactionRepository>(
      MockTransactionRepository(ledger),
      permanent: true,
    );
  }
}
