import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:goshopping/config/subscription_sales_config.dart';
import 'package:goshopping/services/purchase_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePurchasePlatform fakePlatform;
  late TestPurchaseService service;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
    fakePlatform = FakePurchasePlatform();
    InAppPurchasePlatform.instance = fakePlatform;
    service = TestPurchaseService();
  });

  tearDown(() async {
    service.dispose();
    await fakePlatform.close();
    debugDefaultTargetPlatformOverride = null;
  });

  test('initializeを並行実行しても購入ストリームを一度だけ購読する', () async {
    await Future.wait([service.initialize(), service.initialize()]);

    expect(fakePlatform.purchaseStreamReadCount, 1);
  });

  test('権限保存後に購入をcompleteする', () async {
    await service.initialize();
    final completed = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.purchased,
    );
    final purchase = createPurchase(PurchaseStatus.purchased)
      ..pendingCompletePurchase = true;

    fakePlatform.emit([purchase]);
    await completed;

    expect(service.verifyCallCount, 1);
    expect(fakePlatform.completedProductIds, ['goshopping_premium_monthly']);
  });

  test('Functionsでacknowledge済みの場合はクライアントでcompleteしない', () async {
    service.storeAcknowledged = true;
    await service.initialize();
    final completed = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.purchased,
    );
    final purchase = createPurchase(PurchaseStatus.purchased)
      ..pendingCompletePurchase = true;

    fakePlatform.emit([purchase]);
    await completed;

    expect(service.verifyCallCount, 1);
    expect(fakePlatform.completedProductIds, isEmpty);
  });

  test('権限保存に失敗した購入はcompleteしない', () async {
    service.failVerification = true;
    await service.initialize();
    final failed = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.error,
    );
    final purchase = createPurchase(PurchaseStatus.purchased)
      ..pendingCompletePurchase = true;

    fakePlatform.emit([purchase]);
    await failed;

    expect(fakePlatform.completedProductIds, isEmpty);
  });

  test('pendingとcanceledは権限保存もcompleteもしない', () async {
    await service.initialize();

    final pendingState = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.pending,
    );
    fakePlatform.emit([createPurchase(PurchaseStatus.pending)]);
    await pendingState;

    final canceledState = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.canceled,
    );
    fakePlatform.emit([createPurchase(PurchaseStatus.canceled)]);
    await canceledState;

    expect(service.verifyCallCount, 0);
    expect(fakePlatform.completedProductIds, isEmpty);
  });

  test('未対応SKUは権限保存もcompleteもしない', () async {
    await service.initialize();
    final failed = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.error,
    );
    final purchase = createPurchase(
      PurchaseStatus.purchased,
      productId: 'unknown_product',
    )..pendingCompletePurchase = true;

    fakePlatform.emit([purchase]);
    await failed;

    expect(service.verifyCallCount, 0);
    expect(fakePlatform.completedProductIds, isEmpty);
  });

  test('早期ダウンロード特典の復元はサーバー検証して特典として反映する', () async {
    service.storeAcknowledged = true;
    await service.initialize();
    final restored = service.statusStream.firstWhere(
      (state) => state.status == PurchaseFlowStatus.restored,
    );

    fakePlatform.emit([
      createPurchase(
        PurchaseStatus.restored,
        productId: 'goshopping_onetime_1000',
      ),
    ]);
    final state = await restored;

    expect(service.verifyCallCount, 1);
    expect(state.message, contains('早期ダウンロード特典'));
  });

  test('復元対象がない場合は処理中状態を解除する', () async {
    await service.initialize();

    await service.restorePurchases();

    expect(service.currentState.status, PurchaseFlowStatus.idle);
    expect(service.currentState.message, contains('購入履歴を確認しました'));
  });

  test('購入フローを開始できない場合は既存の購入履歴を復元する', () async {
    fakePlatform.buyNonConsumableResult = false;
    await service.initialize();

    await service.buyPremiumMonthly();

    expect(fakePlatform.restorePurchasesCallCount, 1);
    expect(service.currentState.status, PurchaseFlowStatus.idle);
  });

  test('プレ公開期間中は月額・年額の購入フローを開始しない', () async {
    service.salesOpen = false;
    await service.initialize();

    await service.buyPremiumMonthly();
    await service.buyPremiumYearly();

    expect(fakePlatform.buyNonConsumableCallCount, 0);
    expect(fakePlatform.restorePurchasesCallCount, 0);
    expect(service.currentState.status, PurchaseFlowStatus.idle);
    expect(service.currentState.message, contains('2027年1月'));
  });

  test('Firestoreの課金開始日が過去なら受付を開始する', () async {
    service.salesOpen = null;
    service.fetchedSalesStartDate = DateTime(2000, 1, 1);

    await service.refreshSalesStartDate();

    expect(service.salesStartDate, DateTime(2000, 1, 1));
    expect(service.isSalesDateReached, isTrue);
    expect(service.isSalesOpen, isTrue);
  });

  test('課金開始日が未来でも 1.2.0+50 からは受付を開く', () async {
    service.salesOpen = null;
    service.fetchedSalesStartDate = DateTime(2999, 4, 1);

    await service.refreshSalesStartDate();

    expect(service.isSalesDateReached, isFalse);
    expect(service.isSalesOpen, SubscriptionSalesConfig.purchasesOpen);
  });

  test('受付を閉じている間は購入をブロックし、課金開始日を案内に反映する', () async {
    service.salesOpen = false;
    service.fetchedSalesStartDate = DateTime(2999, 4, 1);
    await service.initialize();

    await service.refreshSalesStartDate();
    await service.buyPremiumMonthly();

    expect(service.isSalesOpen, isFalse);
    expect(fakePlatform.buyNonConsumableCallCount, 0);
    expect(service.currentState.message, contains('2999年4月'));
  });

  test('課金開始日が未設定または取得失敗なら既定値を維持する', () async {
    service.fetchedSalesStartDate = null;
    await service.refreshSalesStartDate();
    expect(
      service.salesStartDate,
      SubscriptionSalesConfig.defaultSalesStartDate,
    );

    service.failFetchSalesStartDate = true;
    await service.refreshSalesStartDate();
    expect(
      service.salesStartDate,
      SubscriptionSalesConfig.defaultSalesStartDate,
    );
  });

  test('プレ公開期間中も購入の復元は実行できる', () async {
    service.salesOpen = false;
    await service.initialize();

    await service.restorePurchases();

    expect(fakePlatform.restorePurchasesCallCount, 1);
  });
}

