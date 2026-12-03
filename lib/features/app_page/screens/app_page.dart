import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/features/app_page/models/app_button_type.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:portfolio/features/app_page/models/app_info.dart';
import 'package:portfolio/features/app_page/models/info_model.dart';
import 'package:portfolio/features/app_page/models/project_info.dart';
import 'package:portfolio/features/app_page/widgets/about_app_section.dart';
import 'package:portfolio/features/app_page/widgets/about_project_section.dart';
import 'package:portfolio/features/app_page/widgets/app_page_header.dart';
import 'package:portfolio/features/app_page/widgets/app_ss_list.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';
import 'package:portfolio/features/navbar/navbar.dart';
import 'package:portfolio/features/footer/screens/footer.dart';
import 'package:portfolio/features/shared/utils/sliver_section_scroller.dart';
import 'package:portfolio/responsive/responsive.dart';

class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.githubUrl,
    required this.liveUrl,
    required this.shareLink,
    required this.buttonType,
    required this.devices,
    required this.screenshots,
    required this.aboutApp,
    required this.features,
    required this.futurePlan,
    required this.appInfo,
    required this.aboutProject,
    required this.challeges,
    required this.outcomes,
    required this.projectInfo,
  });

  final String title;
  final String subtitle;
  final String iconPath;
  final List<String> screenshots;

  // Link management params
  final String githubUrl;
  final String liveUrl;
  final String shareLink;
  final AppButtonType buttonType;

  final String aboutApp;
  final List<String> features;
  final List<String> futurePlan;
  final String aboutProject;
  final List<String> challeges;
  final List<String> outcomes;
  final AppAvailability devices;
  final AppInfo appInfo;
  final ProjectInfo projectInfo;
  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  final List<GlobalKey> sectionKeys = List.generate(5, (_) => GlobalKey());
  final ScrollController scrollController = ScrollController();
  late final List<InfoModel> appInfoItems, pjtinfoItems;
  late final SliverSectionScroller _sectionScroller;
  double padding = 60;

  @override
  void initState() {
    super.initState();
    appInfoItems = widget.appInfo.items;
    pjtinfoItems = widget.projectInfo.items;
    _sectionScroller = SliverSectionScroller(
      scrollController: scrollController,
      sectionKeys: sectionKeys,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheIcon();
    });
  }

  Future<void> _precacheIcon() async {
    if (kIsWeb) return;
    try {
      if (mounted && widget.iconPath.isNotEmpty) {
        await precacheImage(
          CachedNetworkImageProvider(
            widget.iconPath,
            maxWidth: kIsWeb ? null : 300,
          ),
          context,
          onError: (exception, stackTrace) {},
        ).catchError((_) {});
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void scrollTo(GlobalKey key) {
    _sectionScroller.scrollToKey(key, isMounted: () => mounted);
  }

  Widget _buildSection(BuildContext context, int index, double topSpacer) {
    return switch (index) {
      0 => SizedBox(height: topSpacer),
      1 => SizedBox(height: AppConstants.spaceXL, key: sectionKeys[0]),
      2 => AppPageHeader(
        title: widget.title,
        subTitle: widget.subtitle,
        buttonType: widget.buttonType,
        githubUrl: widget.githubUrl,
        liveUrl: widget.liveUrl,
        shareLink: widget.shareLink,
        device: widget.devices,
        imgPath: widget.iconPath,
      ),
      3 => SizedBox(height: AppConstants.spaceXL, key: sectionKeys[1]),
      4 => RepaintBoundary(child: AppSsList(images: widget.screenshots)),
      5 => SizedBox(height: AppConstants.spaceXL, key: sectionKeys[2]),
      6 => AboutAppSection(
        about: widget.aboutApp,
        features: widget.features,
        futurePlans: widget.futurePlan,
        infoItems: appInfoItems,
      ),
      7 => SizedBox(height: AppConstants.spaceXL, key: sectionKeys[3]),
      8 => AboutProjectSection(
        about: widget.aboutProject,
        challenges: widget.challeges,
        outcomes: widget.outcomes,
        infoItems: pjtinfoItems,
      ),
      9 => const SizedBox(height: AppConstants.spaceXL),
      _ => const Footer(),
    };
  }

  @override
  Widget build(BuildContext context) {
    padding = Responsive.padding(context);
    final double topSpacer =
        Responsive.isMobile(context) || Responsive.isSmallTablet(context)
        ? 85
        : 70;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          CustomScrollView(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            scrollCacheExtent: const ScrollCacheExtent.pixels(300.0),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: 15,
                ),
                sliver: SliverList.builder(
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                  itemCount: 11,
                  itemBuilder: (context, index) =>
                      _buildSection(context, index, topSpacer),
                ),
              ),
            ],
          ),
          Positioned(
            top: 20,
            left: padding,
            right: padding,
            child: RepaintBoundary(
              child: Navbar(
                sectionKeys: sectionKeys,
                scrollController: scrollController,
                onSectionSelected: _sectionScroller.scrollToIndex,
                sections: [
                  "Overview",
                  "Screenshots",
                  "About App",
                  "About Project",
                ],
                isBackEnabled: true,
                backUrl: '/home',
                showLetsTalk: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
