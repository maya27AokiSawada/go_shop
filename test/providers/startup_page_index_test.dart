import 'package:flutter_test/flutter_test.dart';
import 'package:goshopping/config/app_ui_mode_config.dart';
import 'package:goshopping/providers/page_index_provider.dart';

void main() {
  group('resolveStartupPageIndex', () {
    int resolve({
      bool isSignedIn = true,
      AppUIMode uiMode = AppUIMode.single,
      bool hasGroup = true,
    }) =>
        resolveStartupPageIndex(
          isSignedIn: isSignedIn,
          uiMode: uiMode,
          hasGroup: hasGroup,
        );

    test('サインイン済みのシングルモードはリスト画面', () {
      expect(resolve(), listPageIndex);
    });

    test('未サインインはホーム画面', () {
      expect(resolve(isSignedIn: false), homePageIndex);
    });

    test('マルチモードはホーム画面', () {
      expect(resolve(uiMode: AppUIMode.multi), homePageIndex);
    });

    test('グループ0件はホーム画面', () {
      expect(resolve(hasGroup: false), homePageIndex);
    });
  });
}
