import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 화면 내 섹션 제목.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTheme.h3),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// AI/Agent를 표시하는 아바타.
/// assets/logo.png 가 있으면 로고 이미지를, 없으면 기본 아이콘을 표시합니다.
class AgentAvatar extends StatelessWidget {
  final double size;
  final IconData icon;
  final bool useGradient;

  const AgentAvatar({
    super.key,
    this.size = 36,
    this.icon = Icons.auto_awesome,
    this.useGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/logo.png',
        fit: BoxFit.contain,
        // 로고 이미지가 없을 경우 fallback - 기존 그라데이션 아이콘
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              gradient: useGradient ? AppTheme.aiGradient : null,
              color: useGradient ? null : AppTheme.primary,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: size * 0.55,
            ),
          );
        },
      ),
    );
  }
}

/// 친구/사용자 아바타 (이니셜 표시).
class UserAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;

  const UserAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.categoryColors;
    final bgColor = color ??
        palette[name.hashCode.abs() % palette.length];
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.45,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Primary 그라데이션 버튼.
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: fullWidth ? double.infinity : null,
        height: 54,
        padding: fullWidth ? null : const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          gradient: isDisabled ? null : AppTheme.primaryGradient,
          color: isDisabled ? AppTheme.border : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd + 2),
          boxShadow: isDisabled ? null : AppTheme.shadowLg,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  color: isDisabled ? AppTheme.textGray : Colors.white,
                  size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDisabled ? AppTheme.textGray : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}