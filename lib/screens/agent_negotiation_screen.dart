import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/status_badge.dart';

/// 다중 Agent 협상 화면 (FR-UI-003).
///
/// 명세서의 핵심 차별점입니다:
/// - 협상 진행 상태, 라운드 수, 합의 후보, 참여자별 응답 요약 표시
/// - 원본 일정 상세는 노출하지 않음 (NFR-SEC-003)
/// - 사용자 검수 후 확정 (자동 확정 금지)
class AgentNegotiationScreen extends StatefulWidget {
  final String sessionTitle;
  final List<String> participants;

  const AgentNegotiationScreen({
    super.key,
    required this.sessionTitle,
    required this.participants,
  });

  @override
  State<AgentNegotiationScreen> createState() =>
      _AgentNegotiationScreenState();
}

class _AgentNegotiationScreenState extends State<AgentNegotiationScreen> {
  // 협상 세션 상태 (Agent_Negotiation_Sessions.Status)
  _NegotiationStatus _status = _NegotiationStatus.running;
  int _currentRound = 1;
  final int _maxRounds = 5;

  // 라운드 메시지 (Agent_Negotiation_Messages)
  final List<_RoundEvent> _events = [];

  // 합의 후보
  _AgreedCandidate? _agreedCandidate;

  @override
  void initState() {
    super.initState();
    _simulateNegotiation();
  }

