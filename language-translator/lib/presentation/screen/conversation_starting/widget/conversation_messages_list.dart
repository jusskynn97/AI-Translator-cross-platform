import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/message_bubble.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class ConversationMessagesList extends StatelessWidget {
  const ConversationMessagesList({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Remove mock data
    final messages = [
      const MessageBubble(
        speaker: .speakerLeft,
        originalText:
            'Could you tell me how to get to the nearest metro station?',
        translatedText:
            'Bạn có thể cho tôi biết làm thế nào để đến ga tàu điện ngầm gần nhất không?',
      ),
      const MessageBubble(
        speaker: .speakerRight,
        originalText:
            'Tất nhiên, bạn chỉ cần đi thẳng qua hai dãy phố nữa rồi rẽ trái.',
        translatedText:
            'Of course, you just need to go straight for two more blocks and then turn left.',
      ),
      const MessageBubble(
        speaker: .speakerRight,
        originalText:
            'Tất nhiên, bạn chỉ cần đi thẳng qua hai dãy phố nữa rồi rẽ trái.',
        translatedText:
            'Of course, you just need to go straight for two more blocks and then turn left.',
      ),
      const MessageBubble(
        speaker: .speakerRight,
        originalText:
            'Tất nhiên, bạn chỉ cần đi thẳng qua hai dãy phố nữa rồi rẽ trái.',
        translatedText:
            'Of course, you just need to go straight for two more blocks and then turn left.',
      ),
      const MessageBubble(
        speaker: .speakerRight,
        originalText:
            'Tất nhiên, bạn chỉ cần đi thẳng qua hai dãy phố nữa rồi rẽ trái.',
        translatedText:
            'Of course, you just need to go straight for two more blocks and then turn left.',
      ),
    ];

    return Expanded(
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const AlwaysScrollableScrollPhysics(),

        // +1 for the last slot is [_ListeningIndicator]
        itemCount: messages.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const _ListeningIndicator();
          }
          // Reverse index for the lastest message is under
          return messages[messages.length - index];
        },
      ),
    );
  }
}

/// A widget that displays a listening indicator with animated dots and a "Listening..." text.
class _ListeningIndicator extends StatelessWidget {
  const _ListeningIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.edgeInsets(vertical: 16),
      child: Row(
        children: [
          const _AnimatedDots(),
          const SizedBox(width: 6),
          Text(
            context.l10n.voice_listening,
            style: AppTypography.regular.copyWith(
              fontSize: 14,
              height: 20 / 14,
              color: AppColorsPalette.lavender300,
              fontStyle: .italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// A widget that displays three animated dots to indicate that the application is listening for voice input.
class _AnimatedDots extends StatefulWidget {
  const _AnimatedDots();

  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: .min,
          spacing: 4,
          children: List.generate(3, (index) {
            final animation = CurvedAnimation(
              parent: _controller,
              curve: Interval(
                (0.333 * index).clamp(0.0, 1.0),
                (0.333 * (index + 1) + 0.333).clamp(0.0, 1.0),
                curve: Curves.easeInOut,
              ),
            );
            return FadeTransition(
              opacity: Tween<double>(begin: 0.2, end: 1.0).animate(animation),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1.0).animate(animation),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColorsPalette.gray500,
                    shape: .circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
