import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/app_page/widgets/share_buttons_row.dart';
import 'package:portfolio/features/app_page/widgets/app_icon.dart';
import 'package:portfolio/features/app_page/widgets/clipboard_field.dart';
import 'package:portfolio/features/shared/extension/theme_extension.dart';

Future<void> dialogBuilder(
  BuildContext context,
  String title,
  String path,
  String link,
) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: context.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.all(20),
        content: _ShareDialogContent(
          title: title,
          path: path,
          link: link,
        ),
      );
    },
  );
}

class _ShareDialogContent extends StatefulWidget {
  const _ShareDialogContent({
    required this.title,
    required this.path,
    required this.link,
  });

  final String title;
  final String path;
  final String link;

  @override
  State<_ShareDialogContent> createState() => _ShareDialogContentState();
}

class _ShareDialogContentState extends State<_ShareDialogContent> {
  late final TextEditingController _copyController;

  @override
  void initState() {
    super.initState();
    _copyController = TextEditingController(text: widget.link);
  }

  @override
  void dispose() {
    _copyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Row(
            spacing: 15,
            children: [
              AppIcon(path: widget.path, radius: 8, height: 50),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                    Text(
                      "Share this project",
                      style: context.textTheme.displaySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShareButtonsRow(link: widget.link),
          ClipboardField(controller: _copyController),
        ],
      ),
    );
  }
}
