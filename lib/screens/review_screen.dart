import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/status_badge.dart';

/// 일정 검수 화면 (FR-SCH-004).
///
/// AI Agent가 생성한 일정 후보를 사용자가 확정 전에 확인/수정/취소합니다.
/// 명세서 원칙: "자동 확정 금지, 반드시 사용자 검수 필요"
class ReviewScreen extends StatefulWidget {
  final Map<String, dynamic>? draftData;

  const ReviewScreen({super.key, this.draftData});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late TextEditingController _titleController;
  late TextEditingController _locationController;
  late TextEditingController _memoController;

  DateTime _startTime = DateTime.now().add(const Duration(hours: 1));
  DateTime _endTime = DateTime.now().add(const Duration(hours: 2));
  bool _externalSync = false;
  bool _hasConflict = false; // FR-SCH-005: 충돌 탐지

  // AI 추천 근거 (FR-AI-003 - Schedule_Recommendations.rationale)
  final List<String> _rationale = [
    '평소 선호하는 오후 시간대',
    '기존 일정과 충돌 없음',
    '비슷한 약속의 평균 길이 (1시간)',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.draftData?['title'] ?? '새 일정',
    );
    _locationController = TextEditingController(
      text: widget.draftData?['location'] ?? '',
    );
    _memoController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('일정 검수'),
        actions: [
          TextButton(
            onPressed: _showCancelDialog,
            child: const Text(
              '취소',
              style: TextStyle(color: AppTheme.danger),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAiInfoBanner(),
            _buildMainCard(),
            const SizedBox(height: 12),
            _buildRationaleCard(),
            const SizedBox(height: 12),
            _buildOptionsCard(),
            const SizedBox(height: 12),
            if (_hasConflict) _buildConflictWarning(),
            const SizedBox(height: 24),
            _buildActionButtons(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildAiInfoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        gradient: AppTheme.aiGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          const AgentAvatar(size: 44, useGradient: false),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '새 일정',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '내용을 확인하고 저장해주세요',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const StatusBadge(
            label: '검수 대기',
            type: BadgeType.pending,
            icon: Icons.pending_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목
          const Text('제목', style: AppTheme.label),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(hintText: '일정 제목'),
          ),
          const SizedBox(height: 20),

          // 시간
          const Text('시간', style: AppTheme.label),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _timePickerField(
                  label: '시작',
                  time: _startTime,
                  onTap: () => _pickTime(true),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward, color: AppTheme.textGray),
              ),
              Expanded(
                child: _timePickerField(
                  label: '종료',
                  time: _endTime,
                  onTap: () => _pickTime(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 장소
          const Text('장소', style: AppTheme.label),
          const SizedBox(height: 8),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              hintText: '장소 (선택)',
              prefixIcon:
                  Icon(Icons.location_on_outlined, color: AppTheme.textGray),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRationaleCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lightbulb_outline,
                    color: AppTheme.primary, size: 16),
              ),
              const SizedBox(width: 10),
              const Text('이 시간을 추천한 이유', style: AppTheme.title),
            ],
          ),
          const SizedBox(height: 14),
          ..._rationale.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        r,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMedium,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildOptionsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          // 외부 캘
          // 린더 동기화 (FR-EXT-001)
          SwitchListTile(
            value: _externalSync,
            onChanged: (v) => setState(() => _externalSync = v),
            activeColor: AppTheme.primary,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              '외부 캘린더에 추가',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textDark,
              ),
            ),
            subtitle: const Text(
              'Google · iCloud 등에 동기화',
              style: TextStyle(fontSize: 12, color: AppTheme.textGray),
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // 메모
          Align(
            alignment: Alignment.centerLeft,
            child: const Text('메모', style: AppTheme.label),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _memoController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: '추가 메모 (선택)',
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildConflictWarning() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.dangerBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg - 2),
        border: Border.all(color: AppTheme.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppTheme.danger, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '일정 충돌이 있어요',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.danger,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '같은 시간에 다른 일정이 있어요',
                  style: TextStyle(fontSize: 12, color: AppTheme.textGray),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              // 대체 후보 제안
            },
            child: const Text('대체 시간',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          GradientButton(
            label: '일정 확정하기',
            icon: Icons.check_circle_outline,
            onPressed: _handleConfirm,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                // 재추천 요청
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('다른 시간 추천받기'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: const BorderSide(color: AppTheme.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timePickerField({
    required String label,
    required DateTime time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textGray)),
            const SizedBox(height: 4),
            Text(
              _formatTime(time),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final hour = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final period = t.hour >= 12 ? '오후' : '오전';
    final mm = t.minute.toString().padLeft(2, '0');
    return '$period $hour:$mm';
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(isStart ? _startTime : _endTime),
    );
    if (picked == null) return;
    setState(() {
      final base = isStart ? _startTime : _endTime;
      final newTime = DateTime(
        base.year,
        base.month,
        base.day,
        picked.hour,
        picked.minute,
      );
      if (isStart) {
        _startTime = newTime;
        if (_endTime.isBefore(_startTime)) {
          _endTime = _startTime.add(const Duration(hours: 1));
        }
      } else {
        _endTime = newTime;
      }
    });
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      boxShadow: AppTheme.shadowSm,
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        title: const Text('일정 검수 취소'),
        content: const Text('이 일정을 취소하시겠어요?\n작성한 내용은 저장되지 않아요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('계속 검수',
                style: TextStyle(color: AppTheme.textGray)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('취소',
                style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }

  void _handleConfirm() {
    // TODO: 백엔드 호출 (POST /api/schedule-recommendations/{id}/approve)
    // Schedule.CONFIRMED 상태로 저장
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: AppTheme.successBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle,
                    color: AppTheme.success, size: 32),
              ),
              const SizedBox(height: 16),
              const Text('일정이 확정되었어요!', style: AppTheme.h3),
              const SizedBox(height: 8),
              Text(
                _titleController.text,
                style: const TextStyle(
                    fontSize: 14, color: AppTheme.textGray),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: '확인',
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
