/// 일정 상태 (Schedules.Status).
/// CK_Schedules_Status: DRAFT/PROPOSED/PENDING_REVIEW/CONFIRMED/CANCELLED
enum ScheduleStatus {
  draft,
  proposed,
  pendingReview,
  confirmed,
  cancelled;

  static ScheduleStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'DRAFT':
        return ScheduleStatus.draft;
      case 'PROPOSED':
        return ScheduleStatus.proposed;
      case 'PENDING_REVIEW':
        return ScheduleStatus.pendingReview;
      case 'CONFIRMED':
        return ScheduleStatus.confirmed;
      case 'CANCELLED':
        return ScheduleStatus.cancelled;
      default:
        return ScheduleStatus.draft;
    }
  }

  String toApi() {
    switch (this) {
      case ScheduleStatus.draft:
        return 'DRAFT';
      case ScheduleStatus.proposed:
        return 'PROPOSED';
      case ScheduleStatus.pendingReview:
        return 'PENDING_REVIEW';
      case ScheduleStatus.confirmed:
        return 'CONFIRMED';
      case ScheduleStatus.cancelled:
        return 'CANCELLED';
    }
  }

  String get label {
    switch (this) {
      case ScheduleStatus.draft:
        return '초안';
      case ScheduleStatus.proposed:
        return '제안됨';
      case ScheduleStatus.pendingReview:
        return '검수 대기';
      case ScheduleStatus.confirmed:
        return '확정';
      case ScheduleStatus.cancelled:
        return '취소됨';
    }
  }
}

/// 일정 생성 출처 (Schedules.Source).
/// CK_Schedules_Source: MANUAL/AI/COORDINATION/AGENT_NEGOTIATION/IMPORT/EXTERNAL_SYNC
enum ScheduleSource {
  manual,
  ai,
  coordination,
  agentNegotiation,
  import,
  externalSync;

  static ScheduleSource fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'AI':
        return ScheduleSource.ai;
      case 'COORDINATION':
        return ScheduleSource.coordination;
      case 'AGENT_NEGOTIATION':
        return ScheduleSource.agentNegotiation;
      case 'IMPORT':
        return ScheduleSource.import;
      case 'EXTERNAL_SYNC':
        return ScheduleSource.externalSync;
      case 'MANUAL':
      default:
        return ScheduleSource.manual;
    }
  }

  String toApi() {
    switch (this) {
      case ScheduleSource.manual:
        return 'MANUAL';
      case ScheduleSource.ai:
        return 'AI';
      case ScheduleSource.coordination:
        return 'COORDINATION';
      case ScheduleSource.agentNegotiation:
        return 'AGENT_NEGOTIATION';
      case ScheduleSource.import:
        return 'IMPORT';
      case ScheduleSource.externalSync:
        return 'EXTERNAL_SYNC';
    }
  }
}

/// 앱 내부 일정 (DB 테이블: Schedules / FR-SCH-001~006).
///
/// 컬럼명은 실제 DB 스키마(PascalCase, 예: Schedules_IDX)를 그대로 따릅니다.
/// 백엔드 API가 camelCase로 키를 내려주기로 정해지면 fromJson/toJson 의
/// 키 문자열만 바꾸면 됩니다 (예: 'Start_Time' → 'startTime').
///
/// 주의:
///  - 시간(Start_Time/End_Time)은 DB에 UTC로 저장됩니다. 표시는 timezone 기준으로 변환하세요.
///  - "AI 추천 근거"는 이 테이블이 아니라 Schedule_Recommendations 테이블 소관입니다.
///    (별도 모델 ScheduleRecommendation 참고)
class Schedule {
  final int? schedulesIdx; // Schedules_IDX (PK, 저장 전이면 null)
  final int? usersIdx; // Users_IDX (소유자 FK)
  final int? assistantIdx; // Assistant_IDX (AI 세션에서 생성된 경우)
  final String title; // Title
  final String category; // Category (기본 'ETC')
  final DateTime startTime; // Start_Time (UTC)
  final DateTime endTime; // End_Time (UTC)
  final String timezone; // Timezone (기본 'Asia/Seoul')
  final bool allDay; // All_Day
  final String? address; // Address
  final String? addressDetail; // Address_Detail
  final String? onlineUrl; // Online_URL
  final String? description; // Description
  final ScheduleSource source; // Source
  final ScheduleStatus status; // Status
  final bool reviewRequired; // Review_Required
  final int priority; // Priority (1~5, 기본 3)
  final String? recurrenceRule; // Recurrence_Rule (RRULE)
  final DateTime? confirmedAt; // Confirmed_at
  final DateTime? cancelledAt; // Cancelled_at

