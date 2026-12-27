import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

final _extension = RegExp(r'\.pdf$', caseSensitive: false);
final _forbidden = RegExp(r'[\\/:*?"<>|\x00-\x1f]');

/// Asks for a new file name. The `.pdf` ending stays as it was. Returns null
/// when nothing changed.
Future<String?> showRenameDialog(BuildContext context, String current) =>
    showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(current),
    );

class _RenameDialog extends StatefulWidget {
  const _RenameDialog(this.current);

  final String current;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final String _ending =
      _extension.firstMatch(widget.current)?.group(0) ?? '';
  late final _text = TextEditingController(
    text: widget.current.replaceFirst(_extension, ''),
  );
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final base = _text.text.trim();
    if (base.isEmpty || base.startsWith('.')) {
      return setState(() => _error = l10n.renameEmpty);
    }
    if (_forbidden.hasMatch(base)) {
      return setState(() => _error = l10n.renameForbidden);
    }
    final name = '$base$_ending';
    Navigator.pop(context, name == widget.current ? null : name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.rename),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 120,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.fileName,
          suffixText: _ending,
          errorText: _error,
          errorMaxLines: 3,
          counterText: '',
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.rename)),
      ],
    );
  }
}
