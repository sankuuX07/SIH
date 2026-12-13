import 'package:flutter/material.dart';
import 'package:crop_guard_ai/models/farmer_profile.dart';
import 'package:crop_guard_ai/models/crop_health_result.dart';
import 'package:crop_guard_ai/models/risk_assessment.dart';
import 'package:crop_guard_ai/services/ai_assistant_service.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';

class AIAssistantScreen extends StatefulWidget {
  final FarmerProfile? farmerProfile;
  final CropHealthResult? latestResult;
  final RiskAssessment? latestRisk;

  const AIAssistantScreen({
    super.key,
    this.farmerProfile,
    this.latestResult,
    this.latestRisk,
  });

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final AiProvider _aiProvider = MockAiAssistantService();
  final ScrollController _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  static const List<String> _chips = [
    'What should I do next?',
    'How should I monitor this?',
    'What does this result mean?',
    'How to prevent Early Blight?',
    'Is my crop safe to harvest?',
  ];

  void _send([String? prefilled]) async {
    final text = (prefilled ?? _controller.text).trim();
    if (text.isEmpty || _isTyping) return;
    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isTyping = true;
    });
    _scrollToBottom();
    try {
      final response = await _aiProvider.sendMessage(text,
          profile: widget.farmerProfile,
          latestResult: widget.latestResult,
          latestRisk: widget.latestRisk);
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(text: response, isUser: false));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
              text: "Sorry, I'm unable to respond right now. Please try again.",
              isUser: false));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ask CropGuard AI'),
            Text('Demo mode  •  Not a live AI service',
                style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcome()
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => _bubble(_messages[i]),
                  ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('CropGuard AI is thinking...',
                    style: TextStyle(
                        color: AppTheme.textSecondary.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontStyle: FontStyle.italic)),
              ),
            ),
          Divider(height: 1, color: AppTheme.sageGreen.withValues(alpha: 0.3)),
          _inputBar(),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.auto_awesome, color: AppTheme.accent, size: 36),
          ),
          const SizedBox(height: 16),
          const Text('Ask me anything about\nyour crop health',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 6),
          const Text('Get simple, actionable guidance',
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 28),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _chips.map((c) => ActionChip(
              label: Text(c,
                  style: const TextStyle(fontSize: 13, color: AppTheme.primaryGreen)),
              onPressed: () => _send(c),
              backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.07),
              side: BorderSide(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: msg.isUser ? AppTheme.primaryGreen : AppTheme.surface,
          borderRadius: BorderRadius.circular(18).copyWith(
            bottomRight: msg.isUser ? const Radius.circular(4) : const Radius.circular(18),
            bottomLeft: msg.isUser ? const Radius.circular(18) : const Radius.circular(4),
          ),
          boxShadow: msg.isUser
              ? null
              : [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
          border: msg.isUser
              ? null
              : Border.all(color: AppTheme.sageGreen.withValues(alpha: 0.3)),
        ),
        child: Text(msg.text,
            style: TextStyle(
                color: msg.isUser ? Colors.white : AppTheme.textPrimary,
                fontSize: 15,
                height: 1.5)),
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: !_isTyping,
                decoration: InputDecoration(
                  hintText: _isTyping ? 'Waiting for response...' : 'Type your question...',
                  hintStyle: TextStyle(
                      color: AppTheme.textSecondary.withValues(alpha: 0.5),
                      fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide:
                        BorderSide(color: AppTheme.sageGreen.withValues(alpha: 0.4)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide:
                        BorderSide(color: AppTheme.sageGreen.withValues(alpha: 0.4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppTheme.primaryGreen),
                  ),
                  filled: true,
                  fillColor: AppTheme.background,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _isTyping ? null : _send,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _isTyping
                      ? AppTheme.primaryGreen.withValues(alpha: 0.4)
                      : AppTheme.primaryGreen,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
