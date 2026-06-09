import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 사용자 설정 화면 (FR-USER-003).
///
/// 시연용으로 핵심 항목만 유지하고, 백엔드 없이는 동작 의미가 없는
/// 항목들(푸시 알림 세부, 데이터 내보내기 등)은 정리했습니다.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ─── 검수 정책 (FR-SCH-004) ──────────────────
  bool _alwaysReview = true;

  // ─── Agent 자동 조율 (FR-AGENT-001) ──────────
  bool _allowAgentRequests = true;

  // ─── 외부 캘린더 연동 상태 (FR-EXT-001) ──────
  bool _googleConnected = false;
  bool _appleConnected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('설정'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildSection(
              title: '일정',
              items: [
                _switchItem(
                  icon: Icons.fact_check_outlined,
                  label: '항상 검수 화면 표시',
                  subtitle: 'AI 일정 생성 시 확인 후 저장',
                  value: _alwaysReview,
                  onChanged: (v) => setState(() => _alwaysReview = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSection(
              title: 'Agent 조율',
              items: [
                _switchItem(
                  icon: Icons.handshake_outlined,
                  label: 'Agent 조율 요청 수락',
                  subtitle: '친구의 일정 조율 요청 받기',
                  value: _allowAgentRequests,
                  onChanged: (v) => setState(() => _allowAgentRequests = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSection(
              title: '외부 캘린더',
              items: [
                _connectItem(
                  icon: Icons.calendar_month_outlined,
                  label: 'Google 캘린더',
                  connected: _googleConnected,
                  onConnect: () =>
                      setState(() => _googleConnected = !_googleConnected),
                ),
                _connectItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Apple 캘린더',
                  connected: _appleConnected,
                  onConnect: () =>
                      setState(() => _appleConnected = !_appleConnected),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> items,
  }) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...items,
        ],
      ),
    );
  }

  Widget _switchItem({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textGray,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }

  /// 외부 캘린더 연동용 — 토글 대신 버튼.
  /// 연동 전: "연동" 버튼 / 연동 후: "연동됨" 표시 + 해제 버튼.
  Widget _connectItem({
    required IconData icon,
    required String label,
    required bool connected,
    required VoidCallback onConnect,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  connected ? '연동됨' : '연동되지 않음',
                  style: TextStyle(
                    fontSize: 12,
                    color: connected ? AppTheme.success : AppTheme.textGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onConnect,
            style: OutlinedButton.styleFrom(
              foregroundColor:
                  connected ? AppTheme.textGray : AppTheme.primary,
              side: BorderSide(
                color: connected ? AppTheme.border : AppTheme.primary,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 36),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(connected ? '연동 해제' : '연동'),
          ),
        ],
      ),
    );
  }
}
