import 'package:flutter/material.dart';

/// 页面样式：保留枚举以兼容旧持久化值；新版界面只使用原生圆角纸卡。
enum AppLayoutStyle {
  native(id: 'native', label: '原生', description: '纯色纸面，卡片不透明、圆角，不带分割线'),
  ledger(id: 'ledger', label: '单行簿', description: '账簿栏格，卡片透明、方角，分行交给栏格与留白');

  const AppLayoutStyle({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;

  static AppLayoutStyle fromId(String? id) {
    for (final style in values) {
      if (style.id == id) return style;
    }
    return AppLayoutStyle.native;
  }
}

/// 六套主题配色。每套按 70 / 22 / 8 组织：
/// 70% 背景主色、22% 结构辅色、8% 点睛强调色。
/// 页面底色、卡片底、正文与次要文字、涨跌色、品类油墨都随预设变化。
enum AppThemePreset {
  indigo(
    id: 'indigo',
    label: '靛青',
    description: '冷静克制的靛蓝，默认之选',
    seed: Color(0xFF3D4EF0),
    cardRadius: 20,
    controlRadius: 12,
    headerRadius: 24,
  ),
  celadon(
    id: 'celadon',
    label: '青瓷',
    description: '青绿纸面与深青强调，像雨后的书房',
    seed: Color(0xFF0E6B74),
    cardRadius: 24,
    controlRadius: 12,
    headerRadius: 24,
  ),
  gilt(
    id: 'gilt',
    label: '鎏金',
    description: '暖棕纸面与古铜强调，像一本旧账簿',
    seed: Color(0xFF7D5A12),
    cardRadius: 20,
    controlRadius: 12,
    headerRadius: 24,
  ),
  sky(
    id: 'sky',
    label: '晴空',
    description: '清透天蓝纸面与深海蓝强调',
    seed: Color(0xFF0A6A99),
    cardRadius: 20,
    controlRadius: 12,
    headerRadius: 24,
  ),
  mint(
    id: 'mint',
    label: '薄荷',
    description: '薄荷绿纸面与深绿强调，像刚洗过的玻璃杯',
    seed: Color(0xFF146B4C),
    cardRadius: 24,
    controlRadius: 12,
    headerRadius: 24,
  ),
  sunset(
    id: 'sunset',
    label: '落日',
    description: '蜜桃纸面与海水蓝强调，像傍晚的航行日志',
    seed: Color(0xFF0B5E85),
    cardRadius: 20,
    controlRadius: 12,
    headerRadius: 24,
  );

  const AppThemePreset({
    required this.id,
    required this.label,
    required this.description,
    required this.seed,
    required this.cardRadius,
    required this.controlRadius,
    required this.headerRadius,
  });

  final String id;
  final String label;
  final String description;
  final Color seed;
  final double cardRadius;
  final double controlRadius;
  final double headerRadius;

  /// 主题世界名：换主题时连同底纹与抬头小景一起换。
  String get worldName => switch (this) {
    AppThemePreset.indigo => '染缸涟漪',
    AppThemePreset.celadon => '冰裂釉',
    AppThemePreset.gilt => '金箔方孔',
    AppThemePreset.sky => '云上晴光',
    AppThemePreset.mint => '叶影与露',
    AppThemePreset.sunset => '海平线',
  };

  /// 抬头大数字的字距：主题只在这里做局部微调。
  double get displayTracking => switch (this) {
    AppThemePreset.indigo => -2.4,
    AppThemePreset.celadon => -1.4,
    AppThemePreset.gilt => -0.9,
    AppThemePreset.sky => -1.8,
    AppThemePreset.mint => -1.3,
    AppThemePreset.sunset => -2.0,
  };

  /// 页面底纹在纸面上的浓度：只铺页面，不铺进卡片。
  double textureOpacity(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (this) {
      AppThemePreset.indigo => dark ? 0.055 : 0.075,
      AppThemePreset.celadon => dark ? 0.06 : 0.085,
      AppThemePreset.gilt => dark ? 0.08 : 0.11,
      AppThemePreset.sky => dark ? 0.06 : 0.08,
      AppThemePreset.mint => dark ? 0.06 : 0.09,
      AppThemePreset.sunset => dark ? 0.06 : 0.09,
    };
  }

  ThemeLook lookFor(Brightness brightness) => switch (this) {
    AppThemePreset.indigo =>
      brightness == Brightness.dark ? _indigoDark : _indigoLight,
    AppThemePreset.celadon =>
      brightness == Brightness.dark ? _celadonDark : _celadonLight,
    AppThemePreset.gilt =>
      brightness == Brightness.dark ? _giltDark : _giltLight,
    AppThemePreset.sky => brightness == Brightness.dark ? _skyDark : _skyLight,
    AppThemePreset.mint =>
      brightness == Brightness.dark ? _mintDark : _mintLight,
    AppThemePreset.sunset =>
      brightness == Brightness.dark ? _sunsetDark : _sunsetLight,
  };

  static AppThemePreset fromId(String? id) {
    for (final preset in values) {
      if (preset.id == id) return preset;
    }
    return AppThemePreset.indigo;
  }
}

/// 一套主题在某个明暗模式下的全部颜色决策。
///
/// 配色按 70 / 22 / 8 组织：[background] 是 70% 背景主色；
/// [surface]、[navBar]、[surfaceContainerHighest]、[border]、[outline]
/// 是 22% 结构辅色；[primary]（连同 [primaryContainer]）是 8% 点睛强调色。
/// 正文墨、涨跌色、品类油墨承载语义，不计入三档预算。
///
/// [hero] 仅保留给旧测试与兼容代码；新版头部不再使用大色块。
/// [primary] 是交互强调色，在深色模式下会提亮，保证文字与图标可读。
/// [gain] / [loss] 是这套纸张上的涨跌红绿。
/// [categoryColors] 是这套预设的品类油墨。
class ThemeLook {
  const ThemeLook({
    required this.hero,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.surface,
    required this.background,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.border,
    required this.outline,
    required this.surfaceContainerHighest,
    required this.navBar,
    required this.gain,
    required this.loss,
    required this.categoryColors,
    required this.categoryPalette,
  });

  final Color hero;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color tertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color surface;
  final Color background;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color border;
  final Color outline;
  final Color surfaceContainerHighest;
  final Color navBar;
  final Color gain;
  final Color loss;
  final Map<String, Color> categoryColors;
  final List<Color> categoryPalette;

  /// 主题切换时逐色插值，让换肤是渐变而不是跳变。
  static ThemeLook lerp(ThemeLook a, ThemeLook b, double t) {
    Color mix(Color x, Color y) => Color.lerp(x, y, t) ?? y;
    return ThemeLook(
      hero: mix(a.hero, b.hero),
      primary: mix(a.primary, b.primary),
      onPrimary: mix(a.onPrimary, b.onPrimary),
      primaryContainer: mix(a.primaryContainer, b.primaryContainer),
      onPrimaryContainer: mix(a.onPrimaryContainer, b.onPrimaryContainer),
      tertiary: mix(a.tertiary, b.tertiary),
      tertiaryContainer: mix(a.tertiaryContainer, b.tertiaryContainer),
      onTertiaryContainer: mix(a.onTertiaryContainer, b.onTertiaryContainer),
      surface: mix(a.surface, b.surface),
      background: mix(a.background, b.background),
      onSurface: mix(a.onSurface, b.onSurface),
      onSurfaceVariant: mix(a.onSurfaceVariant, b.onSurfaceVariant),
      border: mix(a.border, b.border),
      outline: mix(a.outline, b.outline),
      surfaceContainerHighest: mix(
        a.surfaceContainerHighest,
        b.surfaceContainerHighest,
      ),
      navBar: mix(a.navBar, b.navBar),
      gain: mix(a.gain, b.gain),
      loss: mix(a.loss, b.loss),
      categoryColors: {
        for (final key in a.categoryColors.keys)
          key: mix(
            a.categoryColors[key]!,
            b.categoryColors[key] ?? a.categoryColors[key]!,
          ),
      },
      categoryPalette: [
        for (var i = 0; i < a.categoryPalette.length; i++)
          mix(
            a.categoryPalette[i],
            i < b.categoryPalette.length
                ? b.categoryPalette[i]
                : a.categoryPalette[i],
          ),
      ],
    );
  }
}

/// 把主题色交给需要它的组件（品类图标、涨跌文字）。
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.look,
    required this.preset,
    required this.style,
  });

  final ThemeLook look;
  final AppThemePreset preset;
  final AppLayoutStyle style;

  Color get hero => look.hero;

  @override
  AppPalette copyWith({
    ThemeLook? look,
    AppThemePreset? preset,
    AppLayoutStyle? style,
  }) {
    return AppPalette(
      look: look ?? this.look,
      preset: preset ?? this.preset,
      style: style ?? this.style,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      look: ThemeLook.lerp(look, other.look, t),
      preset: t < 0.5 ? preset : other.preset,
      style: t < 0.5 ? style : other.style,
    );
  }
}

