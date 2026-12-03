import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/shared/widgets/toast.dart';
import 'package:url_launcher/url_launcher.dart';

/// Parses [urlString] into a safe external [Uri], allowing only `https`/`http`
/// URIs with a non-empty host (and `mailto:` when [allowMailto] is `true`).
Uri? parseSafeExternalUri(String urlString, {bool allowMailto = false}) {
  final trimmed = urlString.trim();
  if (trimmed.isEmpty) return null;

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;

  if (uri.scheme == 'https' || uri.scheme == 'http') {
    return uri.host.isNotEmpty ? uri : null;
  }

  if (allowMailto && uri.scheme == 'mailto') {
    return (uri.path.isNotEmpty || uri.query.isNotEmpty) ? uri : null;
  }

  return null;
}

/// Validates and launches [urlString] externally, showing a toast via [context]
/// when the URL is invalid or cannot be opened.
Future<bool> launchExternalUrl(
  BuildContext context,
  String urlString, {
  LaunchMode mode = LaunchMode.platformDefault,
  bool allowMailto = false,
  String failureMessage = 'Could not open link',
  @visibleForTesting Future<bool> Function(Uri uri)? canLaunchFn,
  @visibleForTesting
  Future<bool> Function(Uri uri, {LaunchMode mode})? launchFn,
}) async {
  final uri = parseSafeExternalUri(urlString, allowMailto: allowMailto);
  if (uri == null) {
    _showFailureToast(context, failureMessage);
    return false;
  }

  try {
    final canOpen = await (canLaunchFn ?? canLaunchUrl)(uri);
    if (!canOpen) {
      if (context.mounted) {
        _showFailureToast(context, failureMessage);
      }
      return false;
    }

    final launched = await (launchFn ?? launchUrl)(uri, mode: mode);
    if (!launched && context.mounted) {
      _showFailureToast(context, failureMessage);
    }
    return launched;
  } catch (e) {
    debugPrint('Could not launch $urlString: $e');
    if (context.mounted) {
      _showFailureToast(context, failureMessage);
    }
    return false;
  }
}

void _showFailureToast(BuildContext context, String message) {
  if (!context.mounted) return;
  if (Overlay.maybeOf(context) != null) {
    showToast(context, message);
  }
}
