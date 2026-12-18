import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted theme mode notifier: Dark (vivid neon) or Light (day mode).
final ValueNotifier<ThemeMode> appThemeMode =
    ValueNotifier<ThemeMode>(ThemeMode.dark);

const String _themePrefKey = 'shamtur_theme_mode';

Future<void> loadThemePreference() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themePrefKey);
    if (saved == 'light') {
      appThemeMode.value = ThemeMode.light;
    } else if (saved == 'dark') {
      appThemeMode.value = ThemeMode.dark;
    }
  } catch (_) {}
}

Future<void> changeThemeMode(ThemeMode mode) async {
  appThemeMode.value = mode;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themePrefKey,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  } catch (_) {}
}

/// Adaptive palette providing vivid neon contrast in Night mode and crisp,
/// high-readability colors in Day mode.
class ShamturPalette {
  const ShamturPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.card,
    required this.cyan,
    required this.purple,
    required this.text,
    required this.muted,
    required this.border,
    required this.navBar,
    required this.warningBg,
    required this.warningFg,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color card;
  final Color cyan;
  final Color purple;
  final Color text;
  final Color muted;
  final Color border;
  final Color navBar;
  final Color warningBg;
  final Color warningFg;

  static const ShamturPalette dark = ShamturPalette(
    isDark: true,
    bg: Color(0xFF030816),
    surface: Color(0xFF081428),
    card: Color(0xFF0B1930),
    cyan: Color(0xFF00F0FF),
    purple: Color(0xFFB44CFF),
    text: Color(0xFFF3F8FF),
    muted: Color(0xFF9BB2CF),
    border: Color(0xFF1F4068),
    navBar: Color(0xFF061124),
    warningBg: Color(0xFF2E2212),
    warningFg: Color(0xFFFFB74D),
  );

  static const ShamturPalette light = ShamturPalette(
    isDark: false,
    bg: Color(0xFFF1F5FB),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cyan: Color(0xFF007EA7),
    purple: Color(0xFF6D28D9),
    text: Color(0xFF0B1930),
    muted: Color(0xFF4F647E),
    border: Color(0xFFCBD9EC),
    navBar: Color(0xFFFFFFFF),
    warningBg: Color(0xFFFFF4E0),
    warningFg: Color(0xFFB45309),
  );

  static ShamturPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  ThemeData toThemeData() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      canvasColor: surface,
      cardColor: card,
      dividerColor: border.withOpacity(isDark ? 0.55 : 0.7),
      colorScheme: ColorScheme.fromSeed(
        seedColor: cyan,
        brightness: brightness,
        primary: cyan,
        secondary: purple,
        surface: card,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: (isDark
              ? Typography.material2021().white
              : Typography.material2021().black)
          .apply(bodyColor: text, displayColor: text),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? bg : const Color(0xFFF6F9FE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border.withOpacity(0.8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cyan, width: 1.8),
        ),
      ),
    );
  }
}

BoxDecoration neonCardDecoration(
  ShamturPalette palette, {
  Color? accent,
  double radius = 16,
  bool strongGlow = false,
}) {
  final glowColor = accent ?? palette.cyan;
  return BoxDecoration(
    color: palette.card,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: palette.isDark
          ? glowColor.withOpacity(strongGlow ? 0.92 : 0.65)
          : glowColor.withOpacity(0.45),
      width: palette.isDark ? (strongGlow ? 1.8 : 1.3) : 1.1,
    ),
    boxShadow: [
      if (palette.isDark)
        BoxShadow(
          color: glowColor.withOpacity(strongGlow ? 0.36 : 0.18),
          blurRadius: strongGlow ? 18 : 12,
          spreadRadius: strongGlow ? 0.6 : 0,
        )
      else
        BoxShadow(
          color: const Color(0xFF0A1A2F).withOpacity(0.06),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
    ],
  );
}

/// Circular neon health ring used on diagnostic & report screens.
class NeonHealthRing extends StatelessWidget {
  const NeonHealthRing({
    super.key,
    required this.percent,
    required this.label,
    this.size = 76,
    this.accent,
  });

  final int? percent;
  final String label;
  final double size;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    final value = percent == null ? 0.0 : (percent!.clamp(0, 100) / 100.0);
    final color = accent ??
        (percent == null
            ? palette.muted
            : percent! >= 80
                ? (palette.isDark ? const Color(0xFF00F0FF) : palette.cyan)
                : percent! >= 50
                    ? Colors.orangeAccent
                    : Colors.redAccent);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: palette.isDark
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.28),
                        blurRadius: 14,
                      ),
                    ]
                  : null,
            ),
            child: CircularProgressIndicator(
              value: percent == null ? 1.0 : value,
              strokeWidth: 6.5,
              backgroundColor: palette.border.withOpacity(0.35),
              valueColor: AlwaysStoppedAnimation<Color>(
                percent == null ? palette.border : color,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                percent == null ? '—' : '$percent%',
                style: TextStyle(
                  color: palette.text,
                  fontWeight: FontWeight.w900,
                  fontSize: size * 0.24,
                ),
              ),
              if (label.isNotEmpty)
                Text(
                  label,
                  style: TextStyle(color: palette.muted, fontSize: 9),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pure localized text selector keeping AR / EN / TR completely separate.
String pickLocalized(
  BuildContext context, {
  required String ar,
  required String en,
  required String tr,
}) {
  final lang = Localizations.localeOf(context).languageCode;
  if (lang == 'ar') return ar;
  if (lang == 'tr') return tr;
  return en;
}

/// Compact header card with text-free neon asset image and localized overlay text.
class NeonBannerHeader extends StatelessWidget {
  const NeonBannerHeader({
    super.key,
    required this.assetPath,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    this.height = 148,
    this.accent,
  });

  final String assetPath;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final double height;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    final borderAccent = accent ?? palette.cyan;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: neonCardDecoration(
        palette,
        accent: borderAccent,
        radius: 18,
        strongGlow: true,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: palette.card,
                child: Center(
                  child: Icon(fallbackIcon, color: borderAccent, size: 54),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.12),
                    const Color(0xFF030816).withOpacity(0.88),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: palette.isDark ? palette.cyan : const Color(0xFF7CE8FF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Day / Night mode toggle button for AppBar.
class ThemeModeIconButton extends StatelessWidget {
  const ThemeModeIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        final isDark = mode == ThemeMode.dark;
        return IconButton(
          tooltip: pickLocalized(
            context,
            ar: isDark ? 'الوضع النهاري' : 'الوضع الليلي (نيون)',
            en: isDark ? 'Day mode' : 'Night neon mode',
            tr: isDark ? 'Gündüz modu' : 'Gece neon modu',
          ),
          icon: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            color: palette.cyan,
          ),
          onPressed: () =>
              changeThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
        );
      },
    );
  }
}