/// 靛青：冷蓝纸面、靛蓝强调。
const _indigoLight = ThemeLook(
  hero: Color(0xFF3D4EF0),
  primary: Color(0xFF3D4EF0),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFE4E8FF),
  onPrimaryContainer: Color(0xFF121522),
  tertiary: Color(0xFF6C63F2),
  tertiaryContainer: Color(0xFFE8E4FF),
  onTertiaryContainer: Color(0xFF2E2470),
  surface: Color(0xFFF4F6FD),
  background: Color(0xFFE5EAFB),
  onSurface: Color(0xFF121522),
  onSurfaceVariant: Color(0xFF555D72),
  border: Color(0xFFC8D2F6),
  outline: Color(0xFFB8C0D8),
  surfaceContainerHighest: Color(0xFFE8EAF1),
  navBar: Color(0xFFF4F6FD),
  gain: Color(0xFFAF2E36),
  loss: Color(0xFF0C6F3B),
  categoryColors: {
    'cash': Color(0xFF3E96EA),
    'bond': Color(0xFF54B1A6),
    'fund': Color(0xFFEB881F),
    'stock': Color(0xFFE26272),
    'etf': Color(0xFFB298F9),
    'gold': Color(0xFFC3B351),
    'custom': Color(0xFFA55D96),
    'liability': Color(0xFF7B8395),
  },
  categoryPalette: [
    Color(0xFF3E96EA),
    Color(0xFF54B1A6),
    Color(0xFFEB881F),
    Color(0xFFE26272),
    Color(0xFFB298F9),
    Color(0xFFC3B351),
    Color(0xFFA55D96),
    Color(0xFF7B8395),
  ],
);

