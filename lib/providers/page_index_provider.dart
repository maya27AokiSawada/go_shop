// lib/providers/page_index_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_ui_mode_config.dart';

/// ホーム画面のタブ番号
const int homePageIndex = 0;

/// リスト画面のタブ番号
const int listPageIndex = 2;

/// アプリ起動時に最初に表示するタブを決める
///
/// サインイン済み・シングルモード・グループありのときだけリスト画面を開く。
/// グループ0件ではリスト画面を使えないため、ホーム画面のままにする。
int resolveStartupPageIndex({
  required bool isSignedIn,
  required AppUIMode uiMode,
  required bool hasGroup,
}) {
  final opensList = isSignedIn && uiMode == AppUIMode.single && hasGroup;
  return opensList ? listPageIndex : homePageIndex;
}

class PageIndexNotifier extends StateNotifier<int> {
  // 初期値を設定します (例: 0)。
  PageIndexNotifier() : super(0);

  // 状態を変更するためのパブリックメソッドを定義します。
  // 状態は 'state' プロパティを通じて変更します。
  void setPageIndex(int newIndex) {
    state = newIndex;
  }
}

// 🔥 FIX: autoDisposeを削除（アプリ全体で常に使用されるプロバイダーのため）
// StateNotifierProvider を使用して、アプリライフサイクル全体で保持します。
final pageIndexProvider = StateNotifierProvider<PageIndexNotifier, int>(
  (ref) {
    // StateNotifier のインスタンスを返します。
    return PageIndexNotifier();
  },
);
