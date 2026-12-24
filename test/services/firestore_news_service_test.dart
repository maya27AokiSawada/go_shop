import 'package:flutter_test/flutter_test.dart';
import 'package:goshopping/l10n/app_localizations.dart';
import 'package:goshopping/services/firestore_news_service.dart';

void main() {
  test('対応言語ごとに専用のニュースドキュメントを使う', () {
    final names = {
      for (final code in AppLocalizations.supportedLanguages)
        code: FirestoreNewsService.documentNameFor(code),
    };
    expect(names, {
      'ja': 'current_news',
      'en': 'current_news_eng',
      'pt': 'current_news_pt',
      'zh': 'current_news_zh',
      'zh_Hant': 'current_news_zh_Hant',
    });
  });

  test('翻訳版のない言語は英語版を使う', () {
    expect(FirestoreNewsService.documentNameFor('es'), 'current_news_eng');
  });
}
