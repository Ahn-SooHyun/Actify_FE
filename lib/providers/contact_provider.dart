import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/contact.dart';
import '../repositories/contact_repository.dart';

// ════════════════════════════════════════════════════════════════
// Riverpod 3단계 구조
//  ① contactRepositoryProvider : 데이터 소스 제공
//  ② ContactsNotifier          : 목록 보관 + 추가/새로고침 로직
//  ③ contactsProvider          : 화면이 접근하는 통로
//
//  화면: ref.watch(contactsProvider) 로 구독,
//        ref.read(contactsProvider.notifier).addContact(...) 로 호출
// ════════════════════════════════════════════════════════════════

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return ContactRepository();
});

class ContactsNotifier extends AsyncNotifier<List<Contact>> {
  ContactRepository get _repo => ref.read(contactRepositoryProvider);

  @override
  Future<List<Contact>> build() async {
    return _repo.fetchContacts();
  }

  /// 연락처 추가. 추가 후 상태를 갱신하면 구독 중인 모든 화면이 자동 반영됩니다.
  Future<void> addContact({
    required String displayName,
    required String email,
    ContactType type = ContactType.email,
  }) async {
    final newContact = Contact(
      contactType: type,
      displayName: displayName,
      email: email,
    );
    final created = await _repo.addContact(newContact);
    final current = state.value ?? [];
    state = AsyncData([...current, created]);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.fetchContacts());
  }
}

final contactsProvider =
    AsyncNotifierProvider<ContactsNotifier, List<Contact>>(
  ContactsNotifier.new,
);
