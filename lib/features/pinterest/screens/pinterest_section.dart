import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:portfolio/core/constants/app_colors.dart';
import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/features/shared/extension/theme_extension.dart';
import 'package:portfolio/features/shared/widgets/corner_star.dart';
import 'package:portfolio/features/shared/widgets/custom_button.dart';

import 'package:simple_icons/simple_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PinterestPin {
  final String title;
  final String link;
  final String imageUrl;
  final String pubDate;

  PinterestPin({
    required this.title,
    required this.link,
    required this.imageUrl,
    required this.pubDate,
  });

  factory PinterestPin.fromJson(Map<String, dynamic> json) {
    return PinterestPin(
      title: json['title'] ?? '',
      link: json['link'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      pubDate: json['pubDate'] ?? '',
    );
  }
}

class PinterestSection extends StatefulWidget {
  const PinterestSection({super.key});

  /// Pre-fetches the Pinterest JSON feed and gently pre-decodes the visible
  /// pin thumbnails in small batches so scrolling into this section on iOS
  /// does not trigger a burst of simultaneous image decodes.
  static Future<void> prefetch(BuildContext context) {
    return _PinterestSectionState.prefetch(context);
  }

  @visibleForTesting
  static void resetCacheForTest() {
    _PinterestSectionState.resetCacheForTest();
  }

  @visibleForTesting
  static Uri? parseHttpUriForTest(String urlString) {
    return _PinterestSectionState._parseHttpUri(urlString);
  }

  @override
  State<PinterestSection> createState() => _PinterestSectionState();
}

class _PinterestSectionState extends State<PinterestSection> {
  static List<PinterestPin>? _cachedPins;
  static bool _imagesPreloaded = false;
  static Future<void>? _inFlightPrefetch;

  static void resetCacheForTest() {
    _cachedPins = null;
    _imagesPreloaded = false;
    _inFlightPrefetch = null;
  }

  final String _pinterestUrl = "https://pin.it/416Oj6Tmc";
  List<PinterestPin> _pins = [];
  bool _isLoading = true;
  String? _errorMessage;

  static Uri? _parseHttpUri(String urlString) {
    if (urlString.isEmpty) return null;
    final uri = Uri.tryParse(urlString.trim());
    if (uri == null || !uri.hasAuthority) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }

  static ImageProvider? _pinImageProvider(String imageUrl) {
    final validUri = _parseHttpUri(imageUrl);
    if (validUri == null) return null;
    if (kIsWeb) {
      return ResizeImage(
        NetworkImage(
          "https://cors-anywhere-azure.vercel.app/api/image?url=${Uri.encodeComponent(validUri.toString())}",
        ),
        width: 300,
      );
    }
    return CachedNetworkImageProvider(validUri.toString(), maxWidth: 300);
  }

  static Future<void> prefetch(BuildContext context) {
    if (_cachedPins != null && _imagesPreloaded) {
      return Future<void>.value();
    }
    if (_inFlightPrefetch != null) {
      return _inFlightPrefetch!;
    }
    final Future<void> future = _fetchAndPreload(context);
    _inFlightPrefetch = future.whenComplete(() {
      _inFlightPrefetch = null;
    });
    return _inFlightPrefetch!;
  }

  static Future<void> _fetchAndPreload(BuildContext context) async {
    List<PinterestPin> pins;
    if (_cachedPins != null) {
      pins = _cachedPins!;
    } else {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );
      try {
        final response = await dio.get(
          'https://cors-anywhere-azure.vercel.app/api/pinterest',
        );
        if (response.statusCode == 200 && response.data is List) {
          final List<dynamic> data = response.data as List<dynamic>;
          pins =
              data
                  .whereType<Map>()
                  .map(
                    (json) =>
                        PinterestPin.fromJson(Map<String, dynamic>.from(json)),
                  )
                  .toList();
          _cachedPins = pins;
        } else {
          throw Exception('Failed to load pins');
        }
      } finally {
        dio.close();
      }
    }

