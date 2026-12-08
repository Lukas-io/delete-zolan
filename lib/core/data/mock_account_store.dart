import 'dart:math';

import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_payment_catalog.dart';
import 'package:zolan/core/data/mock_business_catalog.dart';
import 'package:zolan/core/data/mock_config.dart';
import 'package:zolan/core/data/mock_business_store.dart';
import 'package:zolan/core/data/zl_wire.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/model/business/team_member.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/account/two_factor_setup.dart';
import 'package:zolan/model/account/user_address.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/core/data/mock_kyc.dart';

class MockAccountStore {
  MockAccountStore() {
    usePersonalPersona();
  }

  static const String businessPersonaEmail = 'finance@zolan.com';

  static bool isBusinessPersona(String email) => email.trim().toLowerCase() == businessPersonaEmail;

  void usePersonalPersona() {
    final now = DateTime.now();
    user = ZlWire.user({
      'id': 'usr_1001',
      'email': 'adaeze.okafor@example.com',
      'firstName': 'Adaeze',
      'lastName': 'Okafor',
      'username': 'adaeze_okafor',
      'emailAlias': 'adaeze.okafor@zolan.app',
      'phoneNumber': '+2348034567890',
      'country': 'NG',
      'hasOnboarded': true,
      // TODO(design): N1 emailed sign in code screen
      'emailTwoFactorEnabled': false,
      'kycTier': KycTier.none.wire,
      'kycStatus': KycStatus.notSubmitted.wire,
      'kycFlags': MockKyc.flagsFor(KycTier.none, AccountType.individual).toJson(),
      'createdAt': now.subtract(const Duration(days: 75)).toIso8601String(),
    });
    user = user.copyWith(
      address: const UserAddress(
        houseNumber: '14',
        street: 'Admiralty Way',
        city: 'Lekki',
        state: 'Lagos',
        postalCode: '106104',
      ),
    );
    beneficiaries = _seedBeneficiaries(now);
    business.reset(BusinessProfile(businessName: '', email: '', phoneDialCode: MockConfig.defaultDial));
  }

  void useBusinessPersona() {
    user = ZlWire.user({
      'id': 'usr_2001',
      'email': businessPersonaEmail,
      'firstName': 'Ebube',
      'lastName': 'Ojima',
      'username': 'zolan_inc',
      'emailAlias': 'finance@zolan.app',
      'phoneNumber': '+2348031234567',
      'country': 'NG',
      'hasOnboarded': true,
      'emailTwoFactorEnabled': false,
      'accountType': AccountType.business.wire,
      'kycTier': KycTier.none.wire,
      'kycStatus': KycStatus.notSubmitted.wire,
      'kycFlags': MockKyc.flagsFor(KycTier.none, AccountType.business).toJson(),
      'createdAt': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
    });
    beneficiaries = [];
    business.reset(
      BusinessProfile(businessName: 'Zolan.inc', email: businessPersonaEmail, phoneDialCode: MockConfig.defaultDial),
    );
    business.team.add(
      const TeamMember(
        id: 'tm_1',
        firstName: 'Ebube',
        lastName: 'Ojima',
        email: 'mebubue@gmail.com',
        phoneDialCode: '+234',
        phone: '8031234567',
        genderId: 'male',
        roleId: MockBusinessCatalog.roleOwner,
        status: TeamMemberStatus.active,
      ),
    );
  }

  final MockBusinessStore business = MockBusinessStore();
  late UserProfile user;
  late List<Beneficiary> beneficiaries;
  final Map<String, bool> notificationChannelState = {};
  String password = 'Password1!';
  String pin = '123456';
  int failedPinAttempts = 0;
  bool onboarded = false;
  bool hasSession = false;
  final Map<KycLevelKind, KycLevel> kycLevels = {
    for (final kind in KycLevelKind.values) kind: KycLevel(kind: kind, status: KycLevelStatus.notStarted),
  };
  int _beneficiarySequence = 100;
  String? _pendingTwoFactorSecret;

  static const String _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  static const int _twoFactorSecretLength = 32;

  bool get hasPendingTwoFactor => _pendingTwoFactorSecret != null;

  TwoFactorSetup beginTwoFactorSetup() {
    final random = Random.secure();
    final secret = String.fromCharCodes(
      List.generate(_twoFactorSecretLength, (_) => _base32Alphabet.codeUnitAt(random.nextInt(_base32Alphabet.length))),
    );
    _pendingTwoFactorSecret = secret;
    final account = Uri.encodeComponent(user.email);
    return TwoFactorSetup(secret: secret, otpauthUri: 'otpauth://totp/Zolan:$account?secret=$secret&issuer=Zolan');
  }

