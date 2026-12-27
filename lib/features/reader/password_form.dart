import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Asks for the password of a locked document. Nothing typed here is stored.
class PasswordForm extends StatefulWidget {
  const PasswordForm({
    required this.wasWrong,
    required this.onSubmit,
    super.key,
  });

  final bool wasWrong;
  final ValueChanged<String> onSubmit;

  @override
  State<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<PasswordForm> {
  final _text = TextEditingController();
  bool _visible = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (_text.text.isNotEmpty) widget.onSubmit(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(height: Space.l),
              Text(
                l10n.passwordTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.s),
              Text(
                l10n.passwordBody,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.xl),
              TextField(
                controller: _text,
                autofocus: true,
                obscureText: !_visible,
                enableSuggestions: false,
                autocorrect: false,
                // Keeps password managers from offering to save it.
                autofillHints: null,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.password,
                  errorText: widget.wasWrong ? l10n.passwordWrong : null,
                  errorMaxLines: 3,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _visible = !_visible),
                    tooltip: _visible ? l10n.passwordHide : l10n.passwordShow,
                    icon: Icon(
                      _visible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.l),
              FilledButton(onPressed: _submit, child: Text(l10n.open)),
            ],
          ),
        ),
      ),
    );
  }
}
