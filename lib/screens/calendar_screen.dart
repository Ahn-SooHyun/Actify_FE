import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/schedule_card.dart';
import 'review_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  // TODO: 백엔드 연동 시 실제 일정 데이터로 교체 (FR-SCH-001)
  final Map<DateTime, List<Map<String, dynamic>>> _scheduleData = {};

  List<Map<String, dynamic>> _getSchedulesForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _scheduleData[key] ?? [];
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.year == now.year &&
        day.month == now.month &&
        day.day == now.day;
  }

  String _getWeekdayKo(DateTime date) {
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return days[date.weekday - 1];
  }

  /// + 버튼 → 검수 화면으로 이동
  void _handleAddSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewScreen(
          draftData: {
            'title': '새 일정',
            'date': '${_selectedDay.month}월 ${_selectedDay.day}일',
            'time': '오후 3:00 ~ 오후 4:00',
            'location': '',
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildWeekdayHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final calendarHeight = constraints.maxHeight * 0.6;
                  final scheduleHeight = constraints.maxHeight * 0.4;
                  return Column(
                    children: [
                      SizedBox(
                        height: calendarHeight,
                        child: _buildCalendarGrid(),
                      ),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppTheme.primary.withValues(alpha: 0.04),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: scheduleHeight - 8,
                        child: _buildScheduleSection(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: AppTheme.shadowLg,
        ),
        child: FloatingActionButton(
          onPressed: _handleAddSchedule,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary.withValues(alpha: 0.04),
            AppTheme.accent.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showMonthPicker,
            child: Row(
              children: [
                Text(
                  '${_focusedDay.year}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Text('${_focusedDay.month}월', style: AppTheme.h2),
                const Icon(Icons.arrow_drop_down, color: AppTheme.textGray),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              setState(() {
                _focusedDay = DateTime(
                  _focusedDay.year,
                  _focusedDay.month - 1,
                );
              });
            },
            icon: const Icon(Icons.chevron_left, color: AppTheme.textMedium),
            visualDensity: VisualDensity.compact,
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
            },
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
                boxShadow: AppTheme.shadowSm,
              ),
              child: const Text(
                '오늘',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _focusedDay = DateTime(
                  _focusedDay.year,
                  _focusedDay.month + 1,
                );
              });
            },
            icon: const Icon(Icons.chevron_right, color: AppTheme.textMedium),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.6),
        border: const Border(
          bottom: BorderSide(color: AppTheme.borderLight, width: 1),
        ),
      ),
      child: Row(
        children: ['일', '월', '화', '수', '목', '금', '토']
            .map((d) => Expanded(
          child: Center(
            child: Text(
              d,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: d == '일'
                    ? AppTheme.danger
                    : d == '토'
                    ? AppTheme.primary
                    : AppTheme.textMedium,
              ),
            ),
          ),
        ))
            .toList(),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDay = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final lastDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final totalCells = startWeekday + lastDay.day;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rowCount, (rowIndex) {
        return Expanded(
          child: Row(
            children: List.generate(7, (colIndex) {
              final cellIndex = rowIndex * 7 + colIndex;
              final dayNumber = cellIndex - startWeekday + 1;

              if (dayNumber < 1 || dayNumber > lastDay.day) {
                return const Expanded(child: SizedBox());
              }

              final date = DateTime(
                  _focusedDay.year, _focusedDay.month, dayNumber);
              return Expanded(child: _buildDayCell(date));
            }),
          ),
        );
      }),
    );
  }

  Widget _buildDayCell(DateTime date) {
    final isSelected = _selectedDay.year == date.year &&
        _selectedDay.month == date.month &&
        _selectedDay.day == date.day;
    final isToday = _isToday(date);
    final isSunday = date.weekday % 7 == 0;
    final isSaturday = date.weekday == 6;
    final schedules = _getSchedulesForDay(date);

    Color dayColor;
    if (isToday) {
      dayColor = Colors.white;
    } else if (isSunday) {
      dayColor = AppTheme.danger;
    } else if (isSaturday) {
      dayColor = AppTheme.primary;
    } else {
      dayColor = AppTheme.textDark;
    }

    Color? cellBg;
    if (isSelected && !isToday) {
      cellBg = AppTheme.primary.withValues(alpha: 0.08);
    } else if (isSunday) {
      cellBg = AppTheme.danger.withValues(alpha: 0.02);
    } else if (isSaturday) {
      cellBg = AppTheme.primary.withValues(alpha: 0.02);
    }

    return GestureDetector(
      onTap: () => setState(() => _selectedDay = date),
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: cellBg ?? Colors.transparent,
          border: Border(
            right: const BorderSide(color: AppTheme.borderLight, width: 0.5),
            bottom:
            const BorderSide(color: AppTheme.borderLight, width: 0.5),
            top: isSelected && !isToday
                ? BorderSide(
              color: AppTheme.primary.withValues(alpha: 0.4),
              width: 1.5,
            )
                : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  gradient: isToday ? AppTheme.primaryGradient : null,
                  shape: BoxShape.circle,
                  boxShadow: isToday
                      ? [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isToday || isSelected
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: dayColor,
                  ),
                ),
              ),
              if (schedules.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: schedules.take(3).map((s) {
                      final color =
                          s['color'] as Color? ?? AppTheme.primary;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleSection() {
    final schedules = _getSchedulesForDay(_selectedDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_selectedDay.month}월 ${_selectedDay.day}일 (${_getWeekdayKo(_selectedDay)})',
                style: AppTheme.h3,
              ),
              const SizedBox(width: 8),
              if (schedules.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${schedules.length}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: schedules.isEmpty
              ? _buildEmptySchedule()
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              final s = schedules[index];
              return ScheduleCard(
                title: s['title'] ?? '',
                time: s['time'] ?? '',
                location: s['location'],
                accentColor: s['color'] ?? AppTheme.primary,
              );
            },
          ),
        ),
      ],
    );
  }

  /// 일정 없을 때 - 작고 깔끔한 빈 상태 (overflow 방지)
  Widget _buildEmptySchedule() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available_outlined,
              size: 24,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '일정 없음',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '+ 버튼으로 일정을 추가하세요',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textGray,
            ),
          ),
        ],
      ),
    );
  }

  void _showMonthPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        int selectedYear = _focusedDay.year;
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('월 선택', style: AppTheme.h3),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () =>
                          setSheetState(() => selectedYear--),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '$selectedYear년',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          setSheetState(() => selectedYear++),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 12,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 1.6,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (ctx, i) {
                    final month = i + 1;
                    final isCurrent = month == _focusedDay.month &&
                        selectedYear == _focusedDay.year;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _focusedDay = DateTime(selectedYear, month);
                        });
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          gradient:
                          isCurrent ? AppTheme.primaryGradient : null,
                          color: isCurrent ? null : AppTheme.surface,
                          borderRadius:
                          BorderRadius.circular(AppTheme.radiusMd),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$month월',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isCurrent
                                ? Colors.white
                                : AppTheme.textDark,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}