const _indigoDark = ThemeLook(
  hero: Color(0xFF3D4EF0),
  primary: Color(0xFFA9B3FF),
  onPrimary: Color(0xFF10152F),
  primaryContainer: Color(0xFF1E2440),
  onPrimaryContainer: Color(0xFFECEEF8),
  tertiary: Color(0xFF6D66E8),
  tertiaryContainer: Color(0xFF2B2552),
  onTertiaryContainer: Color(0xFFDCD6FF),
  surface: Color(0xFF141725),
  background: Color(0xFF090B15),
  onSurface: Color(0xFFECEEF8),
  onSurfaceVariant: Color(0xFFA3A9BE),
  border: Color(0xFF23263A),
  outline: Color(0xFF4A5268),
  surfaceContainerHighest: Color(0xFF202331),
  navBar: Color(0xFF141725),
  gain: Color(0xFFFF6B7A),
  loss: Color(0xFF3DD68C),
  categoryColors: {
    'cash': Color(0xFF52A9FF),
    'bond': Color(0xFF68C4B9),
    'fund': Color(0xFFFE9C41),
    'stock': Color(0xFFF77584),
    'etf': Color(0xFFC3AFFF),
    'gold': Color(0xFFD6C665),
    'custom': Color(0xFFB86FA9),
    'liability': Color(0xFF8D95A8),
  },
  categoryPalette: [
    Color(0xFF52A9FF),
    Color(0xFF68C4B9),
    Color(0xFFFE9C41),
    Color(0xFFF77584),
    Color(0xFFC3AFFF),
    Color(0xFFD6C665),
    Color(0xFFB86FA9),
    Color(0xFF8D95A8),
  ],
);

