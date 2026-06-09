/// 앱 사용자 (DB 테이블: Users + Users_Information / FR-USER-001~002).
///
/// Users(인증)와 Users_Information(프로필)은 DB상 분리돼 있지만,
/// 화면에서는 보통 함께 쓰이므로 하나의 모델로 합쳤습니다.
class AppUser {
  final int? usersIdx; // Users.Users_IDX (PK)
  final String loginId; // Users.ID (로그인 아이디)
  final String role; // Users.Role (USERS/ADMIN)
  final String status; // Users.Status (PENDING_EMAIL/ACTIVE/...)

  // Users_Information 측
  final String name; // Name
  final String mail; // Mail (연락용 이메일)
  final String? phoneNumber; // Phone_Number
  final String? profileImageUrl; // Profile_Image_URL

  const AppUser({
    this.usersIdx,
    required this.loginId,
    this.role = 'USERS',
    this.status = 'PENDING_EMAIL',
    required this.name,
    required this.mail,
    this.phoneNumber,
    this.profileImageUrl,
  });

  bool get isActive => status == 'ACTIVE';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      usersIdx: json['Users_IDX'] as int?,
      loginId: json['ID'] as String? ?? '',
      role: json['Role'] as String? ?? 'USERS',
      status: json['Status'] as String? ?? 'PENDING_EMAIL',
      name: json['Name'] as String? ?? '',
      mail: json['Mail'] as String? ?? '',
      phoneNumber: json['Phone_Number'] as String?,
      profileImageUrl: json['Profile_Image_URL'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (usersIdx != null) 'Users_IDX': usersIdx,
      'ID': loginId,
      'Role': role,
      'Status': status,
      'Name': name,
      'Mail': mail,
      'Phone_Number': phoneNumber,
      'Profile_Image_URL': profileImageUrl,
    };
  }
}
