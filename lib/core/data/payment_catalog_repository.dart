import 'package:zolan/model/payment/payment_catalog.dart';

abstract interface class PaymentCatalogRepository {
  Future<PaymentCatalog> load();
}
