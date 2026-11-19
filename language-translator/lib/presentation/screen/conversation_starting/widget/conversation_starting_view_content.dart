import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/conversation_control_footer.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/conversation_messages_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class ConversationStartingViewContent extends StatelessWidget {
  const ConversationStartingViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Padding(
        padding: context.edgeInsets(top: 24),
        child: const Column(
          children: [ConversationMessagesList(), ConversationControlFooter()],
        ),
      ),
    );
  }
}
