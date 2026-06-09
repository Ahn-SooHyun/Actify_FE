/// 다중 Agent 협상 세션 상태 (Agent_Negotiation_Sessions.Status).
/// READY/RUNNING/WAITING_PARTICIPANT/NEEDS_USER_REVIEW/AGREED/FAILED/CANCELLED/TIMEOUT
enum NegotiationStatus {
  ready,
  running,
  waitingParticipant,
  needsUserReview,
  agreed,
  failed,
  cancelled,
  timeout;

  static NegotiationStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'READY':
        return NegotiationStatus.ready;
      case 'RUNNING':
        return NegotiationStatus.running;
      case 'WAITING_PARTICIPANT':
        return NegotiationStatus.waitingParticipant;
      case 'NEEDS_USER_REVIEW':
        return NegotiationStatus.needsUserReview;
      case 'AGREED':
        return NegotiationStatus.agreed;
      case 'FAILED':
        return NegotiationStatus.failed;
      case 'CANCELLED':
        return NegotiationStatus.cancelled;
      case 'TIMEOUT':
        return NegotiationStatus.timeout;
      default:
        return NegotiationStatus.ready;
    }
  }

  String get label {
    switch (this) {
      case NegotiationStatus.ready:
        return '준비됨';
      case NegotiationStatus.running:
        return '협상 중';
      case NegotiationStatus.waitingParticipant:
        return '참여자 대기';
      case NegotiationStatus.needsUserReview:
        return '검수 필요';
      case NegotiationStatus.agreed:
        return '합의됨';
      case NegotiationStatus.failed:
        return '실패';
      case NegotiationStatus.cancelled:
        return '취소됨';
      case NegotiationStatus.timeout:
        return '시간 초과';
    }
  }
}

/// 협상 메시지 유형 (Agent_Negotiation_Messages.Message_Type).
enum NegotiationMessageType {
  system,
  summary,
  propose,
  counter,
  accept,
  reject;

  static NegotiationMessageType fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'SUMMARY':
        return NegotiationMessageType.summary;
      case 'PROPOSE':
        return NegotiationMessageType.propose;
      case 'COUNTER':
        return NegotiationMessageType.counter;
      case 'ACCEPT':
        return NegotiationMessageType.accept;
      case 'REJECT':
        return NegotiationMessageType.reject;
      case 'SYSTEM':
      default:
        return NegotiationMessageType.system;
    }
  }
}

/// 협상 라운드 메시지 (DB 테이블: Agent_Negotiation_Messages).
///
/// 주의(NFR-SEC-003): messageJson 에는 원본 일정 제목/상세/위치 같은
/// 민감 정보가 들어가지 않습니다. 요약된 조건만 담깁니다.
class NegotiationMessage {
  final int? messageIdx; // Message_IDX
  final int? sessionIdx; // Session_IDX
  final int? participantIdx; // Participant_IDX (System/Coordinator면 null)
  final int roundNo; // Round_No
  final String senderType; // Sender_Type
  final NegotiationMessageType messageType; // Message_Type
  final int? candidateIdx; // Candidate_IDX
  final Map<String, dynamic> messageJson; // Message_JSON (요약 메시지)
  final int? totalTokens; // Total_Tokens

  const NegotiationMessage({
    this.messageIdx,
    this.sessionIdx,
    this.participantIdx,
    this.roundNo = 1,
    required this.senderType,
    required this.messageType,
    this.candidateIdx,
    this.messageJson = const {},
    this.totalTokens,
  });

  /// 화면 표시용 제목/설명 — Message_JSON 안에 백엔드가 넣어주는 값.
  /// 키 이름은 백엔드와 합의 후 맞추세요(여기선 title/description 가정).
  String get displayTitle => messageJson['title'] as String? ?? '';
  String get displayDescription => messageJson['description'] as String? ?? '';

  factory NegotiationMessage.fromJson(Map<String, dynamic> json) {
    return NegotiationMessage(
      messageIdx: json['Message_IDX'] as int?,
      sessionIdx: json['Session_IDX'] as int?,
      participantIdx: json['Participant_IDX'] as int?,
      roundNo: json['Round_No'] as int? ?? 1,
      senderType: json['Sender_Type'] as String? ?? 'SYSTEM',
      messageType: NegotiationMessageType.fromApi(
          json['Message_Type'] as String? ?? 'SYSTEM'),
      candidateIdx: json['Candidate_IDX'] as int?,
      messageJson:
          (json['Message_JSON'] as Map<String, dynamic>?) ?? const {},
      totalTokens: json['Total_Tokens'] as int?,
    );
  }
}

