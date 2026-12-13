import 'package:flutter/material.dart';
import 'package:juslegal/core/core.dart';
import 'package:juslegal/screens/ai_legal_chat_screen.dart';

/// Floating Legal Assistant Button styled to match the Navy & Maroon brand.
class FloatingAIButton extends StatelessWidget {
  final String userName;

  const FloatingAIButton({super.key, required this.userName});

  void _openChat(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AILegalChatScreen(userName: userName),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Legal Assistant',
      child: Material(
        color: AppColors.maroon,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.deepNavy, width: 1.5),
        ),
        elevation: 4,
        shadowColor: AppColors.shadowStrong,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _openChat(context),
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.forum_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