/// 青瓷：青绿纸面、深青强调。
const _celadonLight = ThemeLook(
  hero: Color(0xFF0E6B74),
  primary: Color(0xFF0E6B74),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD8EEEC),
  onPrimaryContainer: Color(0xFF0F1F1B),
  tertiary: Color(0xFFA5732B),
  tertiaryContainer: Color(0xFFEFE1C6),
  onTertiaryContainer: Color(0xFF49340E),
  surface: Color(0xFFF0F8F5),
  background: Color(0xFFDBEEE8),
  onSurface: Color(0xFF0F1F1B),
  onSurfaceVariant: Color(0xFF3F5A54),
  border: Color(0xFFCCE9DE),
  outline: Color(0xFFA8C4BD),
  surfaceContainerHighest: Color(0xFFE4ECE9),
  navBar: Color(0xFFF0F8F5),
  gain: Color(0xFFAD313D),
  loss: Color(0xFF096D4D),
  categoryColors: {
    'cash': Color(0xFF0B8BD1),
    'bond': Color(0xFF4EA18E),
    'fund': Color(0xFFDC762C),
    'stock': Color(0xFFCB5573),
    'etf': Color(0xFF978EE9),
    'gold': Color(0xFFBB9F45),
    'custom': Color(0xFF8E528E),
    'liability': Color(0xFF6B7585),
  },
  categoryPalette: [
    Color(0xFF0B8BD1),
    Color(0xFF4EA18E),
    Color(0xFFDC762C),
    Color(0xFFCB5573),
    Color(0xFF978EE9),
    Color(0xFFBB9F45),
    Color(0xFF8E528E),
    Color(0xFF6B7585),
  ],
);

const _celadonDark = ThemeLook(
  hero: Color(0xFF0E6B74),
  primary: Color(0xFF8FD3D8),
  onPrimary: Color(0xFF06272B),
  primaryContainer: Color(0xFF123638),
  onPrimaryContainer: Color(0xFFE3F0EC),
  tertiary: Color(0xFFA5793A),
  tertiaryContainer: Color(0xFF392D17),
  onTertiaryContainer: Color(0xFFECD5AB),
  surface: Color(0xFF101F1C),
  background: Color(0xFF06110E),
  onSurface: Color(0xFFE3F0EC),
  onSurfaceVariant: Color(0xFF9CB2AC),
  border: Color(0xFF1C302E),
  outline: Color(0xFF3F5B55),
  surfaceContainerHighest: Color(0xFF1C2A27),
  navBar: Color(0xFF101F1C),
  gain: Color(0xFFFF6F79),
  loss: Color(0xFF45D6A6),
  categoryColors: {
    'cash': Color(0xFF2E9EE5),
    'bond': Color(0xFF62B3A1),
    'fund': Color(0xFFF08842),
    'stock': Color(0xFFE06885),
    'etf': Color(0xFFA9A0FD),
    'gold': Color(0xFFCEB259),
    'custom': Color(0xFFA164A0),
    'liability': Color(0xFF7C8797),
  },
  categoryPalette: [
    Color(0xFF2E9EE5),
    Color(0xFF62B3A1),
    Color(0xFFF08842),
    Color(0xFFE06885),
    Color(0xFFA9A0FD),
    Color(0xFFCEB259),
    Color(0xFFA164A0),
    Color(0xFF7C8797),
  ],
);

/// 鎏金：暖棕纸面、古铜强调。
const _giltLight = ThemeLook(
  hero: Color(0xFF7D5A12),
  primary: Color(0xFF7D5A12),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFF1E2C2),
  onPrimaryContainer: Color(0xFF221A0E),
  tertiary: Color(0xFF9C4A2C),
  tertiaryContainer: Color(0xFFF1D9CC),
  onTertiaryContainer: Color(0xFF49200F),
  surface: Color(0xFFF9F3E8),
  background: Color(0xFFF1E3C9),
  onSurface: Color(0xFF221A0E),
  onSurfaceVariant: Color(0xFF5A4C33),
  border: Color(0xFFEFDEBF),
  outline: Color(0xFFC4B08C),
  surfaceContainerHighest: Color(0xFFEDE7DC),
  navBar: Color(0xFFF9F3E8),
  gain: Color(0xFFA73421),
  loss: Color(0xFF4C6427),
  categoryColors: {
    'cash': Color(0xFF4684EC),
    'bond': Color(0xFF2FA7A7),
    'fund': Color(0xFFD2870B),
    'stock': Color(0xFFDF4F4C),
    'etf': Color(0xFFB784EE),
    'gold': Color(0xFFACAD39),
    'custom': Color(0xFFA54B82),
    'liability': Color(0xFF73778C),
  },
  categoryPalette: [
    Color(0xFF4684EC),
    Color(0xFF2FA7A7),
    Color(0xFFD2870B),
    Color(0xFFDF4F4C),
    Color(0xFFB784EE),
    Color(0xFFACAD39),
    Color(0xFFA54B82),
    Color(0xFF73778C),
  ],
);

