import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_payment_catalog.dart';
import 'package:zolan/model/payment/payment_catalog.dart';

abstract interface class PaymentCatalogRepository {
  Future<PaymentCatalog> load();
}

class MockPaymentCatalogRepository implements PaymentCatalogRepository {
  const MockPaymentCatalogRepository();

  @override
  // TODO(api): GAPS S68
  Future<PaymentCatalog> load() async {
    await MockLatency.wait(MockCall.list);
    return MockPaymentCatalog.catalog;
  }
}
