import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/status_badge.dart';
import 'agent_negotiation_screen.dart';

/// 일정 조율 요청 화면 (FR-COORD-001).
///
/// 회원과 비회원에 따라 처리 방식이 분기됩니다:
/// - 회원: 다중 Agent 협상 (FR-AGENT-001)
/// - 비회원: 이메일 링크 조율 (FR-COORD-002)
class CoordinationScreen extends StatefulWidget {
  const CoordinationScreen({super.key});

  @override
  State<CoordinationScreen> createState() => _CoordinationScreenState();
}

class _CoordinationScreenState extends State<CoordinationScreen> {
  final _titleController = TextEditingController(text: '저녁 약속');
  final _messageController = TextEditingController();

  // 선택된 참여자들
  final List<_Participant> _selectedParticipants = [];

  // 후보 시간들
  final List<_TimeCandidate> _candidates = [
    _TimeCandidate(
      date: '12월 15일 (금)',
      time: '오후 7:00 ~ 9:00',
    ),
    _TimeCandidate(
      date: '12월 16일 (토)',
      time: '오후 6:30 ~ 8:30',
    ),
  ];

  // Agent 자동 조율 사용 여부
  bool _useAgentCoordination = true;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  bool get _hasAppUserMember =>
      _selectedParticipants.any((p) => p.isAppUser);
  bool get _hasNonAppMember =>
      _selectedParticipants.any((p) => !p.isAppUser);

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
        title: const Text('일정 조율 요청'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitleSection(),
            const SizedBox(height: 12),
            _buildParticipantsSection(),
            const SizedBox(height: 12),
            _buildCandidatesSection(),
            const SizedBox(height: 12),
            _buildMethodSection(),
            const SizedBox(height: 12),
            _buildMessageSection(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('조율 제목', style: AppTheme.label),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: '예: 친구들과 저녁 약속',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('참여자', style: AppTheme.label),
              TextButton.icon(
                onPressed: _showAddParticipantSheet,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('추가'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_selectedParticipants.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              alignment: Alignment.center,
              child: const Text(
                '참여자 없음',
                style: TextStyle(
                  color: AppTheme.textGray,
                  fontSize: 13,
                ),
              ),
            )
          else
            ..._selectedParticipants.map((p) => _participantTile(p)),
        ],
      ),
    );
  }

  Widget _participantTile(_Participant p) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        children: [
          UserAvatar(name: p.name, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusBadge(
                      label: p.isAppUser ? '앱 회원' : '이메일',
                      type: p.isAppUser
                          ? BadgeType.running
                          : BadgeType.inactive,
                      small: true,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  p.email,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textGray,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _selectedParticipants.remove(p)),
            icon: const Icon(Icons.close,
                color: AppTheme.textGray, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('제안할 시간 후보', style: AppTheme.label),
              TextButton.icon(
                onPressed: () {
                  // 후보 시간 추가
                  setState(() {
                    _candidates.add(_TimeCandidate(
                      date: '날짜 선택',
                      time: '시간 선택',
                    ));
                  });
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('추가'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ..._candidates.asMap().entries.map((entry) {
            final i = entry.key;
            final c = entry.value;
            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.date,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          c.time,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _candidates.removeAt(i));
                    },
                    icon: const Icon(Icons.close,
                        color: AppTheme.textGray, size: 18),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMethodSection() {
    if (_selectedParticipants.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('조율 방식', style: AppTheme.label),
          const SizedBox(height: 12),

          // Agent 자동 조율 토글 (앱 회원이 있을 때만)
          if (_hasAppUserMember) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _useAgentCoordination
                    ? AppTheme.primary.withValues(alpha: 0.06)
                    : AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: _useAgentCoordination
                      ? AppTheme.primary
                      : AppTheme.border,
                  width: _useAgentCoordination ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  const AgentAvatar(size: 36),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Agent 자동 조율',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '앱 회원끼리 Agent가 자동으로 조율해요',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _useAgentCoordination,
                    onChanged: (v) =>
                        setState(() => _useAgentCoordination = v),
                    activeColor: AppTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // 이메일 조율 안내 (비회원이 있을 때)
          if (_hasNonAppMember)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.pendingBg,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.email_outlined,
                      color: AppTheme.pending, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '앱 미설치 참여자에게는 이메일 링크로 조율 요청을 보내요',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('전달 메시지 (선택)', style: AppTheme.label),
          const SizedBox(height: 8),
          TextField(
            controller: _messageController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: '함께 식사할 수 있으면 좋겠어요!',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    final canSubmit =
        _selectedParticipants.isNotEmpty && _candidates.isNotEmpty;
    return GradientButton(
      label: _hasAppUserMember && _useAgentCoordination
          ? 'Agent 조율 시작하기'
          : '조율 요청 보내기',
      icon: _hasAppUserMember && _useAgentCoordination
          ? Icons.auto_awesome
          : Icons.send_outlined,
      onPressed: canSubmit ? _handleSubmit : null,
    );
  }

  void _handleSubmit() {
    // TODO: 백엔드 호출 (POST /api/coordination-requests)
    if (_hasAppUserMember && _useAgentCoordination) {
      // POST /api/agent-negotiations
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AgentNegotiationScreen(
            sessionTitle: _titleController.text,
            participants: _selectedParticipants
                .where((p) => p.isAppUser)
                .map((p) => p.name)
                .toList(),
          ),
        ),
      );
    } else {
      // 이메일 발송 안내
      _showEmailSentDialog();
    }
  }

  void _showEmailSentDialog() {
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
                child: const Icon(Icons.send_outlined,
                    color: AppTheme.success, size: 30),
              ),
              const SizedBox(height: 16),
              const Text('요청을 보냈습니다', style: AppTheme.h3),
              const SizedBox(height: 8),
              Text(
                '${_selectedParticipants.length}명에게\n조율 요청 메일을 발송했어요',
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textGray),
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

  void _showAddParticipantSheet() {
    // 데모용 친구 리스트 (실제로는 Contacts DB에서 가져옴)
    final demoFriends = [
      _Participant(name: '민우', email: 'minwoo@email.com', isAppUser: true),
      _Participant(name: '지현', email: 'jihyun@email.com', isAppUser: true),
      _Participant(
          name: '수영', email: 'sooyoung@email.com', isAppUser: false),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('친구 선택', style: AppTheme.h3),
            const SizedBox(height: 16),
            ...demoFriends.map((f) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: UserAvatar(name: f.name),
                  title: Text(f.name),
                  subtitle: Text(f.email),
                  trailing: StatusBadge(
                    label: f.isAppUser ? '앱 회원' : '이메일',
                    type: f.isAppUser
                        ? BadgeType.running
                        : BadgeType.inactive,
                    small: true,
                  ),
                  onTap: () {
                    if (!_selectedParticipants
                        .any((p) => p.email == f.email)) {
                      setState(() => _selectedParticipants.add(f));
                    }
                    Navigator.pop(ctx);
                  },
                )),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showEmailInputDialog();
                },
                icon: const Icon(Icons.email_outlined),
                label: const Text('이메일로 직접 추가'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmailInputDialog() {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        title: const Text('이메일로 추가'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'example@email.com'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소',
                style: TextStyle(color: AppTheme.textGray)),
          ),
          TextButton(
            onPressed: () {
              if (emailController.text.isNotEmpty) {
                setState(() {
                  _selectedParticipants.add(_Participant(
                    name: emailController.text.split('@').first,
                    email: emailController.text,
                    isAppUser: false,
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      boxShadow: AppTheme.shadowSm,
    );
  }
}

class _Participant {
  final String name;
  final String email;
  final bool isAppUser;

  _Participant({
    required this.name,
    required this.email,
    required this.isAppUser,
  });
}

class _TimeCandidate {
  final String date;
  final String time;

  _TimeCandidate({required this.date, required this.time});
}
