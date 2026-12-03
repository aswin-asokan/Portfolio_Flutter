import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:portfolio/core/constants/app_colors.dart';
import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/shared/extension/theme_extension.dart';
import 'package:portfolio/features/shared/project_list/featured_projects.dart';
import 'package:portfolio/features/shared/widgets/shimmer_placeholder.dart';
import 'package:simple_icons/simple_icons.dart';

class Projects extends StatefulWidget {
  final double? forcedWidth;
  const Projects({super.key, this.forcedWidth});

  @override
  State<Projects> createState() => _ProjectsState();
}

class _ProjectsState extends State<Projects> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheProjectImages();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollLeft() {
    if (!_scrollController.hasClients) return;
    final double target = (_scrollController.offset - 266.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollRight() {
    if (!_scrollController.hasClients) return;
    final double target = (_scrollController.offset + 266.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _precacheProjectImages() async {
    if (kIsWeb) return;
    try {
      final List<String> imageUrls = [];
      for (final app in featuredProjects) {
        if (app.screenshots.isNotEmpty) {
          imageUrls.add(app.screenshots[0]);
        }
        imageUrls.add(app.bannerPath);
      }

      for (final url in imageUrls) {
        if (!mounted) return;
        await precacheImage(
          CachedNetworkImageProvider(url, maxWidth: kIsWeb ? null : 800),
          context,
          onError: (exception, stackTrace) {},
        ).catchError((_) {});
        await Future.delayed(const Duration(milliseconds: 50));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spaceL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.radius15),
        color: context.colorScheme.surface,
        border: Border.all(
          color: AppColors.getBorder(context),
          width: AppConstants.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Featured",
                    style: context.textTheme.labelLarge!.copyWith(
                      fontSize: AppConstants.sectionTitleFontSize,
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceXS),
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: Transform.rotate(
                      angle: 0.3,
                      child: const Icon(
                        SimpleIcons.rocket,
                        color: SimpleIconColors.rocket,
                        size: AppConstants.iconSizeM,
                      ),
                    ),
                  ),
                ],
              ),
              // Interactive View All text button
              TextButton(
                onPressed: () {
                  context.go('/home/projects');
                },
                child: Text(
                  "View All →",
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.getSubtitleText(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (widget.forcedWidth != null)
            Expanded(child: _buildCardsContainer(context))
          else
            _buildCardsContainer(context),
        ],
      ),
    );
  }

  Widget _buildCardsContainer(BuildContext context) {
    final Widget content =
        widget.forcedWidth != null
            ? _buildCardsRow(context, widget.forcedWidth!)
            : LayoutBuilder(
              builder:
                  (context, constraints) =>
                      _buildCardsRow(context, constraints.maxWidth),
            );

    return Stack(
      fit: StackFit.passthrough,
      children: [
        content,

        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Center(
            child: _ScrollButton(
              icon: Icons.chevron_left,
              onPressed: _scrollLeft,
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Center(
            child: _ScrollButton(
              icon: Icons.chevron_right,
              onPressed: _scrollRight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardsRow(BuildContext context, double availableWidth) {
    final double spacing = 16.0;
    final double cardWidth = 250.0;

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: spacing,
          children: [
            for (int i = 0; i < featuredProjects.length; i++)
              _ProjectCard(
                app: featuredProjects[i],
                index: i,
                width: cardWidth,
              ),
            SizedBox(width: spacing),
          ],
        ),
      ),
    );
  }
}

class _ScrollButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _ScrollButton({required this.icon, required this.onPressed});

  @override
  State<_ScrollButton> createState() => _ScrollButtonState();
}

class _ScrollButtonState extends State<_ScrollButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color:
              _isHovered
                  ? context.colorScheme.primaryContainer
                  : context.colorScheme.surface.withValues(alpha: 0.8),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          onPressed: widget.onPressed,
          icon: Icon(
            widget.icon,
            color:
                _isHovered
                    ? context.colorScheme.onPrimaryContainer
                    : context.colorScheme.onSurface,
          ),
          iconSize: 24,
        ),
      ),
    );
  }
}

class ProjectTheme {
  final Color bgColor;
  final Color borderColor;

  ProjectTheme({required this.bgColor, required this.borderColor});
}

ProjectTheme _getProjectTheme(BuildContext context, int index) {
  final int colorIndex = index % 3;

  if (colorIndex == 0) {
    // Lavender
    return ProjectTheme(
      bgColor: AppColors.getLavenderBg(context),
      borderColor: AppColors.getLavenderBorder(context),
    );
  } else if (colorIndex == 1) {
    // Mint/Green
    return ProjectTheme(
      bgColor: AppColors.getMintBg(context),
      borderColor: AppColors.getGreenBorder(context),
    );
  } else {
    // Orange/Yellow
    return ProjectTheme(
      bgColor: AppColors.getOrangeBg(context),
      borderColor: AppColors.getOrangeBorder(context),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final AppModel app;
  final int index;
  final double width;

  const _ProjectCard({
    required this.app,
    required this.index,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = _getProjectTheme(context, index);
    final String cleanTitle = app.title.replaceAll("Trelza ", "");

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          context.go('/home/projects/${app.id}');
        },
        child: Container(
          width: width,
          height: 380,
          decoration: BoxDecoration(
            color: theme.bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.borderColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Image (extends to top/left/right edges)
              AspectRatio(
                aspectRatio: 1.2,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(11),
                    topRight: Radius.circular(11),
                  ),
                  child:
                      kIsWeb
                          ? Image.network(
                            app.bannerPath,
                            cacheWidth: 500,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            frameBuilder: (
                              context,
                              child,
                              frame,
                              wasSynchronouslyLoaded,
                            ) {
                              if (wasSynchronouslyLoaded) return child;
                              return frame != null
                                  ? child
                                  : const ShimmerPlaceholder();
                            },
                            errorBuilder:
                                (context, error, stackTrace) => Container(
                                  color: Colors.grey.shade200,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Symbols.phone_iphone,
                                    color: Colors.grey,
                                    size: 24,
                                  ),
                                ),
                          )
                          : CachedNetworkImage(
                            imageUrl: app.bannerPath,
                            memCacheWidth: 500,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            placeholder:
                                (context, url) => const ShimmerPlaceholder(),
                            errorWidget:
                                (context, url, error) => Container(
                                  color: Colors.grey.shade200,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Symbols.phone_iphone,
                                    color: Colors.grey,
                                    size: 24,
                                  ),
                                ),
                          ),
                ),
              ),
              // 2. Padding wrapper for text and arrow
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        cleanTitle,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: context.colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Description
                      Text(
                        app.homeSummary,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.getDescriptionText(context),
                          fontSize: 13,
                          height: 1.3,
                        ),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      // Arrow Icon
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Icon(
                          Symbols.arrow_outward,
                          size: 20,
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
