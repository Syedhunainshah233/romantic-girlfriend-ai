import 'package:flutter/material.dart';

import '../models/character.dart';
import '../services/gemini_service.dart';
import '../services/safety_filter.dart';
import '../services/storage_service.dart';
import '../widgets/avatar.dart';

class ChatScreen extends StatefulWidget {
  final Character character;
  const ChatScreen({super.key, required this.character});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  late List<ChatMessage> _messages;
  bool _typing = false;

  Character get c => widget.character;

  @override
  void initState() {
    super.initState();
    _messages = StorageService.loadChat(c.id);
    if (_messages.isEmpty) {
      _messages.add(ChatMessage(text: c.greeting, fromUser: false));
      StorageService.saveChat(c.id, _messages);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent + 80,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _addMessage(ChatMessage m) {
    setState(() => _messages.add(m));
    StorageService.saveChat(c.id, _messages);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _typing) return;
    _controller.clear();
    _addMessage(ChatMessage(text: text, fromUser: true));

    // Layer 1: apna filter (AI ko bhejne se pehle).
    final check = SafetyFilter.check(text);
    if (check == SafetyResult.selfHarm) {
      _addMessage(ChatMessage(text: SafetyFilter.selfHarmReply(), fromUser: false));
      return;
    }
    if (check == SafetyResult.sexual) {
      setState(() => _typing = true);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => _typing = false);
      _addMessage(ChatMessage(text: SafetyFilter.softRefusal(c.name), fromUser: false));
      return;
    }

    setState(() => _typing = true);
    String reply;
    try {
      reply = await GeminiService.reply(character: c, history: _messages);
      // Layer 2: Gemini ne block kiya ya khali jawab aaya.
      // Layer 3: AI ke jawab ko bhi apne filter se check karo.
      if (reply.isEmpty || SafetyFilter.check(reply) == SafetyResult.sexual) {
        reply = SafetyFilter.softRefusal(c.name);
      }
    } on RateLimitException {
      reply = 'Uff, aaj bohat baatein ho gayi 😅 Thori der baad phir baat karte hain, theek hai?';
    } catch (e) {
      debugPrint('AI error: $e');
      reply = 'Oho, network ka masla lag raha hai 😕 Thori der baad dobara try karo.';
    }
    if (!mounted) return;
    setState(() => _typing = false);
    _addMessage(ChatMessage(text: reply, fromUser: false));
  }

  Future<void> _report(ChatMessage m) async {
    const reasons = [
      'Sexual / ghalat content',
      'Badtameezi / harassment',
      'Nafrat wali baat',
      'Khatarnak mashwara',
      'Kuch aur',
    ];
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Is message ko report karein',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Wajah chunein'),
            ),
            for (final r in reasons)
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(r),
                onTap: () => Navigator.pop(ctx, r),
              ),
          ],
        ),
      ),
    );
    if (reason == null) return;
    await StorageService.saveReport(characterId: c.id, message: m.text, reason: reason);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shukriya! Report bhej di gayi hai. 🙏')),
    );
  }

  Future<void> _clearChat() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chat delete karein?'),
        content: Text('${c.name} ke saath saari chat mit jayegi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Nahi')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Haan, delete')),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.clearChat(c.id);
    setState(() {
      _messages = [ChatMessage(text: c.greeting, fromUser: false)];
    });
    StorageService.saveChat(c.id, _messages);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CharacterAvatar(character: c, size: 38),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  _typing ? 'typing...' : 'AI • online',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'clear') _clearChat();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'clear', child: Text('Chat delete karein')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) return _TypingBubble(color: c.colors.first);
                final m = _messages[i];
                return _Bubble(
                  message: m,
                  color: c.colors.first,
                  onReport: m.fromUser ? null : () => _report(m),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 500,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Roman Urdu ya English mein likho...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _typing ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final Color color;
  final VoidCallback? onReport;
  const _Bubble({required this.message, required this.color, this.onReport});

  @override
  Widget build(BuildContext context) {
    final me = message.fromUser;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: me ? color : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(me ? 18 : 4),
          bottomRight: Radius.circular(me ? 4 : 18),
        ),
      ),
      child: Text(
        message.text,
        style: TextStyle(color: me ? Colors.white : Colors.black87, fontSize: 15),
      ),
    );

    return Row(
      mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(onLongPress: onReport, child: bubble),
        if (onReport != null)
          IconButton(
            tooltip: 'Report',
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            color: Colors.black38,
            onPressed: onReport,
            icon: const Icon(Icons.flag_outlined),
          ),
      ],
    );
  }
}

class _TypingBubble extends StatelessWidget {
  final Color color;
  const _TypingBubble({required this.color});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text('typing...', style: TextStyle(color: color, fontStyle: FontStyle.italic)),
      ),
    );
  }
}