    if (!_imagesPreloaded && context.mounted) {
      final providers =
          pins
              .take(10)
              .map((pin) => _pinImageProvider(pin.imageUrl))
              .whereType<ImageProvider>()
              .toList();

      const int batchSize = 2;
      for (int i = 0; i < providers.length; i += batchSize) {
        if (!context.mounted) return;
        final int end =
            (i + batchSize < providers.length) ? i + batchSize : providers.length;
        final batch = providers.sublist(i, end);
        await Future.wait(
          batch.map((provider) async {
            if (!context.mounted) return;
            try {
              await precacheImage(
                provider,
                context,
                onError: (_, _) {},
              ).timeout(const Duration(seconds: 6));
            } catch (_) {}
          }),
        );
        if (end < providers.length) {
          await Future.delayed(const Duration(milliseconds: 24));
        }
      }
      _imagesPreloaded = true;
    }
  }

  @override
  void initState() {
    super.initState();
    if (_cachedPins != null && _imagesPreloaded) {
      _pins = _cachedPins!;
      _isLoading = false;
    } else {
      _ensureLoaded();
    }
  }

  Future<void> _ensureLoaded({bool forceRefresh = false}) async {
    if (forceRefresh) {
      _cachedPins = null;
      _imagesPreloaded = false;
      _inFlightPrefetch = null;
    }
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      await prefetch(context);
      if (mounted) {
        setState(() {
          _pins = _cachedPins ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _launchPinterest() async {
    final url = Uri.parse(_pinterestUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _launchPin(String urlString) async {
    final url = _parseHttpUri(urlString);
    if (url == null) return;
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final double width = MediaQuery.sizeOf(context).width;
    final bool isDesktopLayout =
        width >= AppConstants.pinterestDesktopBreakpoint;
    final bool isMobileLayout = width < AppConstants.pinterestMobileBreakpoint;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.getLavenderBg(context),
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        border: Border.all(
          color:
              isDark
                  ? AppColors.primaryPurpleDark.withValues(alpha: 0.2)
                  : AppColors.primaryPurple.withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!isMobileLayout) {
            final double mockupColumnWidth =
                constraints.maxWidth * (isDesktopLayout ? 0.32 : 0.45);
            final double mockupWidth = (mockupColumnWidth - AppConstants.spaceM)
                .clamp(
                  AppConstants.pinterestMockupWidthMin,
                  AppConstants.pinterestMockupWidthMax,
                );

            return _buildHorizontalLayout(
              context,
              isDark,
              isDesktop: isDesktopLayout,
              mockupWidth: mockupWidth,
            );
          } else {
            return _buildStackedLayout(context, isDark, isMobileLayout);
          }
        },
      ),
    );
  }

  Widget _buildHorizontalLayout(
    BuildContext context,
    bool isDark, {
    required bool isDesktop,
    required double mockupWidth,
  }) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double leftPadding =
        screenWidth < AppConstants.pinterestResponsiveTitleBreakpoint
            ? AppConstants.pinterestPaddingLeftSmall
            : AppConstants.pinterestPaddingLeftLarge;
    final double rightPadding =
        screenWidth < AppConstants.pinterestResponsiveTitleBreakpoint
            ? AppConstants.pinterestPaddingRightSmall
            : AppConstants.pinterestPaddingRightLarge;
    final double titleFontSize =
        screenWidth < AppConstants.pinterestResponsiveTitleBreakpoint
            ? AppConstants.pinterestTitleFontSizeTablet
            : AppConstants.pinterestTitleFontSizeDesktop;
    final double descFontSize =
        screenWidth < AppConstants.pinterestResponsiveTitleBreakpoint
            ? AppConstants.pinterestDescFontSizeTablet
            : AppConstants.pinterestDescFontSizeDesktop;

    return SizedBox(
      height: AppConstants.pinterestMockupHeightHorizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left text content
          Expanded(
            flex: isDesktop ? 38 : 55,
            child: Padding(
              padding: EdgeInsets.fromLTRB(leftPadding, 16, rightPadding, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CornerStars(
                    position: StarPosition.topRight,
                    child: Text(
                      "My Art & Crafts",
                      style: context.textTheme.labelLarge!.copyWith(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getTitleText(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceM),
                  Text(
                    "A little corner of my world where ideas take shape beyond the screen. Sketches, illustrations, and handmade things I love creating.",
                    style: context.textTheme.bodySmall!.copyWith(
                      color: AppColors.getDescriptionText(context),
                      fontSize: descFontSize,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceL),
                  CustomButton.filled(
                    color: isDark ? AppColors.white : AppColors.darkButton,
                    textColor: isDark ? AppColors.black : AppColors.white,
                    label: "Explore on Pinterest",
                    prefixIcon: Icon(
                      SimpleIcons.pinterest,
                      size: AppConstants.pinterestIconSize,
                      color: isDark ? AppColors.black : AppColors.white,
                    ),
                    onPress: _launchPinterest,
                  ),
                ],
              ),
            ),
          ),

          // Combined Middle & Right area
          Expanded(
            flex: isDesktop ? 62 : 45,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (!isDesktop) {
                  // Tablet layout (Middle mockup only)
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: -20,
                        bottom: -20,
                        width: mockupWidth,
                        child: _buildTabletMockup(
                          context,
                          isDark,
                          bottomOffset: 20.0,
                        ),
                      ),
                    ],
                  );
                } else {
                  // Desktop layout: character placed relative to the phone mockup frame
                  final double totalWidth = constraints.maxWidth;
                  final double middleWidth = totalWidth * (32 / 62);
                  final double mockupLeft = (middleWidth - mockupWidth) / 2;

                  // Position the character so that the left edge of the image is close to/overlaps the mockup slightly
                  final double characterLeft = mockupLeft + mockupWidth + 60;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Layer 1: Character (Behind mockup for safety)
                      Positioned(
                        left: characterLeft,
                        bottom: 15,
                        height: 270,
                        child: Image.asset(
                          "assets/images/pinterest/pin_img.webp",
                          cacheWidth: 600,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomRight,
                          filterQuality: FilterQuality.medium,
                          gaplessPlayback: true,
                        ),
                      ),
                      // Layer 2: Phone Mockup (On top of character)
                      Positioned(
                        left: mockupLeft,
                        top: -20,
                        bottom: -20,
                        width: mockupWidth,
                        child: _buildTabletMockup(
                          context,
                          isDark,
                          bottomOffset: 20.0,
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStackedLayout(BuildContext context, bool isDark, bool isMobile) {
    final double deviceWidth =
        isMobile
            ? AppConstants.pinterestDeviceWidthMobile
            : AppConstants.pinterestDeviceWidthTablet;
    final double deviceHeight =
        isMobile
            ? AppConstants.pinterestDeviceHeightMobile
            : AppConstants.pinterestDeviceHeightTablet;
    final double hiddenBottom = isMobile ? deviceHeight * 0.25 : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? AppConstants.spaceL : AppConstants.spaceXL + 8.0,
        AppConstants.spaceXL,
        isMobile ? AppConstants.spaceL : AppConstants.spaceXL + 8.0,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CornerStars(
            position: StarPosition.topRight,
            child: Text(
              "My Art & Crafts",
              style: context.textTheme.labelLarge!.copyWith(
                fontSize: AppConstants.pinterestTitleFontSizeMobile,
                fontWeight: FontWeight.bold,
                color: AppColors.getTitleText(context),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spaceM),
          Text(
            "A little corner of my world where ideas take shape beyond the screen. Sketches, illustrations, and handmade things I love creating.",
            style: context.textTheme.bodySmall!.copyWith(
              color: AppColors.getDescriptionText(context),
              fontSize: AppConstants.pinterestDescFontSizeMobile,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppConstants.techSectionPadding),
          CustomButton.filled(
            color: isDark ? AppColors.white : AppColors.darkButton,
            textColor: isDark ? AppColors.black : AppColors.white,
            label: "Explore on Pinterest",
            prefixIcon: Icon(
              SimpleIcons.pinterest,
              size: AppConstants.pinterestIconSize,
              color: isDark ? AppColors.black : AppColors.white,
            ),
            onPress: _launchPinterest,
          ),
          const SizedBox(height: AppConstants.spaceXL),
          Center(
            child: SizedBox(
              width: deviceWidth,
              height: deviceHeight - hiddenBottom,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: deviceHeight,
                    child: _buildTabletMockup(
                      context,
                      isDark,
                      bottomOffset: hiddenBottom - 14.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletMockup(
    BuildContext context,
    bool isDark, {
    double bottomOffset = 0.0,
  }) {
    final buttonColor = AppColors.getMockupButton(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Volume buttons
        Positioned(
          left: -5,
          top: 120,
          child: _sideButton(
            height: AppConstants.pinterestMockupButtonHeight,
            color: buttonColor,
          ),
        ),
        Positioned(
          left: -5,
          top: 170,
          child: _sideButton(
            height: AppConstants.pinterestMockupButtonHeight,
            color: buttonColor,
          ),
        ),

        // Power button
        Positioned(
          right: -5,
          top: 120,
          child: _sideButton(
            height: AppConstants.pinterestMockupButtonHeight,
            color: buttonColor,
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: AppColors.getMockupDeviceBg(context),
            borderRadius: BorderRadius.circular(
              AppConstants.pinterestMockupBorderRadius,
            ),
            border: Border.all(
              color: AppColors.getMockupDeviceBorder(context),
              width: AppConstants.pinterestMockupBorderWidth,
            ),
            boxShadow: [
              if (MediaQuery.sizeOf(context).width >= AppConstants.pinterestMobileBreakpoint)
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: AppConstants.spaceS),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                AppConstants.pinterestMockupInnerRadius,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child:
                          _isLoading
                              ? KeyedSubtree(
                                key: const ValueKey('pinterest-placeholder'),
                                child: _buildPinterestPlaceholder(
                                  context,
                                  isDark,
                                ),
                              )
                              : _errorMessage != null
                              ? KeyedSubtree(
                                key: const ValueKey('pinterest-error'),
                                child: _buildErrorWidget(
                                  context,
                                  isDark,
                                  _errorMessage!,
                                  () => _ensureLoaded(forceRefresh: true),
                                ),
                              )
                              : KeyedSubtree(
                                key: const ValueKey('pinterest-feed'),
                                child: _buildPinterestFeed(context, isDark),
                              ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.getMockupDeviceBg(
                              context,
                            ).withValues(alpha: 0.0),
                            AppColors.getMockupDeviceBg(
                              context,
                            ).withValues(alpha: 0.85),
                            AppColors.getMockupDeviceBg(context),
                          ],
                          stops: const [0.0, 0.35, 1.0],
                        ),
                      ),
                      padding: EdgeInsets.only(
                        top: AppConstants.spaceM,
                        bottom: AppConstants.spaceS + bottomOffset,
                      ),
                      child: Center(
                        child: InkWell(
                          onTap: _launchPinterest,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusS,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spaceM,
                              vertical: AppConstants.spaceXS + 2.0,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Visit Profile, View All",
                                  style: context.textTheme.bodySmall!.copyWith(
                                    color: const Color(0xFFE60023),
                                    fontWeight: FontWeight.bold,
                                    fontSize: AppConstants.fontS,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(width: AppConstants.spaceXS),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Color(0xFFE60023),
                                  size: AppConstants.fontXS,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sideButton({required double height, required Color color}) {
    return Container(
      width: 5,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildPinterestPlaceholder(BuildContext context, bool isDark) {
    final double skeletonAlpha = isDark ? 0.035 : 0.05;
    final bool showShadow =
        MediaQuery.sizeOf(context).width >=
        AppConstants.pinterestMobileBreakpoint;

    return Container(
      color: isDark ? const Color(0xFF13131A) : const Color(0xFFFAFAFA),
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          // Masonry skeleton grid representation
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _skeletonCard(height: 80, alpha: skeletonAlpha),
                        const SizedBox(height: 8),
                        _skeletonCard(height: 120, alpha: skeletonAlpha),
                        const SizedBox(height: 8),
                        _skeletonCard(height: 70, alpha: skeletonAlpha),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      children: [
                        _skeletonCard(height: 110, alpha: skeletonAlpha),
                        const SizedBox(height: 8),
                        _skeletonCard(height: 70, alpha: skeletonAlpha),
                        const SizedBox(height: 8),
                        _skeletonCard(height: 100, alpha: skeletonAlpha),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Central interactive prompt
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                ),
                boxShadow:
                    showShadow
                        ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                        : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE60023),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      SimpleIcons.pinterest,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Art & Crafts",
                    style: context.textTheme.bodySmall!.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getTitleText(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Feed Loading",
                    style: context.textTheme.bodySmall!.copyWith(
                      fontSize: 9,
                      color: AppColors.getDescriptionText(context).withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinterestFeed(BuildContext context, bool isDark) {
    if (_pins.isEmpty) {
      return Center(
        child: Text(
          "No pins found",
          style: context.textTheme.bodySmall!.copyWith(
            color: AppColors.getDescriptionText(context),
            fontSize: 11,
          ),
        ),
      );
    }

    final displayPins = _pins.take(10).toList();
    final List<PinterestPin> leftColumn = [];
    final List<PinterestPin> middleColumn = [];
    final List<PinterestPin> rightColumn = [];
    for (int i = 0; i < displayPins.length; i++) {
      if (i % 3 == 0) {
        leftColumn.add(displayPins[i]);
      } else if (i % 3 == 1) {
        middleColumn.add(displayPins[i]);
      } else {
        rightColumn.add(displayPins[i]);
      }
    }

    return Container(
      color: isDark ? const Color(0xFF13131A) : const Color(0xFFFAFAFA),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 8.0),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.black12,
                      width: 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: const Image(
                    image: AssetImage("assets/icons/char_icon.webp"),
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "ArtMyDay",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
          // Pins Grid
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 80.0), // Padding-bottom to avoid overlap with bottom overlay
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: leftColumn.map((pin) => _buildPinCard(context, pin, isDark)).toList(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      children: middleColumn.map((pin) => _buildPinCard(context, pin, isDark)).toList(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      children: rightColumn.map((pin) => _buildPinCard(context, pin, isDark)).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinCard(BuildContext context, PinterestPin pin, bool isDark) {
    final Uri? validImageUri = _parseHttpUri(pin.imageUrl);
    final Widget brokenImageFallback = Container(
      height: 80,
      color: isDark ? const Color(0xFF22222E) : const Color(0xFFEEEEEE),
      child: const Icon(Icons.broken_image, size: 16, color: Colors.grey),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _launchPin(pin.link),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child:
                validImageUri == null
                    ? brokenImageFallback
                    : kIsWeb
                    ? Image.network(
                      "https://cors-anywhere-azure.vercel.app/api/image?url=${Uri.encodeComponent(validImageUri.toString())}",
                      cacheWidth: 300,
                      fit: BoxFit.cover,
                      frameBuilder: (
                        context,
                        child,
                        frame,
                        wasSynchronouslyLoaded,
                      ) {
                        if (wasSynchronouslyLoaded) return child;
                        return frame != null ? child : _skeletonCard(height: 80);
                      },
                      errorBuilder:
                          (context, error, stackTrace) => brokenImageFallback,
                    )
                    : CachedNetworkImage(
                      imageUrl: validImageUri.toString(),
                      memCacheWidth: 300,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _skeletonCard(height: 80),
                      errorWidget: (context, url, error) => brokenImageFallback,
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(
    BuildContext context,
    bool isDark,
    String message,
    VoidCallback onRetry,
  ) {
    return Container(
      color: isDark ? const Color(0xFF13131A) : const Color(0xFFFAFAFA),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: isDark ? Colors.red[300] : Colors.red[600],
              size: 28,
            ),
            const SizedBox(height: 10),
            Text(
              "Failed to load pins",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.getTitleText(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE60023),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text("Retry", style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeletonCard({required double height, double alpha = 0.4}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

