import 'package:flutter/material.dart';

/// Actify 앱의 색상, 그라데이션, 타이포그래피, 컴포넌트 스타일을 정의합니다.
///
/// 모든 화면에서 색상을 사용할 때는 반드시 이 클래스의 상수를 참조하세요.
/// 예) `const Color(0xFF4F7FFF)` (X)  →  `AppTheme.primary` (O)
class AppTheme {
  // ─── Primary 컬러 ───────────────────────────────
  static const Color primary = Color(0xFF4F7FFF);
  static const Color primaryDark = Color(0xFF3D63D9);
  static const Color primaryLight = Color(0xFFE8EEFF);
  static const Color accent = Color(0xFF8B7FFF); // 보라 포인트 (AI/Agent 강조용)

  // ─── 그라데이션 ─────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4F7FFF), Color(0xFF8B7FFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient aiGradient = LinearGradient(
    colors: [Color(0xFF6B8FFF), Color(0xFFA084FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── 배경/표면 ──────────────────────────────────
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F6FA);
  static const Color surfaceAlt = Color(0xFFFAFBFD);

  // ─── 텍스트 ────────────────────────────────────
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textMedium = Color(0xFF5C5C6E);
  static const Color textGray = Color(0xFF9E9E9E);
  static const Color textLight = Color(0xFFBDBDBD);

  // ─── 보더/디바이더 ──────────────────────────────
  static const Color border = Color(0xFFE8E8E8);
  static const Color borderLight = Color(0xFFF0F0F4);

  // ─── 상태 컬러 (명세서의 다양한 Status 표현용) ─────
  /// 일정 확정, Agent 합의 성공 등 긍정 상태
  static const Color success = Color(0xFF26C67A);
  static const Color successBg = Color(0xFFE6F8EE);

  /// 검수 대기, 협상 진행 중 등 진행 중 상태
  static const Color pending = Color(0xFFFFA726);
  static const Color pendingBg = Color(0xFFFFF4E0);

  /// 협상 진행, 실시간 활동 표시 등
  static const Color running = Color(0xFF42A5F5);
  static const Color runningBg = Color(0xFFE3F2FD);

  /// 거절, 실패, 충돌 등
  static const Color danger = Color(0xFFEF5350);
  static const Color dangerBg = Color(0xFFFFEBEE);

  /// 취소, 만료, 비활성 상태
  static const Color inactive = Color(0xFF9E9E9E);
  static const Color inactiveBg = Color(0xFFF0F0F0);

  // ─── 일정 카테고리 컬러 ─────────────────────────
  static const List<Color> categoryColors = [
    Color(0xFF4F7FFF), // 파랑
    Color(0xFF26C6DA), // 청록
    Color(0xFF66BB6A), // 초록
    Color(0xFFFFA726), // 주황
    Color(0xFFEF5350), // 빨강
    Color(0xFFAB47BC), // 보라
    Color(0xFFEC407A), // 핑크
  ];

  // ─── 그림자 ────────────────────────────────────
  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get shadowLg => [
        BoxShadow(
          color: primary.withValues(alpha: 0.15),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  // ─── 텍스트 스타일 ───────────────────────────────
  static const TextStyle h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: textDark,
    height: 1.3,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: textDark,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: textDark,
    height: 1.3,
  );

  static const TextStyle title = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textDark,
    height: 1.4,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: textDark,
    height: 1.5,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: textGray,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textDark,
  );

  // ─── 라운드 반지름 ──────────────────────────────
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;

  // ─── ThemeData ─────────────────────────────────
  static ThemeData get theme => ThemeData(
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          surface: background,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: IconThemeData(color: textDark),
          titleTextStyle: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusMd),
            ),
            minimumSize: const Size(double.infinity, 52),
            elevation: 0,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: primary,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          hintStyle: const TextStyle(color: textGray),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        dividerTheme: const DividerThemeData(
          color: border,
          thickness: 1,
          space: 1,
        ),
      );
}