  /// 데모용 협상 시뮬레이션.
  /// 실제로는 백엔드 WebSocket이나 polling으로 라운드 진행 상황을 받아옴.
  void _simulateNegotiation() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _events.add(_RoundEvent(
        round: 1,
        type: _EventType.systemInfo,
        title: '협상 세션이 시작됐어요',
        description: '${widget.participants.length + 1}명의 Agent가 일정 조율을 시작해요',
      ));
    });

    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _events.add(_RoundEvent(
        round: 1,
        type: _EventType.contextSummary,
        title: '각 참여자의 조건을 정리했어요',
        description: '가능 시간, 선호 시간대, 불가 시간을 요약했어요',
        participants: widget.participants,
      ));
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _events.add(_RoundEvent(
        round: 1,
        type: _EventType.propose,
        title: '후보 시간 제안',
        description: '12월 15일 (금) 오후 7:00 ~ 9:00',
      ));
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _currentRound = 2;
      _events.add(_RoundEvent(
        round: 2,
        type: _EventType.counter,
        title: '${widget.participants.first} Agent의 역제안',
        description: '금요일 저녁은 어렵고, 토요일 저녁 시간대를 선호한다고 응답했어요',
      ));
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _currentRound = 3;
      _events.add(_RoundEvent(
        round: 3,
        type: _EventType.propose,
        title: '새로운 후보 제안',
        description: '12월 16일 (토) 오후 6:30 ~ 8:30',
      ));
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _events.add(_RoundEvent(
        round: 3,
        type: _EventType.accept,
        title: '모든 참여자 수락',
        description: '합의 후보가 도출되었습니다. 검수 화면에서 확인하세요',
      ));
      _status = _NegotiationStatus.needsReview;
      _agreedCandidate = _AgreedCandidate(
        date: '12월 16일 (토)',
        time: '오후 6:30 ~ 8:30',
        confidence: 0.92,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Agent 협상'),
        actions: [
          IconButton(
            onPressed: _showCancelDialog,
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusBanner(),
          Expanded(child: _buildTimeline()),
          if (_status == _NegotiationStatus.needsReview && _agreedCandidate != null)
            _buildReviewBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        gradient: _status == _NegotiationStatus.failed
            ? const LinearGradient(
                colors: [Color(0xFFEF5350), Color(0xFFFF7043)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : AppTheme.aiGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AgentAvatar(size: 44, useGradient: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.sessionTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _statusText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadge(),
            ],
          ),
          const SizedBox(height: 16),

          // 라운드 진행도
          Row(
            children: [
              const Icon(Icons.swap_horiz,
                  color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                '라운드 $_currentRound / $_maxRounds',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _currentRound / _maxRounds,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 참여자 아바타들
          Row(
            children: [
              const Text(
                '참여자',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(width: 10),
              ...['나', ...widget.participants].map((name) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        UserAvatar(name: name, size: 32),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: AppTheme.success,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    switch (_status) {
      case _NegotiationStatus.running:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 6),
              Text(
                '진행 중',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      case _NegotiationStatus.needsReview:
        return const StatusBadge(
          label: '검수 필요',
          type: BadgeType.success,
          icon: Icons.check_circle_outline,
          small: false,
        );
      case _NegotiationStatus.failed:
        return const StatusBadge(
          label: '실패',
          type: BadgeType.danger,
          icon: Icons.error_outline,
          small: false,
        );
    }
  }

  String get _statusText {
    switch (_status) {
      case _NegotiationStatus.running:
        return 'Agent들이 합의 가능한 시간을 찾고 있어요';
      case _NegotiationStatus.needsReview:
        return '합의 후보가 도출되었습니다';
      case _NegotiationStatus.failed:
        return '협상에 실패했어요. 대안을 확인해주세요';
    }
  }

  Widget _buildTimeline() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _events.length,
      itemBuilder: (context, index) {
        final e = _events[index];
        final isLast = index == _events.length - 1;
        return _buildTimelineItem(e, isLast);
      },
    );
  }

  Widget _buildTimelineItem(_RoundEvent event, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 좌측 타임라인
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _eventColor(event.type),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color:
                          _eventColor(event.type).withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(_eventIcon(event.type),
                    color: Colors.white, size: 16),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppTheme.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // 우측 내용
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusLg - 2),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _eventColor(event.type)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Round ${event.round}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _eventColor(event.type),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            event.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                        height: 1.5,
                      ),
                    ),
                    if (event.participants != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: event.participants!
                            .map((p) => Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.surface,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '@$p',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textMedium,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _eventColor(_EventType type) {
    switch (type) {
      case _EventType.systemInfo:
        return AppTheme.textGray;
      case _EventType.contextSummary:
        return AppTheme.running;
      case _EventType.propose:
        return AppTheme.primary;
      case _EventType.counter:
        return AppTheme.pending;
      case _EventType.accept:
        return AppTheme.success;
      case _EventType.reject:
        return AppTheme.danger;
    }
  }

  IconData _eventIcon(_EventType type) {
    switch (type) {
      case _EventType.systemInfo:
        return Icons.info_outline;
      case _EventType.contextSummary:
        return Icons.summarize_outlined;
      case _EventType.propose:
        return Icons.lightbulb_outline;
      case _EventType.counter:
        return Icons.swap_horiz;
      case _EventType.accept:
        return Icons.check;
      case _EventType.reject:
        return Icons.close;
    }
  }

  Widget _buildReviewBottomSheet() {
    final c = _agreedCandidate!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, color: AppTheme.success, size: 12),
                      SizedBox(width: 4),
                      Text(
                        '합의 도달',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '신뢰도 ${(c.confidence * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textGray,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.aiGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg - 2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event,
                      color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.date,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          c.time,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: '일정으로 확정하기',
              icon: Icons.check_circle_outline,
              onPressed: _handleConfirm,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TextButton(
                onPressed: () {
                  // 재협상 또는 거절
                },
                child: const Text(
                  '다시 협상하기',
                  style: TextStyle(
                    color: AppTheme.textMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleConfirm() {
    // TODO: POST /api/agent-negotiations/{id}/approve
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
              const Text('일정이 확정되었습니다', style: AppTheme.h3),
              const SizedBox(height: 8),
              const Text(
                '모든 참여자에게 확정 알림이 전송돼요',
                style: TextStyle(fontSize: 13, color: AppTheme.textGray),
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

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        title: const Text('협상 취소'),
        content: const Text('진행 중인 Agent 협상을 취소하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('계속 진행',
                style: TextStyle(color: AppTheme.textGray)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('취소', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

// ─── 내부 모델 ─────────────────────────────────
enum _NegotiationStatus { running, needsReview, failed }

enum _EventType {
  systemInfo,
  contextSummary,
  propose,
  counter,
  accept,
  reject,
}

class _RoundEvent {
  final int round;
  final _EventType type;
  final String title;
  final String description;
  final List<String>? participants;

  _RoundEvent({
    required this.round,
    required this.type,
    required this.title,
    required this.description,
    this.participants,
  });
}

class _AgreedCandidate {
  final String date;
  final String time;
  final double confidence;

  _AgreedCandidate({
    required this.date,
    required this.time,
    required this.confidence,
  });
}
