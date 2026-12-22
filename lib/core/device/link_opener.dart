import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_opener.g.dart';

/// Öffnet eine Webseite im Browser; `false`, wenn das nicht geht.
typedef OpenLink = Future<bool> Function(Uri uri);

@Riverpod(keepAlive: true)
OpenLink openLink(Ref ref) => (uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
};
