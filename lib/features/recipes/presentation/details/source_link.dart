import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/device/link_opener.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/notice.dart';

/// [url] als Webadresse; `null` bei allem außer http und https.
Uri? webLink(String? url) {
  final uri = url == null ? null : Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return null;
  return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
}

/// „Zur Webseite“ mit Hinweis, falls sich kein Browser öffnet.
class SourceLink extends ConsumerStatefulWidget {
  const SourceLink({required this.uri, super.key});

  final Uri uri;

  @override
  ConsumerState<SourceLink> createState() => _SourceLinkState();
}

class _SourceLinkState extends ConsumerState<SourceLink> {
  var _failed = false;

  Future<void> _open() async {
    final opened = await ref.read(openLinkProvider)(widget.uri);
    if (mounted) setState(() => _failed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        // Der Text schließt links mit den Überschriften ab.
        Transform.translate(
          offset: const Offset(-4, 0),
          child: LinkButton(label: l10n.recipeOpenSource, onPressed: _open),
        ),
        if (_failed) Notice(message: l10n.recipeLinkFailed),
      ],
    );
  }
}
