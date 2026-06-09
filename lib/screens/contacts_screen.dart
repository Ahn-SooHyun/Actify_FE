import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import '../models/contact.dart';
import '../providers/contact_provider.dart';

/// 연락처 / 친구 관리 화면 (FR-CONTACT-001).
///  - 연락처 추가 시 ref.read(...).addContact() 호출
///    → 다른 화면(홈, 조율)도 같은 Provider를 보면 자동 반영됨
class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// 검색 필터만 적용한 목록을 계산합니다.
  List<Contact> _applyFilter(List<Contact> all) {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) return all;
    return all
        .where((c) =>
            c.displayName.toLowerCase().contains(query) ||
            (c.email ?? "").toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // ★ 핵심: Provider를 구독합니다.
    // contactsAsync 는 로딩중/데이터/에러 세 가지 상태를 가집니다.
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('친구'),
        actions: [
          IconButton(
            onPressed: _showAddContactDialog,
            icon: const Icon(Icons.person_add_outlined,
                color: AppTheme.primary),
          ),
        ],
      ),
      // when() 으로 세 가지 상태를 각각 어떻게 그릴지 정합니다.
      body: contactsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text('연락처를 불러오지 못했어요\n$err',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textGray)),
          ),
        ),
        data: (contacts) => Column(
          children: [
            _buildSearchBar(),
            _buildCountHeader(contacts),
            Expanded(child: _buildContactList(contacts)),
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
          onPressed: _showInviteSheet,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.share, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: '이름 또는 이메일 검색',
          prefixIcon:
              Icon(Icons.search, color: AppTheme.textGray, size: 20),
        ),
      ),
    );
  }

  Widget _buildCountHeader(List<Contact> contacts) {
    final list = _applyFilter(contacts);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        children: [
          Text(
            '친구 ${list.length}명',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactList(List<Contact> contacts) {
    final list = _applyFilter(contacts);

    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: EmptyState(
          icon: Icons.person_outline,
          title: '친구 없음',
          subtitle: '+ 버튼으로 추가하세요',
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      itemCount: list.length,
      itemBuilder: (context, index) => _buildContactTile(list[index]),
    );
  }

  Widget _buildContactTile(Contact c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg - 2),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          _UserAvatar(name: c.displayName, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(c.displayName,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark)),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: c.isAppUser ? '앱 회원' : '이메일',
                      type:
                          c.isAppUser ? BadgeType.running : BadgeType.inactive,
                      small: true,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(c.email ?? '',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textGray)),
              ],
            ),
          ),
          if (c.isAppUser)
            IconButton(
              onPressed: () {
                // 1:1 조율 시작 (조율 화면 연결 예정)
              },
              icon: const Icon(Icons.handshake_outlined,
                  color: AppTheme.primary),
              tooltip: '조율 요청',
            )
          else
            IconButton(
              onPressed: () => _showInviteDialog(c),
              icon:
                  const Icon(Icons.email_outlined, color: AppTheme.textGray),
              tooltip: '초대',
            ),
        ],
      ),
    );
  }

  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        title: const Text('연락처 추가'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: '이름'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(hintText: '이메일'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('취소', style: TextStyle(color: AppTheme.textGray)),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  emailController.text.isNotEmpty) {
                // ★ 핵심: setState 대신 Provider의 Notifier를 호출합니다.
                // 이러면 이 화면뿐 아니라 contactsProvider를 보는 모든 화면이 갱신됩니다.
                await ref.read(contactsProvider.notifier).addContact(
                      displayName: nameController.text,
                      email: emailController.text,
                      type: ContactType.email,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('추가'),
          ),
        ],
      ),
    );
  }

  void _showInviteSheet() {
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
            const Text('친구 초대', style: AppTheme.h3),
            const SizedBox(height: 8),
            const Text('링크를 공유해 친구를 초대하세요',
                style: TextStyle(fontSize: 13, color: AppTheme.textGray)),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.link, color: AppTheme.primary),
              ),
              title: const Text('초대 링크 복사'),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('링크를 복사했습니다')),
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.share, color: AppTheme.accent),
              ),
              title: const Text('다른 앱으로 공유'),
              onTap: () => Navigator.pop(ctx),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showInviteDialog(Contact contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        title: Text('${contact.displayName}님 초대'),
        content: Text('${(contact.email ?? "")}로\nActify 초대 메일을 보낼까요?',
            style: const TextStyle(color: AppTheme.textGray)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('취소', style: TextStyle(color: AppTheme.textGray)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${(contact.email ?? "")}로 초대장을 보냈습니다')),
              );
            },
            child: const Text('초대'),
          ),
        ],
      ),
    );
  }
}

/// 친구 아바타 (이니셜). common_widgets 의 UserAvatar 와 동일하나,
/// 이 예시 파일만으로 동작하도록 포함했습니다.
/// 실제 프로젝트에서는 기존 widgets/common_widgets.dart 의 UserAvatar 를 쓰세요.
class _UserAvatar extends StatelessWidget {
  final String name;
  final double size;
  const _UserAvatar({required this.name, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.categoryColors;
    final bgColor = palette[name.hashCode.abs() % palette.length];
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(initial,
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.45,
              fontWeight: FontWeight.bold)),
    );
  }
}
