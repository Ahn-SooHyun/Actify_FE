import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 상태 타입
///
/// 명세서의 다양한 상태 (PROPOSED, CONFIRMED, RUNNING, FAILED 등)를
/// 시각적으로 표현하기 위한 공통 컴포넌트입니다.
enum BadgeType {
  /// 확정, 합의 완료 등 (CONFIRMED, AGREED, SUCCESS)
  success,

  /// 검수 대기, 응답 대기 등 (PENDING_REVIEW, WAITING_PARTICIPANT)
  pending,

  /// 진행 중 (RUNNING, NEGOTIATING)
  running,

  /// 거절, 실패 (FAILED, REJECTED, DECLINED)
  danger,

  /// 취소, 만료 (CANCELLED, EXPIRED)
  inactive,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;
  final IconData? icon;
  final bool small;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.icon,
    this.small = false,
  });

  Color get _fg {
    switch (type) {
      case BadgeType.success:
        return AppTheme.success;
      case BadgeType.pending:
        return AppTheme.pending;
      case BadgeType.running:
        return AppTheme.running;
      case BadgeType.danger:
        return AppTheme.danger;
      case BadgeType.inactive:
        return AppTheme.inactive;
    }
  }

  Color get _bg {
    switch (type) {
      case BadgeType.success:
        return AppTheme.successBg;
      case BadgeType.pending:
        return AppTheme.pendingBg;
      case BadgeType.running:
        return AppTheme.runningBg;
      case BadgeType.danger:
        return AppTheme.dangerBg;
      case BadgeType.inactive:
        return AppTheme.inactiveBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 10,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(small ? 6 : 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: small ? 11 : 13, color: _fg),
            SizedBox(width: small ? 3 : 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: small ? 10 : 12,
              fontWeight: FontWeight.w600,
              color: _fg,
            ),
          ),
        ],
      ),
    );
  }
}
