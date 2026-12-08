import 'dart:math';

import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_crypto_networks.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet.dart';

class MockAccountDetailsBuilder {
  MockAccountDetailsBuilder(this._accounts);

  final MockAccountStore _accounts;
  final Random _random = Random();

  AccountDetails build(Currency currency, CryptoNetwork? requested) {
    final holder = _accounts.user.fullName;
    final reference = 'ZLN-${_accounts.user.username.toUpperCase()}';
    if (currency.isStablecoin) {
      final network = requested ?? MockCryptoNetworks.deposit.first;
      return AccountDetails(
        accountName: 'Zolan ${currency.code} Wallet',
        walletAddress: addressOn(currency, network),
        network: network,
      );
    }
    // TODO(api): GAPS S15, GBP and EUR have no endpoint, the details below are invented
    switch (currency) {
      case MockCurrencies.gbp:
        return AccountDetails(
          accountName: holder,
          bankName: 'ClearBank Ltd',
          accountNumber: _digits(8),
          routingNumber: '04-00-75',
          swiftCode: 'CLRBGB22',
          reference: reference,
        );
      case MockCurrencies.eur:
        return AccountDetails(
          accountName: holder,
          bankName: 'Zolan EU Partner Bank',
          accountNumber: 'LT${_digits(2)}3250${_digits(12)}',
          swiftCode: 'LHVBLT22',
          reference: reference,
        );
      default:
        return AccountDetails(
          accountName: 'Zolan / $holder',
          bankName: 'Wema Bank',
          accountNumber: _digits(10),
          reference: reference,
        );
    }
  }

  String addressOn(Currency currency, CryptoNetwork network) {
    final seeded = Random(Object.hash(currency.code, network.id, _accounts.user.username));
    return switch (network.id) {
      'solana' => _base58(seeded, 44),
      'sui' => '0x${_hex(seeded, 64)}',
      _ => '0x${_hex(seeded, 40)}',
    };
  }

  String _base58(Random source, int length) {
    const alphabet = '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';
    return List<String>.generate(length, (_) => alphabet[source.nextInt(alphabet.length)]).join();
  }

  String _digits(int length) {
    return List<int>.generate(length, (_) => _random.nextInt(10)).join();
  }

  String _hex(Random source, int length) {
    const alphabet = '0123456789abcdef';
    return List<String>.generate(length, (_) => alphabet[source.nextInt(16)]).join();
  }
}
