/// 연락처 유형 (Contacts.Contact_Type).
/// CK_Contacts_Type: FRIEND(앱 회원) / EMAIL(비회원 이메일) / EXTERNAL(외부)
enum ContactType {
  friend,
  email,
  external;

  static ContactType fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'FRIEND':
        return ContactType.friend;
      case 'EMAIL':
        return ContactType.email;
      case 'EXTERNAL':
        return ContactType.external;
      default:
        return ContactType.email;
    }
  }

  String toApi() {
    switch (this) {
      case ContactType.friend:
        return 'FRIEND';
      case ContactType.email:
        return 'EMAIL';
      case ContactType.external:
        return 'EXTERNAL';
    }
  }
}

/// 연락처/조율 대상 (DB 테이블: Contacts / FR-CONTACT-001).
///
/// 앱 회원(FRIEND, contactUserIdx != null)은 다중 Agent 조율 대상이 될 수 있고,
/// 비회원(EMAIL/EXTERNAL)은 이메일 링크 조율 대상입니다.
class Contact {
  final int? contactIdx; // Contact_IDX (PK)
  final int? ownerUsersIdx; // Owner_Users_IDX (연락처 소유자 FK)
  final int? contactUserIdx; // Contact_User_IDX (앱 회원이면 상대 Users_IDX)
  final ContactType contactType; // Contact_Type
  final String displayName; // Display_Name
  final String? email; // Email
  final String? memo; // Memo
  final String status; // Status (ACTIVE/BLOCKED/PENDING/INACTIVE)

  const Contact({
    this.contactIdx,
    this.ownerUsersIdx,
    this.contactUserIdx,
    required this.contactType,
    required this.displayName,
    this.email,
    this.memo,
    this.status = 'ACTIVE',
  });

  /// 앱 회원 여부 (화면 표시용 편의 getter).
  bool get isAppUser => contactType == ContactType.friend;

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      contactIdx: json['Contact_IDX'] as int?,
      ownerUsersIdx: json['Owner_Users_IDX'] as int?,
      contactUserIdx: json['Contact_User_IDX'] as int?,
      contactType:
          ContactType.fromApi(json['Contact_Type'] as String? ?? 'EMAIL'),
      displayName: json['Display_Name'] as String? ?? '',
      email: json['Email'] as String?,
      memo: json['Memo'] as String?,
      status: json['Status'] as String? ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (contactIdx != null) 'Contact_IDX': contactIdx,
      if (ownerUsersIdx != null) 'Owner_Users_IDX': ownerUsersIdx,
      if (contactUserIdx != null) 'Contact_User_IDX': contactUserIdx,
      'Contact_Type': contactType.toApi(),
      'Display_Name': displayName,
      'Email': email,
      'Memo': memo,
      'Status': status,
    };
  }

  Contact copyWith({
    int? contactIdx,
    int? ownerUsersIdx,
    int? contactUserIdx,
    ContactType? contactType,
    String? displayName,
    String? email,
    String? memo,
    String? status,
  }) {
    return Contact(
      contactIdx: contactIdx ?? this.contactIdx,
      ownerUsersIdx: ownerUsersIdx ?? this.ownerUsersIdx,
      contactUserIdx: contactUserIdx ?? this.contactUserIdx,
      contactType: contactType ?? this.contactType,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      memo: memo ?? this.memo,
      status: status ?? this.status,
    );
  }
}