  String nextBeneficiaryId() => 'ben_${_beneficiarySequence++}';

  List<Beneficiary> _seedBeneficiaries(DateTime now) {
    DateTime ago(int days) => now.subtract(Duration(days: days));
    return [
      Beneficiary(
        id: 'ben_1',
        name: 'Chinedu Eze',
        channel: PaymentChannel.bank,
        bankName: 'GTBank',
        accountNumber: '0123456789',
        currency: MockCurrencies.ngn,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(70),
      ),
      Beneficiary(
        id: 'ben_2',
        name: 'Ngozi Adeyemi',
        channel: PaymentChannel.bank,
        bankName: 'Access Bank',
        accountNumber: '0987654321',
        currency: MockCurrencies.ngn,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(64),
      ),
      Beneficiary(
        id: 'ben_3',
        name: 'Emeka Nwosu',
        channel: PaymentChannel.bank,
        bankName: 'Zenith Bank',
        accountNumber: '2034567891',
        currency: MockCurrencies.ngn,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(58),
      ),
      Beneficiary(
        id: 'ben_4',
        name: 'Tunde Bakare',
        channel: PaymentChannel.bank,
        bankName: 'UBA',
        accountNumber: '2112345678',
        currency: MockCurrencies.ngn,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(51),
      ),
      Beneficiary(
        id: 'ben_5',
        name: 'Funke Alabi',
        channel: PaymentChannel.bank,
        bankName: 'First Bank',
        accountNumber: '3045678912',
        currency: MockCurrencies.ngn,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(44),
      ),
      Beneficiary(
        id: 'ben_6',
        name: 'Ibrahim Musa',
        channel: PaymentChannel.bank,
        bankName: 'Kuda Bank',
        accountNumber: '2011223344',
        currency: MockCurrencies.ngn,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(39),
      ),
      Beneficiary(
        id: 'ben_7',
        name: 'Li Wei',
        channel: PaymentChannel.alipay,
        alipayId: 'liwei.sz@163.com',
        currency: MockCurrencies.usd,
        payout: MockPaymentCatalog.cny,
        createdAt: ago(36),
      ),
      Beneficiary(
        id: 'ben_8',
        name: 'Wang Fang',
        channel: PaymentChannel.wechat,
        wechatId: 'wangfang_sz88',
        currency: MockCurrencies.usd,
        payout: MockPaymentCatalog.cny,
        createdAt: ago(33),
      ),
      Beneficiary(
        id: 'ben_9',
        name: 'Zhang Hua',
        channel: PaymentChannel.bank,
        bankName: 'ICBC',
        accountNumber: '6222021234567890123',
        currency: MockCurrencies.usd,
        payout: MockPaymentCatalog.cny,
        createdAt: ago(29),
      ),
      Beneficiary(
        id: 'ben_10',
        name: 'Chen Mei',
        channel: PaymentChannel.bank,
        bankName: 'Bank of China',
        accountNumber: '6013820012345678',
        currency: MockCurrencies.usd,
        payout: MockPaymentCatalog.cny,
        createdAt: ago(26),
      ),
      Beneficiary(
        id: 'ben_11',
        name: 'Shenzhen Huaqiang Electronics',
        channel: PaymentChannel.alipay,
        alipayId: 'huaqiang-sz@alipay.com',
        currency: MockCurrencies.usd,
        payout: MockPaymentCatalog.cny,
        createdAt: ago(21),
      ),
      Beneficiary(
        id: 'ben_12',
        name: 'Guangzhou Textile Co.',
        channel: PaymentChannel.bank,
        bankName: 'Bank of China',
        accountNumber: '6013829988776655',
        currency: MockCurrencies.usd,
        payout: MockPaymentCatalog.cny,
        createdAt: ago(18),
      ),
      Beneficiary(
        id: 'ben_13',
        name: 'Amara Johnson',
        channel: PaymentChannel.bank,
        bankName: 'Barclays',
        accountNumber: '20456789',
        currency: MockCurrencies.gbp,
        payout: MockPaymentCatalog.gbp,
        createdAt: ago(12),
      ),
      Beneficiary(
        id: 'ben_14',
        name: 'Oluwaseun Bello',
        channel: PaymentChannel.crypto,
        walletAddress: 'TXk3Qe9bR7vYpLm2Z4aHcN8uWd5sFj6GtB',
        network: 'Tron (TRC20)',
        currency: MockCurrencies.usdt,
        payout: MockPaymentCatalog.ngn,
        createdAt: ago(7),
      ),
    ];
  }
}