  const Schedule({
    this.schedulesIdx,
    this.usersIdx,
    this.assistantIdx,
    required this.title,
    this.category = 'ETC',
    required this.startTime,
    required this.endTime,
    this.timezone = 'Asia/Seoul',
    this.allDay = false,
    this.address,
    this.addressDetail,
    this.onlineUrl,
    this.description,
    this.source = ScheduleSource.manual,
    this.status = ScheduleStatus.draft,
    this.reviewRequired = true,
    this.priority = 3,
    this.recurrenceRule,
    this.confirmedAt,
    this.cancelledAt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    // TINYINT(1) 은 0/1 로 오므로 bool 로 변환하는 헬퍼.
    bool toBool(dynamic v) => v == 1 || v == true || v == '1';

    return Schedule(
      schedulesIdx: json['Schedules_IDX'] as int?,
      usersIdx: json['Users_IDX'] as int?,
      assistantIdx: json['Assistant_IDX'] as int?,
      title: json['Title'] as String? ?? '',
      category: json['Category'] as String? ?? 'ETC',
      startTime: DateTime.parse(json['Start_Time'] as String),
      endTime: DateTime.parse(json['End_Time'] as String),
      timezone: json['Timezone'] as String? ?? 'Asia/Seoul',
      allDay: toBool(json['All_Day']),
      address: json['Address'] as String?,
      addressDetail: json['Address_Detail'] as String?,
      onlineUrl: json['Online_URL'] as String?,
      description: json['Description'] as String?,
      source: ScheduleSource.fromApi(json['Source'] as String? ?? 'MANUAL'),
      status: ScheduleStatus.fromApi(json['Status'] as String? ?? 'DRAFT'),
      reviewRequired: toBool(json['Review_Required'] ?? 1),
      priority: json['Priority'] as int? ?? 3,
      recurrenceRule: json['Recurrence_Rule'] as String?,
      confirmedAt: json['Confirmed_at'] == null
          ? null
          : DateTime.parse(json['Confirmed_at'] as String),
      cancelledAt: json['Cancelled_at'] == null
          ? null
          : DateTime.parse(json['Cancelled_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (schedulesIdx != null) 'Schedules_IDX': schedulesIdx,
      if (usersIdx != null) 'Users_IDX': usersIdx,
      if (assistantIdx != null) 'Assistant_IDX': assistantIdx,
      'Title': title,
      'Category': category,
      'Start_Time': startTime.toUtc().toIso8601String(),
      'End_Time': endTime.toUtc().toIso8601String(),
      'Timezone': timezone,
      'All_Day': allDay ? 1 : 0,
      'Address': address,
      'Address_Detail': addressDetail,
      'Online_URL': onlineUrl,
      'Description': description,
      'Source': source.toApi(),
      'Status': status.toApi(),
      'Review_Required': reviewRequired ? 1 : 0,
      'Priority': priority,
      'Recurrence_Rule': recurrenceRule,
    };
  }

  Schedule copyWith({
    int? schedulesIdx,
    int? usersIdx,
    int? assistantIdx,
    String? title,
    String? category,
    DateTime? startTime,
    DateTime? endTime,
    String? timezone,
    bool? allDay,
    String? address,
    String? addressDetail,
    String? onlineUrl,
    String? description,
    ScheduleSource? source,
    ScheduleStatus? status,
    bool? reviewRequired,
    int? priority,
    String? recurrenceRule,
    DateTime? confirmedAt,
    DateTime? cancelledAt,
  }) {
    return Schedule(
      schedulesIdx: schedulesIdx ?? this.schedulesIdx,
      usersIdx: usersIdx ?? this.usersIdx,
      assistantIdx: assistantIdx ?? this.assistantIdx,
      title: title ?? this.title,
      category: category ?? this.category,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      timezone: timezone ?? this.timezone,
      allDay: allDay ?? this.allDay,
      address: address ?? this.address,
      addressDetail: addressDetail ?? this.addressDetail,
      onlineUrl: onlineUrl ?? this.onlineUrl,
      description: description ?? this.description,
      source: source ?? this.source,
      status: status ?? this.status,
      reviewRequired: reviewRequired ?? this.reviewRequired,
      priority: priority ?? this.priority,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }

  /// 시간 겹침 검사 (FR-SCH-005 충돌 탐지의 프론트 미리보기용).
  /// 최종 충돌 판정은 백엔드 SQL 기준입니다.
  bool overlapsWith(Schedule other) {
    return startTime.isBefore(other.endTime) &&
        other.startTime.isBefore(endTime);
  }
}
