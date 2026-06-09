/// AI 추천 후보 (DB 테이블: Schedule_Recommendations / FR-AI-003).
///
/// 검수 화면(일정 검수)의 "AI 추천 근거" 섹션이 이 모델을 사용합니다.
/// Schedule(확정 일정)과는 별개로, 아직 확정 전인 추천 후보를 나타냅니다.
class ScheduleRecommendation {
  final int? recommendationIdx; // Recommendation_IDX (PK)
  final int? usersIdx; // Users_IDX
  final int? assistantIdx; // Assistant_IDX (추천 생성 AI 세션)
  final int? chatIdx; // Chat_IDX
  final int? schedulesIdx; // Schedules_IDX (확정되어 연결된 일정)
  final String title; // Title
  final String category; // Category
  final DateTime candidateStartTime; // Candidate_Start_Time
  final DateTime candidateEndTime; // Candidate_End_Time
  final int rankNo; // Rank_No (추천 순위)
  final double score; // Score (0~100)
  final String? rationale; // Rationale (추천 근거 설명)
  final String? conflictSummary; // Conflict_Summary (충돌 검토 결과)
  final String status; // Status (PROPOSED 등)

  const ScheduleRecommendation({
    this.recommendationIdx,
    this.usersIdx,
    this.assistantIdx,
    this.chatIdx,
    this.schedulesIdx,
    required this.title,
    this.category = 'ETC',
    required this.candidateStartTime,
    required this.candidateEndTime,
    this.rankNo = 1,
    this.score = 0.0,
    this.rationale,
    this.conflictSummary,
    this.status = 'PROPOSED',
  });

  /// rationale 텍스트를 줄 단위 리스트로 분해 (검수 화면의 불릿 표시용).
  /// 백엔드가 여러 줄 문자열로 근거를 주면 화면에서 항목별로 보여줄 수 있습니다.
  List<String> get reasonLines => (rationale ?? '')
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  factory ScheduleRecommendation.fromJson(Map<String, dynamic> json) {
    return ScheduleRecommendation(
      recommendationIdx: json['Recommendation_IDX'] as int?,
      usersIdx: json['Users_IDX'] as int?,
      assistantIdx: json['Assistant_IDX'] as int?,
      chatIdx: json['Chat_IDX'] as int?,
      schedulesIdx: json['Schedules_IDX'] as int?,
      title: json['Title'] as String? ?? '',
      category: json['Category'] as String? ?? 'ETC',
      candidateStartTime:
          DateTime.parse(json['Candidate_Start_Time'] as String),
      candidateEndTime: DateTime.parse(json['Candidate_End_Time'] as String),
      rankNo: json['Rank_No'] as int? ?? 1,
      score: (json['Score'] as num?)?.toDouble() ?? 0.0,
      rationale: json['Rationale'] as String?,
      conflictSummary: json['Conflict_Summary'] as String?,
      status: json['Status'] as String? ?? 'PROPOSED',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (recommendationIdx != null) 'Recommendation_IDX': recommendationIdx,
      if (usersIdx != null) 'Users_IDX': usersIdx,
      'Title': title,
      'Category': category,
      'Candidate_Start_Time': candidateStartTime.toUtc().toIso8601String(),
      'Candidate_End_Time': candidateEndTime.toUtc().toIso8601String(),
      'Rank_No': rankNo,
      'Score': score,
      'Rationale': rationale,
      'Status': status,
    };
  }
}
