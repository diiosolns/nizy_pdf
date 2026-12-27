import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Says what happened, with one thing to do about it.
class MessageView extends StatelessWidget {
  const MessageView({
    required this.title,
    required this.body,
    this.action,
    super.key,
  });

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: Space.m),
              Text(body, style: text.bodyLarge, textAlign: TextAlign.center),
              if (action != null) ...[
                const SizedBox(height: Space.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