const _giltDark = ThemeLook(
  hero: Color(0xFF7D5A12),
  primary: Color(0xFFE4C071),
  onPrimary: Color(0xFF2E2107),
  primaryContainer: Color(0xFF33291A),
  onPrimaryContainer: Color(0xFFF2E7D5),
  tertiary: Color(0xFFB5693F),
  tertiaryContainer: Color(0xFF3A2415),
  onTertiaryContainer: Color(0xFFF0D3BE),
  surface: Color(0xFF1E190D),
  background: Color(0xFF0F0C06),
  onSurface: Color(0xFFF2E7D5),
  onSurfaceVariant: Color(0xFFB9A88B),
  border: Color(0xFF312917),
  outline: Color(0xFF5A4830),
  surfaceContainerHighest: Color(0xFF2A2418),
  navBar: Color(0xFF1E190D),
  gain: Color(0xFFFF8A66),
  loss: Color(0xFFA8C46B),
  categoryColors: {
    'cash': Color(0xFF5B97FE),
    'bond': Color(0xFF48BABA),
    'fund': Color(0xFFEB9707),
    'stock': Color(0xFFF5635E),
    'etf': Color(0xFFC999FE),
    'gold': Color(0xFFBFC14F),
    'custom': Color(0xFFB95D94),
    'liability': Color(0xFF85899F),
  },
  categoryPalette: [
    Color(0xFF5B97FE),
    Color(0xFF48BABA),
    Color(0xFFEB9707),
    Color(0xFFF5635E),
    Color(0xFFC999FE),
    Color(0xFFBFC14F),
    Color(0xFFB95D94),
    Color(0xFF85899F),
  ],
);

/// 晴空：天蓝纸面、深海蓝强调。
const _skyLight = ThemeLook(
  hero: Color(0xFF0A6A99),
  primary: Color(0xFF0A6A99),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD6EDF9),
  onPrimaryContainer: Color(0xFF10232C),
  tertiary: Color(0xFF8A6A10),
  tertiaryContainer: Color(0xFFF6E65B),
  onTertiaryContainer: Color(0xFF3D3400),
  surface: Color(0xFFEDF7FD),
  background: Color(0xFFD3ECFB),
  onSurface: Color(0xFF10232C),
  onSurfaceVariant: Color(0xFF4B6470),
  border: Color(0xFFBEE3F9),
  outline: Color(0xFFA8C9DD),
  surfaceContainerHighest: Color(0xFFE1EBF2),
  navBar: Color(0xFFEDF7FD),
  gain: Color(0xFFB02A38),
  loss: Color(0xFF086D44),
  categoryColors: {
    'cash': Color(0xFF599AFD),
    'bond': Color(0xFF3FBDBB),
    'fund': Color(0xFFEF9716),
    'stock': Color(0xFFFB5F60),
    'etf': Color(0xFFC79EFD),
    'gold': Color(0xFFC4C144),
    'custom': Color(0xFFBC5C99),
    'liability': Color(0xFF858BA2),
  },
  categoryPalette: [
    Color(0xFF599AFD),
    Color(0xFF3FBDBB),
    Color(0xFFEF9716),
    Color(0xFFFB5F60),
    Color(0xFFC79EFD),
    Color(0xFFC4C144),
    Color(0xFFBC5C99),
    Color(0xFF858BA2),
  ],
);

