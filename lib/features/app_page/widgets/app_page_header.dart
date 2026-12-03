import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/app_page/models/app_button_type.dart';
import 'package:portfolio/features/app_page/widgets/app_button.dart';
import 'package:portfolio/features/app_page/widgets/app_icon.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';
import 'package:portfolio/features/shared/extension/theme_extension.dart';
import 'package:portfolio/responsive/responsive.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    required this.subTitle,
    required this.buttonType,
    required this.githubUrl,
    required this.liveUrl,
    required this.shareLink,
    required this.device,
    required this.imgPath,
  });

  final String title;
  final String subTitle;

  // Link management params
  final AppButtonType buttonType;
  final String githubUrl;
  final String liveUrl;
  final String shareLink;

  final AppAvailability device;
  final String imgPath;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 15,
      children: [
        if (!Responsive.isMobile(context))
          _AppIconWithShadow(path: imgPath, size: 140, radius: 20),
        Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 16,
              children: [
                if (Responsive.isMobile(context))
                  _AppIconWithShadow(path: imgPath, size: 50, radius: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth:
                        Responsive.isMobile(context) ||
                                Responsive.isSmallTablet(context)
                            ? MediaQuery.sizeOf(context).width - 150
                            : 500,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium!.copyWith(
                          fontSize: 30,
                        ),
                      ),
                      Text(
                        subTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.displaySmall!.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w100,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppButton(
              buttonType: buttonType,
              githubUrl: githubUrl,
              liveUrl: liveUrl,
              shareLink: shareLink,
              path: imgPath,
              title: title,
            ),
            SupportedDevice(device: device),
          ],
        ),
      ],
    );
  }
}

class _AppIconWithShadow extends StatelessWidget {
  const _AppIconWithShadow({
    required this.path,
    required this.size,
    required this.radius,
  });

  final String path;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: AppIcon(path: path, radius: radius, height: size),
      ),
    );
  }
}
