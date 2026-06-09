import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/empty_state.dart';
import '../widgets/schedule_card.dart';
import '../widgets/status_badge.dart';
import 'calendar_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'contacts_screen.dart';
import 'coordination_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _HomeTab(onAddSchedule: _goToChat),
      const ChatScreen(),
      const CalendarScreen(),
      const ProfileScreen(),
    ];
  }

  void _goToChat() => setState(() => _currentIndex = 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            backgroundColor: Colors.white,
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: AppTheme.textGray,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: '홈',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.auto_awesome_outlined),
                activeIcon: Icon(Icons.auto_awesome),
                label: 'AI 채팅',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month_outlined),
                activeIcon: Icon(Icons.calendar_month_rounded),
                label: '캘린더',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person_rounded),
                label: '내 정보',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final VoidCallback onAddSchedule;
  const _HomeTab({required this.onAddSchedule});

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  // TODO: 백엔드 연동 (FR-SCH-001) - 실제 일정 데이터로 교체
  final List<Map<String, dynamic>> _schedules = [];

  // 진행 중인 조율 요청 (FR-COORD-001, FR-AGENT-001)
  // TODO: 백엔드에서 실제 조율 요청/Agent 협상 세션을 받아옴
  final List<Map<String, dynamic>> _pendingCoordinations = [];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildHeader(),
            const SizedBox(height: 24),
            _buildTodayCard(),
            const SizedBox(height: 28),
            _buildQuickActions(),
            const SizedBox(height: 28),
            _buildTodayScheduleSection(),
            if (_pendingCoordinations.isNotEmpty) ...[
              const SizedBox(height: 28),
              _buildPendingSection(),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '오늘',
                style: TextStyle(fontSize: 14, color: AppTheme.textGray),
              ),
              const SizedBox(height: 4),
              Text(_getTodayDate(), style: AppTheme.h2),
            ],
          ),
        ),
        // 설정 톱니바퀴
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsScreen(),
              ),
            );
          },
          tooltip: '설정',
          icon: const Icon(Icons.settings_outlined,
              color: AppTheme.textDark, size: 24),
        ),
      ],
    );
  }

  Widget _buildTodayCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today_outlined,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _schedules.isEmpty
                      ? '오늘 일정 없음'
                      : '오늘 일정 ${_schedules.length}건',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _schedules.isEmpty
                      ? '여유로운 하루예요'
                      : '확인해보세요',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        _quickAddButton(
          icon: Icons.auto_awesome_outlined,
          label: 'AI 추가',
          color: AppTheme.primary,
          onTap: widget.onAddSchedule,
        ),
        const SizedBox(width: 10),
        _quickAddButton(
          icon: Icons.handshake_outlined,
          label: '일정 조율',
          color: AppTheme.accent,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CoordinationScreen(),
              ),
            );
          },
        ),
        const SizedBox(width: 10),
        _quickAddButton(
          icon: Icons.people_outline,
          label: '친구',
          color: const Color(0xFF26C6DA),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContactsScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTodayScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '오늘 일정',
          actionLabel: _schedules.isNotEmpty ? '+ 추가' : null,
          onAction: widget.onAddSchedule,
        ),
        if (_schedules.isEmpty)
          EmptyState(
            icon: Icons.calendar_today_outlined,
            title: '일정 없음',
            subtitle: 'AI 채팅으로 빠르게 추가할 수 있어요',
            actionLabel: 'AI 채팅 시작',
            onAction: widget.onAddSchedule,
            dashed: true,
          )
        else
          ..._schedules.map((s) => ScheduleCard(
                title: s['title'],
                time: s['time'],
                location: s['location'],
                accentColor: s['color'],
                statusType: s['statusType'],
                statusLabel: s['statusLabel'],
              )),
      ],
    );
  }

  Widget _buildPendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '진행 중인 조율'),
        ..._pendingCoordinations.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg - 2),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  const AgentAvatar(size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c['title'],
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c['subtitle'],
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textGray),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: c['statusLabel'],
                    type: c['statusType'],
                    small: true,
                  ),
                ],
              ),
            )),
      ],
    );
  }

  String _getTodayDate() {
    final now = DateTime.now();
    const days = ['일', '월', '화', '수', '목', '금', '토'];
    return '${now.month}월 ${now.day}일 ${days[now.weekday % 7]}요일';
  }

  Widget _quickAddButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          child: Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