const _skyDark = ThemeLook(
  hero: Color(0xFF0A6A99),
  primary: Color(0xFF7FC8F0),
  onPrimary: Color(0xFF062430),
  primaryContainer: Color(0xFF123A4A),
  onPrimaryContainer: Color(0xFFE7F1F6),
  tertiary: Color(0xFFA38B23),
  tertiaryContainer: Color(0xFF3A3412),
  onTertiaryContainer: Color(0xFFF0E9A8),
  surface: Color(0xFF0E1F29),
  background: Color(0xFF06121A),
  onSurface: Color(0xFFE7F1F6),
  onSurfaceVariant: Color(0xFF9DB1BC),
  border: Color(0xFF192F3C),
  outline: Color(0xFF3D5B6E),
  surfaceContainerHighest: Color(0xFF1A2B34),
  navBar: Color(0xFF0E1F29),
  gain: Color(0xFFFF6B7A),
  loss: Color(0xFF3DD68C),
  categoryColors: {
    'cash': Color(0xFF7AAFFF),
    'bond': Color(0xFF57D1CE),
    'fund': Color(0xFFFEAD4B),
    'stock': Color(0xFFFF8480),
    'etf': Color(0xFFD5B8FF),
    'gold': Color(0xFFD7D55A),
    'custom': Color(0xFFD06EAC),
    'liability': Color(0xFF979DB4),
  },
  categoryPalette: [
    Color(0xFF7AAFFF),
    Color(0xFF57D1CE),
    Color(0xFFFEAD4B),
    Color(0xFFFF8480),
    Color(0xFFD5B8FF),
    Color(0xFFD7D55A),
    Color(0xFFD06EAC),
    Color(0xFF979DB4),
  ],
);

/// 薄荷：薄荷绿纸面、深绿强调。
const _mintLight = ThemeLook(
  hero: Color(0xFF146B4C),
  primary: Color(0xFF146B4C),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD8EFE3),
  onPrimaryContainer: Color(0xFF15241D),
  tertiary: Color(0xFF6F7A1E),
  tertiaryContainer: Color(0xFFD8ED68),
  onTertiaryContainer: Color(0xFF2F3400),
  surface: Color(0xFFEFF9F2),
  background: Color(0xFFD9F0E1),
  onSurface: Color(0xFF15241D),
  onSurfaceVariant: Color(0xFF4A6055),
  border: Color(0xFFC9ECD4),
  outline: Color(0xFFA9C9B6),
  surfaceContainerHighest: Color(0xFFE3EDE6),
  navBar: Color(0xFFEFF9F2),
  gain: Color(0xFFAE303F),
  loss: Color(0xFF0A6E47),
  categoryColors: {
    'cash': Color(0xFF0A98CD),
    'bond': Color(0xFF51AD8B),
    'fund': Color(0xFFF77035),
    'stock': Color(0xFFDC538D),
    'etf': Color(0xFF8F9BFD),
    'gold': Color(0xFFD5A233),
    'custom': Color(0xFF9458A8),
    'liability': Color(0xFF6E7F90),
  },
  categoryPalette: [
    Color(0xFF0A98CD),
    Color(0xFF51AD8B),
    Color(0xFFF77035),
    Color(0xFFDC538D),
    Color(0xFF8F9BFD),
    Color(0xFFD5A233),
    Color(0xFF9458A8),
    Color(0xFF6E7F90),
  ],
);