/// 다중 Agent 협상 세션 (DB 테이블: Agent_Negotiation_Sessions / FR-AGENT-001~005).
class NegotiationSession {
  final int? sessionIdx; // Session_IDX (PK)
  final int? coordinationIdx; // Coordination_IDX (FK)
  final int? initiatorUsersIdx; // Initiator_Users_IDX
  final String mode; // Mode (기본 MEMBER_MULTI_AGENT)
  final NegotiationStatus status; // Status
  final int maxRounds; // Max_Rounds (기본 3)
  final int currentRound; // Current_Round
  final int tokenBudget; // Token_Budget
  final int? finalCandidateIdx; // Final_Candidate_IDX
  final String? failureReason; // Failure_Reason

  /// 화면 표시용(테이블 컬럼은 아님) — 제목/참여자명/타임라인/합의후보.
  /// 백엔드 응답에서 join 해 함께 내려주거나, 별도 호출로 채웁니다.
  final String title;
  final List<String> participantNames;
  final List<NegotiationMessage> messages;
  final NegotiationCandidate? agreedCandidate;

  const NegotiationSession({
    this.sessionIdx,
    this.coordinationIdx,
    this.initiatorUsersIdx,
    this.mode = 'MEMBER_MULTI_AGENT',
    this.status = NegotiationStatus.ready,
    this.maxRounds = 3,
    this.currentRound = 0,
    this.tokenBudget = 8000,
    this.finalCandidateIdx,
    this.failureReason,
    this.title = '',
    this.participantNames = const [],
    this.messages = const [],
    this.agreedCandidate,
  });

  factory NegotiationSession.fromJson(Map<String, dynamic> json) {
    return NegotiationSession(
      sessionIdx: json['Session_IDX'] as int?,
      coordinationIdx: json['Coordination_IDX'] as int?,
      initiatorUsersIdx: json['Initiator_Users_IDX'] as int?,
      mode: json['Mode'] as String? ?? 'MEMBER_MULTI_AGENT',
      status: NegotiationStatus.fromApi(json['Status'] as String? ?? 'READY'),
      maxRounds: json['Max_Rounds'] as int? ?? 3,
      currentRound: json['Current_Round'] as int? ?? 0,
      tokenBudget: json['Token_Budget'] as int? ?? 8000,
      finalCandidateIdx: json['Final_Candidate_IDX'] as int?,
      failureReason: json['Failure_Reason'] as String?,
      title: json['Title'] as String? ?? '',
      participantNames: (json['participantNames'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      messages: (json['messages'] as List<dynamic>?)
              ?.map((e) =>
                  NegotiationMessage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      agreedCandidate: json['agreedCandidate'] == null
          ? null
          : NegotiationCandidate.fromJson(
              json['agreedCandidate'] as Map<String, dynamic>),
    );
  }

  NegotiationSession copyWith({
    NegotiationStatus? status,
    int? currentRound,
    int? finalCandidateIdx,
    String? failureReason,
    List<NegotiationMessage>? messages,
    NegotiationCandidate? agreedCandidate,
  }) {
    return NegotiationSession(
      sessionIdx: sessionIdx,
      coordinationIdx: coordinationIdx,
      initiatorUsersIdx: initiatorUsersIdx,
      mode: mode,
      status: status ?? this.status,
      maxRounds: maxRounds,
      currentRound: currentRound ?? this.currentRound,
      tokenBudget: tokenBudget,
      finalCandidateIdx: finalCandidateIdx ?? this.finalCandidateIdx,
      failureReason: failureReason ?? this.failureReason,
      title: title,
      participantNames: participantNames,
      messages: messages ?? this.messages,
      agreedCandidate: agreedCandidate ?? this.agreedCandidate,
    );
  }
}

/// 합의/조율 후보 시간 (DB 테이블: Coordination_Candidates).
class NegotiationCandidate {
  final int? candidateIdx; // Candidate_IDX
  final int? coordinationIdx; // Coordination_IDX
  final DateTime startTime; // Candidate_Start_Time
  final DateTime endTime; // Candidate_End_Time
  final int rankNo; // Rank_No
  final double score; // Score (0~100)
  final String? rationale; // Rationale
  final String status; // Status

  const NegotiationCandidate({
    this.candidateIdx,
    this.coordinationIdx,
    required this.startTime,
    required this.endTime,
    this.rankNo = 1,
    this.score = 0.0,
    this.rationale,
    this.status = 'PROPOSED',
  });

  /// 0~100 점수를 0.0~1.0 신뢰도로 (화면의 "신뢰도 %" 표시용).
  double get confidence => (score / 100).clamp(0.0, 1.0);

  factory NegotiationCandidate.fromJson(Map<String, dynamic> json) {
    return NegotiationCandidate(
      candidateIdx: json['Candidate_IDX'] as int?,
      coordinationIdx: json['Coordination_IDX'] as int?,
      startTime: DateTime.parse(json['Candidate_Start_Time'] as String),
      endTime: DateTime.parse(json['Candidate_End_Time'] as String),
      rankNo: json['Rank_No'] as int? ?? 1,
      score: (json['Score'] as num?)?.toDouble() ?? 0.0,
      rationale: json['Rationale'] as String?,
      status: json['Status'] as String? ?? 'PROPOSED',
    );
  }
}
