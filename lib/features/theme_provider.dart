import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/tokens/theme_tokens.dart';

final themeTokensProvider = StateProvider<ThemeTokens>((ref) => gerayeThemeTokens);

final availableThemesProvider = Provider<List<ThemeTokens>>((ref) {
  return availableThemes;
});