const _mintDark = ThemeLook(
  hero: Color(0xFF146B4C),
  primary: Color(0xFF8ADCB7),
  onPrimary: Color(0xFF06281B),
  primaryContainer: Color(0xFF123A2B),
  onPrimaryContainer: Color(0xFFE4F1E9),
  tertiary: Color(0xFFA3A02A),
  tertiaryContainer: Color(0xFF333B12),
  onTertiaryContainer: Color(0xFFE8F2A8),
  surface: Color(0xFF0F2118),
  background: Color(0xFF06130C),
  onSurface: Color(0xFFE4F1E9),
  onSurfaceVariant: Color(0xFF9DB2A6),
  border: Color(0xFF1B3327),
  outline: Color(0xFF3A5648),
  surfaceContainerHighest: Color(0xFF1B2C23),
  navBar: Color(0xFF0F2118),
  gain: Color(0xFFFF6F79),
  loss: Color(0xFF45D6A6),
  categoryColors: {
    'cash': Color(0xFF0BACE7),
    'bond': Color(0xFF64C09E),
    'fund': Color(0xFFFF8D60),
    'stock': Color(0xFFF266A0),
    'etf': Color(0xFFA6B1FD),
    'gold': Color(0xFFE9B54A),
    'custom': Color(0xFFA76ABB),
    'liability': Color(0xFF8091A3),
  },
  categoryPalette: [
    Color(0xFF0BACE7),
    Color(0xFF64C09E),
    Color(0xFFFF8D60),
    Color(0xFFF266A0),
    Color(0xFFA6B1FD),
    Color(0xFFE9B54A),
    Color(0xFFA76ABB),
    Color(0xFF8091A3),
  ],
);

/// 落日：蜜桃纸面、海水蓝强调。
const _sunsetLight = ThemeLook(
  hero: Color(0xFF0B5E85),
  primary: Color(0xFF0B5E85),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD9EDF7),
  onPrimaryContainer: Color(0xFF271A11),
  tertiary: Color(0xFFA84A16),
  tertiaryContainer: Color(0xFFFF8A3C),
  onTertiaryContainer: Color(0xFF3D1400),
  surface: Color(0xFFFDF1E6),
  background: Color(0xFFFBDEC4),
  onSurface: Color(0xFF271A11),
  onSurfaceVariant: Color(0xFF644E3D),
  border: Color(0xFFFAD7B6),
  outline: Color(0xFFD0B49A),
  surfaceContainerHighest: Color(0xFFF1E5DA),
  navBar: Color(0xFFFDF1E6),
  gain: Color(0xFFA82E1F),
  loss: Color(0xFF486423),
  categoryColors: {
    'cash': Color(0xFF3075E2),
    'bond': Color(0xFF0D9A99),
    'fund': Color(0xFFC07A0E),
    'stock': Color(0xFFD33A3E),
    'etf': Color(0xFFA975E3),
    'gold': Color(0xFFA09F15),
    'custom': Color(0xFF983B77),
    'liability': Color(0xFF666A80),
  },
  categoryPalette: [
    Color(0xFF3075E2),
    Color(0xFF0D9A99),
    Color(0xFFC07A0E),
    Color(0xFFD33A3E),
    Color(0xFFA975E3),
    Color(0xFFA09F15),
    Color(0xFF983B77),
    Color(0xFF666A80),
  ],
);

const _sunsetDark = ThemeLook(
  hero: Color(0xFF0B5E85),
  primary: Color(0xFFF2A36B),
  onPrimary: Color(0xFF2A1405),
  primaryContainer: Color(0xFF3A2415),
  onPrimaryContainer: Color(0xFFF5E8DE),
  tertiary: Color(0xFFD27830),
  tertiaryContainer: Color(0xFF3D2415),
  onTertiaryContainer: Color(0xFFF5D2B5),
  surface: Color(0xFF26130D),
  background: Color(0xFF170806),
  onSurface: Color(0xFFF5E8DE),
  onSurfaceVariant: Color(0xFFBBA795),
  border: Color(0xFF3A2116),
  outline: Color(0xFF6B4A3A),
  surfaceContainerHighest: Color(0xFF311F18),
  navBar: Color(0xFF26130D),
  gain: Color(0xFFFF7A66),
  loss: Color(0xFFA8C46B),
  categoryColors: {
    'cash': Color(0xFF4388F7),
    'bond': Color(0xFF2AADAC),
    'fund': Color(0xFFD98A10),
    'stock': Color(0xFFE94F50),
    'etf': Color(0xFFBC87F8),
    'gold': Color(0xFFB2B233),
    'custom': Color(0xFFAC4D88),
    'liability': Color(0xFF777C92),
  },
  categoryPalette: [
    Color(0xFF4388F7),
    Color(0xFF2AADAC),
    Color(0xFFD98A10),
    Color(0xFFE94F50),
    Color(0xFFBC87F8),
    Color(0xFFB2B233),
    Color(0xFFAC4D88),
    Color(0xFF777C92),
  ],
);
