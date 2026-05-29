import 'package:flutter/material.dart';

/// Shared polished card shell for the in-session practice prompt (typing,
/// cloze, …). Provides a consistent modern look: rounded corners, a soft
/// accent-tinted background wash, a layered shadow, a top badge row, a centered
/// body and an optional footer pill.
class PracticePromptCard extends StatelessWidget {
  final Color accent;
  final Widget badge;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;

  const PracticePromptCard({
    super.key,
    required this.accent,
    required this.badge,
    required this.child,
    this.trailing,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(accent.withOpacity(0.06), cardColor),
            cardColor,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Flexible(child: badge),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: child,
              ),
            ),
          ),
          if (footer != null) footer!,
        ],
      ),
    );
  }
}

/// A small rounded badge chip (icon/emoji + label) for the top of a prompt card.
class PromptBadge extends StatelessWidget {
  final String label;
  final Color accent;

  const PromptBadge({super.key, required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: accent,
        ),
      ),
    );
  }
}

/// A tinted footer pill used for example/translation hints under the prompt.
class PromptHintPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool italic;

  const PromptHintPill({
    super.key,
    required this.icon,
    required this.text,
    this.italic = false,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: muted.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: muted),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: muted,
                fontSize: 13,
                fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