PurchaseDetails createPurchase(
  PurchaseStatus status, {
  String productId = 'goshopping_premium_monthly',
}) {
  return PurchaseDetails(
    purchaseID: 'purchase-1',
    productID: productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: 'local',
      serverVerificationData: 'server',
      source: 'test',
    ),
    transactionDate: DateTime.now().millisecondsSinceEpoch.toString(),
    status: status,
  );
}

class TestPurchaseService extends PurchaseService {
  int verifyCallCount = 0;
  bool failVerification = false;
  bool storeAcknowledged = false;
  // null の場合は課金開始日による本来の判定を使う。
  bool? salesOpen = true;
  DateTime? fetchedSalesStartDate;
  bool failFetchSalesStartDate = false;

  @override
  bool get isSalesOpen => salesOpen ?? super.isSalesOpen;

  @override
  Future<DateTime?> fetchSalesStartDate() async {
    if (failFetchSalesStartDate) {
      throw StateError('fetch failed');
    }
    return fetchedSalesStartDate;
  }

  @override
  Future<VerifiedPurchaseResult> verifyPurchaseWithServer(
    PurchaseDetails purchase,
  ) async {
    verifyCallCount++;
    if (failVerification) {
      throw StateError('verification failed');
    }
    return VerifiedPurchaseResult(storeAcknowledged: storeAcknowledged);
  }
}

class FakePurchasePlatform extends InAppPurchasePlatform {
  final StreamController<List<PurchaseDetails>> _controller =
      StreamController<List<PurchaseDetails>>.broadcast();
  final List<String> completedProductIds = [];
  int purchaseStreamReadCount = 0;
  int restorePurchasesCallCount = 0;
  bool buyNonConsumableResult = true;
  int buyNonConsumableCallCount = 0;

  void emit(List<PurchaseDetails> purchases) {
    _controller.add(purchases);
  }

  Future<void> close() => _controller.close();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream {
    purchaseStreamReadCount++;
    return _controller.stream;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    return ProductDetailsResponse(
      productDetails: [
        ProductDetails(
          id: 'goshopping_premium_monthly',
          title: 'Premium Monthly',
          description: 'Premium monthly subscription',
          price: '¥200',
          rawPrice: 200,
          currencyCode: 'JPY',
        ),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    buyNonConsumableCallCount++;
    return buyNonConsumableResult;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completedProductIds.add(purchase.productID);
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restorePurchasesCallCount++;
  }
}
