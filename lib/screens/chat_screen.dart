import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'review_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = false;

  List<_Message> _messages = [
    _Message(
      text: '일정을 자연스럽게 입력해보세요.\n\n'
          '예시\n'
          '• "내일 오후 3시 친구랑 카페"\n'
          '• "다음 주 월요일 팀 미팅 2시간"\n'
          '• "민우랑 이번 주 저녁 약속 잡아줘"',
      isUser: false,
      time: DateTime.now(),
    ),
  ];

  final List<Map<String, dynamic>> _chatHistory = [
    {
      'title': '팀 미팅 일정 추가',
      'preview': '다음 주 월요일 오전 10시 팀 미팅',
      'date': '어제',
      'messages': <_Message>[
        _Message(
            text: '다음 주 월요일 오전 10시 팀 미팅 추가해줘',
            isUser: true,
            time: DateTime.now()),
        _Message(
            text: '일정을 추가했습니다.\n\n다음 주 월요일 오전 10:00 팀 미팅',
            isUser: false,
            time: DateTime.now()),
      ],
    },
    {
      'title': '친구 약속 조율',
      'preview': '이번 주 금요일 저녁 약속',
      'date': '2일 전',
      'messages': <_Message>[
        _Message(
            text: '금요일 저녁 7시 친구랑 약속 잡아줘',
            isUser: true,
            time: DateTime.now()),
        _Message(
            text: '조율을 시작하겠습니다.',
            isUser: false,
            time: DateTime.now()),
      ],
    },
  ];

  Future<_AiResponse> _getAiResponse(String message) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (message.contains('내일') ||
        message.contains('오늘') ||
        message.contains('다음') ||
        message.contains('이번')) {
      return _AiResponse(
        text: '일정 후보를 만들었습니다.\n검수 화면에서 내용을 확인해주세요.',
        action: _AiAction.review,
        actionData: {
          'title': _extractTitle(message),
          'date': '내일',
          'time': '오후 3:00 ~ 오후 4:00',
          'location': '',
        },
      );
    }

    if (message.contains('조율') ||
        message.contains('친구') ||
        message.contains('약속') ||
        message.contains('민우') ||
        message.contains('지현')) {
      return _AiResponse(
        text: '조율을 도와드리겠습니다.\n'
            '상대방이 앱 회원이면 Agent가 자동으로 조율하고, '
            '아니면 이메일로 요청을 보냅니다.',
        action: _AiAction.coordination,
      );
    }

    return _AiResponse(
      text: '내용을 확인했습니다.\n'
          '날짜와 시간을 함께 알려주세요.\n\n'
          '예: "내일 오후 3시 팀 회의 1시간"',
    );
  }

  String _extractTitle(String msg) {
    if (msg.contains('미팅')) return '미팅';
    if (msg.contains('카페')) return '카페 약속';
    if (msg.contains('회의')) return '회의';
    if (msg.contains('운동')) return '운동';
    return '일정';
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_Message(text: text, isUser: true, time: DateTime.now()));
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final response = await _getAiResponse(text);

    if (!mounted) return;
    setState(() {
      _messages.add(_Message(
        text: response.text,
        isUser: false,
        time: DateTime.now(),
        action: response.action,
        actionData: response.actionData,
      ));
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _startNewChat() {
    if (_messages.length > 1) {
      final userMessages = _messages.where((m) => m.isUser).toList();
      if (userMessages.isNotEmpty) {
        _chatHistory.insert(0, {
          'title': userMessages.first.text.length > 15
              ? '${userMessages.first.text.substring(0, 15)}...'
              : userMessages.first.text,
          'preview': userMessages.first.text,
          'date': '방금',
          'messages': List<_Message>.from(_messages),
        });
      }
    }

    setState(() {
      _messages = [
        _Message(
          text: '새 대화를 시작했습니다. 일정을 입력해보세요.',
          isUser: false,
          time: DateTime.now(),
        ),
      ];
    });
  }

  void _loadHistory(Map<String, dynamic> history) {
    setState(() {
      _messages = List<_Message>.from(history['messages']);
    });
    Navigator.pop(context);
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.surface,
      drawer: _buildHistoryDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppTheme.textDark),
          tooltip: '이전 대화',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            const AgentAvatar(size: 36),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Actify AI', style: AppTheme.title),
                Text(
                  '일정 조율 도우미',
                  style: TextStyle(fontSize: 11, color: AppTheme.textGray),
                ),
              ],
            ),
          ],
        ),
      ),
      body: _buildChatPanel(),
    );
  }

  Widget _buildHistoryDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.borderLight),
                ),
              ),
              child: Row(
                children: [
                  const AgentAvatar(size: 32),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '이전 대화',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        Text(
                          'Actify AI 채팅 내역',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppTheme.textGray),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: GestureDetector(
                onTap: () {
                  _startNewChat();
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    boxShadow: AppTheme.shadowMd,
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_circle_outline,
                          color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text(
                        '새 대화 시작',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _chatHistory.isEmpty
                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text(
                    '이전 채팅 내역이 없어요',
                    style: TextStyle(color: AppTheme.textGray),
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _chatHistory.length,
                itemBuilder: (context, index) {
                  return _buildHistoryItem(_chatHistory[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> h) {
    return InkWell(
      onTap: () => _loadHistory(h),
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.chat_bubble_outline,
                  color: AppTheme.primary, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h['title'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    h['preview'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              h['date'],
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatPanel() {
    return Column(
      children: [
        Container(
          color: AppTheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _quickChip('오늘 일정 보여줘'),
                _quickChip('내일 미팅 추가'),
                _quickChip('이번 주 일정'),
                _quickChip('친구와 약속 잡기'),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length + (_isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _messages.length) {
                return _buildTypingIndicator();
              }
              return _buildMessageBubble(_messages[index]);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: '일정을 말씀해주세요...',
                    hintStyle: const TextStyle(
                        color: AppTheme.textGray, fontSize: 14),
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: AppTheme.shadowMd,
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickChip(String label) {
    return GestureDetector(
      onTap: () {
        _controller.text = label;
        _sendMessage();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(_Message message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: message.isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: message.isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!message.isUser) ...[
                const AgentAvatar(size: 32),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient:
                    message.isUser ? AppTheme.primaryGradient : null,
                    color: message.isUser ? null : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                      bottomRight: Radius.circular(message.isUser ? 4 : 18),
                    ),
                    boxShadow: AppTheme.shadowSm,
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14,
                      color:
                      message.isUser ? Colors.white : AppTheme.textDark,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              if (message.isUser) const SizedBox(width: 8),
            ],
          ),
          if (message.action != null && !message.isUser)
            Padding(
              padding: const EdgeInsets.only(left: 40, top: 8),
              child: _buildActionButton(message),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton(_Message message) {
    if (message.action == _AiAction.review) {
      return ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReviewScreen(draftData: message.actionData),
            ),
          );
        },
        icon: const Icon(Icons.fact_check_outlined, size: 18),
        label: const Text('검수 화면 열기'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
    if (message.action == _AiAction.coordination) {
      return ElevatedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('홈 화면의 "일정 조율" 버튼을 눌러주세요')),
          );
        },
        icon: const Icon(Icons.handshake_outlined, size: 18),
        label: const Text('조율 요청 만들기'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const AgentAvatar(size: 32),
          const SizedBox(width: 8),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppTheme.shadowSm,
            ),
            child: Row(
              children: [_dot(), _dot(), _dot()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        color: AppTheme.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}

enum _AiAction { review, coordination }

class _AiResponse {
  final String text;
  final _AiAction? action;
  final Map<String, dynamic>? actionData;
  _AiResponse({required this.text, this.action, this.actionData});
}

class _Message {
  final String text;
  final bool isUser;
  final DateTime time;
  final _AiAction? action;
  final Map<String, dynamic>? actionData;
  _Message({
    required this.text,
    required this.isUser,
    required this.time,
    this.action,
    this.actionData,
  });
}