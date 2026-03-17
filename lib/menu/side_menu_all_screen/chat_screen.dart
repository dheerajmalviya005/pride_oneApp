import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';

class ChatMessage {
  final String id;
  final String role; // "user" | "bot"
  final String text;
  final String time;

  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.time,
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: "m1",
      role: "bot",
      text:
          "Hello! I’m your Support Bot. I’m here to help you with any questions or issues you might have. How can I assist you today?",
      time: "11:47 PM",
    ),
    ChatMessage(
      id: "m2",
      role: "user",
      text:
          "TCS Hello! I’m your Support Bot. I’m here to help you with any questions or issues",
      time: "11:47 PM",
    ),
    ChatMessage(
      id: "m3",
      role: "bot",
      text:
          "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do Lorem ipsum dolor sit amet, consectetur adipiscing eli",
      time: "11:47 PM",
    ),
  ];

  final List<String> _quick = const ["Report an issue", "Billing question"];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  Timer? _botTimer;

  @override
  void dispose() {
    _botTimer?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _nowTime() => DateFormat('hh:mm a').format(DateTime.now());

  void _scrollToEnd({bool animated = true}) {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position.maxScrollExtent;
    if (animated) {
      _scroll.animateTo(
        pos,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _scroll.jumpTo(pos);
    }
  }

  void _send([String? value]) {
    final content = (value ?? _controller.text).trim();
    if (content.isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      role: "user",
      text: content,
      time: _nowTime(),
    );

    setState(() {
      _messages.add(userMsg);
      _controller.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToEnd(animated: true),
    );

    _botTimer?.cancel();
    _botTimer = Timer(const Duration(milliseconds: 600), () {
      final botMsg = ChatMessage(
        id: (DateTime.now().microsecondsSinceEpoch + 1).toString(),
        role: "bot",
        text:
            "Thanks! I’ll check that for you. Could you share a bit more detail about the request?",
        time: _nowTime(),
      );

      if (!mounted) return;
      setState(() => _messages.add(botMsg));
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToEnd(animated: true),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    final bg = AppColors.bg(context);
    final headerText = AppColors.text(context);
    final online = const Color(0xFF22C55E);

    final botBubble = isDark ? AppColors.darkSurface : const Color(0xFFFFFAF0);
    final botBorder = const Color(0xFFFFA900);
    final userBubble = isDark
        ? const Color(0xFF5A2E3D)
        : const Color(0xFFFCC7D7);

    final chipBg = isDark ? AppColors.darkSurface : const Color(0xFFFFF3D9);
    final chipBorder = const Color(0xFFFFA900);

    final inputBg = isDark ? AppColors.darkSurface : const Color(0xFFF3F4F6);
    final inputText = AppColors.text(context);
    final inputIcon = AppColors.textMuted(context);
    final timestamp = AppColors.textMuted(context);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER (FIXED ✅) =================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.border(context),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(17),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Center(
                        child: Icon(AppIcons.back, size: 28, color: headerText),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // ✅ Avatar in circle (like your screenshot)
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(3),
                    child: ClipOval(
                      child: Image.asset(AppAssets.chatbot, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // ✅ Title + Online perfectly aligned
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "AI Assistant",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: headerText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: online,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Online",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: online,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ================= LIST =================
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.only(top: 6, bottom: 12),
                itemCount: _messages.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 8,
                      ),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _quick
                            .map((q) {
                              return InkWell(
                                onTap: () => _send(q),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: chipBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: chipBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text(
                                    "",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            })
                            .toList()
                            .asMap()
                            .entries
                            .map((e) {
                              final q = _quick[e.key];
                              return InkWell(
                                onTap: () => _send(q),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: chipBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: chipBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    q,
                                    style: TextStyle(
                                      color: AppColors.text(context),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            })
                            .toList(),
                      ),
                    );
                  }

                  final msg = _messages[index - 1];
                  final isUser = msg.role == "user";

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: isUser
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isUser) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              "https://i.pravatar.cc/100?img=12",
                              width: 28,
                              height: 28,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.80,
                          ),
                          child: Column(
                            crossAxisAlignment: isUser
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isUser ? userBubble : botBubble,
                                  borderRadius: BorderRadius.circular(16),
                                  border: isUser
                                      ? null
                                      : Border.all(color: botBorder, width: 1),
                                ),
                                child: Text(
                                  msg.text,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.35,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                msg.time,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: timestamp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ================= INPUT BAR =================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                border: Border(
                  top: BorderSide(color: AppColors.border(context), width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 36,
                        maxHeight: 120,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _IconInside(
                            icon: AppIcons.attach,
                            color: inputIcon,
                            onTap: () {},
                          ),
                          _IconInside(
                            icon: AppIcons.emoji,
                            color: inputIcon,
                            onTap: () {},
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              minLines: 1,
                              maxLines: 5,
                              style: TextStyle(color: inputText, fontSize: 14),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: "Type a message...",
                                hintStyle: TextStyle(color: timestamp),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                              ),
                              onSubmitted: (_) => _send(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _send,
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.send,
                          size: 20,
                          color: AppColors.text(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconInside extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _IconInside({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 32,
        height: 32,
        child: Center(child: Icon(icon, size: 20, color: color)),
      ),
    );
  }
}
