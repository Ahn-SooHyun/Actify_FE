import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

/// 일정 정보를 표시하는 공통 카드.
///
/// 홈, 캘린더, 검수 화면 등 일정이 노출되는 모든 곳에서 재사용합니다.
class ScheduleCard extends StatelessWidget {
  final String title;
  final String time;
  final String? location;
  final Color accentColor;
  final BadgeType? statusType;
  final String? statusLabel;
  final VoidCallback? onTap;
  final bool compact;

  const ScheduleCard({
    super.key,
    required this.title,
    required this.time,
    this.location,
    this.accentColor = AppTheme.primary,
    this.statusType,
    this.statusLabel,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: compact ? 8 : 12),
        padding: EdgeInsets.all(compact ? 12 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg - 2),
          border: Border.all(color: AppTheme.border),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Row(
          children: [
            // 좌측 컬러 바
            Container(
              width: 4,
              height: compact ? 36 : 44,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: compact ? 12 : 14),

            // 본문
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: compact ? 14 : 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (statusType != null && statusLabel != null) ...[
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: statusLabel!,
                          type: statusType!,
                          small: true,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 12, color: AppTheme.textGray),
                      const SizedBox(width: 4),
                      Text(
                        time,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textGray),
                      ),
                      if (location != null && location!.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        const Icon(Icons.location_on_outlined,
                            size: 12, color: AppTheme.textGray),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            location!,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textGray),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textGray),
          ],
        ),
      ),
    );
  }
}
