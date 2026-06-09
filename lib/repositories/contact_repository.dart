import '../models/contact.dart';

/// 연락처 데이터 소스 (FR-CONTACT-001).
///
/// 지금은 mock 데이터를 반환합니다. 백엔드가 준비되면
/// 이 클래스 내부만 실제 API 호출로 바꾸면 됩니다.
/// 화면이나 Provider는 수정할 필요가 없습니다 — 이게 분리의 핵심입니다.
class ContactRepository {
  // ─── 지금: mock 데이터 (실제 Contacts 테이블 구조에 맞춤) ───────
  final List<Contact> _mockContacts = [
    const Contact(
      contactIdx: 1,
      contactType: ContactType.friend,
      contactUserIdx: 101,
      displayName: '민우',
      email: 'minwoo@email.com',
    ),
    const Contact(
      contactIdx: 2,
      contactType: ContactType.friend,
      contactUserIdx: 102,
      displayName: '지현',
      email: 'jihyun@email.com',
    ),
    const Contact(
      contactIdx: 3,
      contactType: ContactType.email,
      displayName: '수영',
      email: 'sooyoung@email.com',
    ),
    const Contact(
      contactIdx: 4,
      contactType: ContactType.email,
      displayName: '준호',
      email: 'junho@email.com',
    ),
  ];

  Future<List<Contact>> fetchContacts() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.of(_mockContacts);

    // ─── 나중: 실제 API ───────────────────────────────
    // final res = await dio.get('/api/contacts');
    // return (res.data as List)
    //     .map((e) => Contact.fromJson(e as Map<String, dynamic>))
    //     .toList();
  }

  Future<Contact> addContact(Contact contact) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final created = contact.copyWith(
        contactIdx: DateTime.now().millisecondsSinceEpoch ~/ 1000);
    _mockContacts.add(created);
    return created;

    // ─── 나중: 실제 API ───────────────────────────────
    // final res = await dio.post('/api/contacts', data: contact.toJson());
    // return Contact.fromJson(res.data as Map<String, dynamic>);
  }
}
