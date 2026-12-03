import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/features/about/screens/about_me.dart';
import 'package:portfolio/features/about/widgets/tech_i_use.dart';
import 'package:portfolio/features/contact/screens/contact_me.dart';
import 'package:portfolio/features/education/screens/education.dart';
import 'package:portfolio/features/experience/screens/experience.dart';
import 'package:portfolio/features/footer/screens/footer.dart';
import 'package:portfolio/features/hero/screens/hero_container.dart';

import 'package:portfolio/features/navbar/navbar.dart';
import 'package:portfolio/features/pinterest/screens/pinterest_section.dart';
import 'package:portfolio/features/projects/screens/projects.dart';
import 'package:portfolio/responsive/responsive.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final List<GlobalKey> sectionKeys = List.generate(5, (_) => GlobalKey());
  final ScrollController scrollController = ScrollController();

  bool _isExperienceExpanded = false;
  double? _experienceExpandedHeight;
  int _scrollRequestId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        PinterestSection.prefetch(context).catchError((_) {});
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  double? _computeTargetOffset(GlobalKey key) {
    final keyContext = key.currentContext;
    if (keyContext == null || !scrollController.hasClients) return null;
    final box = keyContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;

    final position = box.localToGlobal(Offset.zero);
    const double navbarOffset = 100.0; // Navbar height + margin padding
    return (scrollController.offset + position.dy - navbarOffset).clamp(
      0.0,
      scrollController.position.maxScrollExtent,
    );
  }

  Future<void> _scrollToSectionIndex(int index) async {
    if (index == 0) {
      _scrollRequestId++;
      if (!scrollController.hasClients) return;
      await scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      return;
    }
    if (index >= 0 && index < sectionKeys.length) {
      await scrollTo(sectionKeys[index]);
    }
  }

  Future<void> scrollTo(GlobalKey key) async {
    if (!scrollController.hasClients) return;
    final int requestId = ++_scrollRequestId;

    final double? immediateOffset = _computeTargetOffset(key);
    if (immediateOffset != null) {
      await scrollController.animateTo(
        immediateOffset,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
      return;
    }

    // Target section is outside the current sliver cacheExtent; scroll toward
    // it in smooth viewport-sized steps until it mounts, then settle cleanly.
    final int targetIndex = sectionKeys.indexOf(key);
    bool scrollDown = true;
    for (int i = 0; i < sectionKeys.length; i++) {
      if (sectionKeys[i].currentContext != null) {
        scrollDown = targetIndex > i;
        break;
      }
    }

    for (int attempt = 0; attempt < 20; attempt++) {
      if (!mounted ||
          requestId != _scrollRequestId ||
          !scrollController.hasClients) {
        return;
      }

      final double? targetOffset = _computeTargetOffset(key);
      if (targetOffset != null) {
        await scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
        return;
      }

      final position = scrollController.position;
      final double step = position.viewportDimension * 0.8;
      final double nextOffset = (scrollDown
              ? position.pixels + step
              : position.pixels - step)
          .clamp(0.0, position.maxScrollExtent);

      if ((nextOffset - position.pixels).abs() < 1.0) {
        return;
      }

      await scrollController.animateTo(
        nextOffset,
        duration: const Duration(milliseconds: 120),
        curve: Curves.linear,
      );
    }
  }

  Widget _buildDesktopExperienceAndProjects(double contentWidth) {
    final double normalProjectsWidth = (contentWidth - 20) / 2 - 48;
    final double expandedProjectsWidth = contentWidth - 48;

    const double expLeft = 0;
    const double expTop = 0;
    final double expWidth =
        _isExperienceExpanded ? contentWidth : (contentWidth - 20) / 2;

    final double expHeight;
    if (!_isExperienceExpanded) {
      expHeight = 520.0;
    } else {
      expHeight =
          _experienceExpandedHeight ??
          (contentWidth < 1100
              ? 560.0
              : contentWidth < 1300
              ? 500.0
              : 460.0);
    }

    final double projLeft =
        _isExperienceExpanded ? 0 : (contentWidth - 20) / 2 + 20;
    final double projTop = _isExperienceExpanded ? expHeight + 20 : 0;
    final double projWidth =
        _isExperienceExpanded ? contentWidth : (contentWidth - 20) / 2;
    const double projHeight = 520.0;

    final double totalHeight =
        _isExperienceExpanded ? expHeight + projHeight + 20 : 520.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            left: expLeft,
            top: expTop,
            width: expWidth,
            height: expHeight,
            child: ClipRect(
              child: RepaintBoundary(
                child: Experience(
                  key: sectionKeys[2],
                  isExpanded: _isExperienceExpanded,
                  forcedWidth: _isExperienceExpanded ? contentWidth : null,
                  onToggleExpand: () {
                    setState(() {
                      _isExperienceExpanded = !_isExperienceExpanded;
                      if (!_isExperienceExpanded) {
                        _experienceExpandedHeight = null;
                      }
                    });
                  },
                  onHeightMeasured: (height) {
                    if (_experienceExpandedHeight != height) {
                      setState(() {
                        _experienceExpandedHeight = height;
                      });
                    }
                  },
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            left: projLeft,
            top: projTop,
            width: projWidth,
            height: projHeight,
            child: ClipRect(
              child: RepaintBoundary(
                child: Projects(
                  key: sectionKeys[3],
                  forcedWidth:
                      _isExperienceExpanded
                          ? expandedProjectsWidth
                          : normalProjectsWidth,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeSection(
    BuildContext context,
    int index, {
    required bool isDesktopRow,
    required double contentWidth,
  }) {
    if (isDesktopRow) {
      return switch (index) {
        0 => SizedBox(height: 90, key: sectionKeys[0]), // Space for navbar
        1 => HeroSection(onViewWorkPressed: () => scrollTo(sectionKeys[3])),
        2 => SizedBox(height: AppConstants.spaceM, key: sectionKeys[1]),
        3 => AboutMe(onNavigate: scrollTo, contactKey: sectionKeys[4]),
        4 => const TechIUse(),
        5 => _buildDesktopExperienceAndProjects(contentWidth),
        6 => const Education(),
        7 => const PinterestSection(),
        8 => ContactMe(key: sectionKeys[4]),
        _ => const Footer(),
      };
    }

    return switch (index) {
      0 => SizedBox(height: 90, key: sectionKeys[0]), // Space for navbar
      1 => HeroSection(onViewWorkPressed: () => scrollTo(sectionKeys[3])),
      2 => SizedBox(height: AppConstants.spaceM, key: sectionKeys[1]),
      3 => AboutMe(onNavigate: scrollTo, contactKey: sectionKeys[4]),
      4 => const TechIUse(),
      5 => RepaintBoundary(
        child: AnimatedSize(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Experience(
            key: sectionKeys[2],
            isExpanded: _isExperienceExpanded,
            onToggleExpand: () {
              setState(() {
                _isExperienceExpanded = !_isExperienceExpanded;
              });
            },
          ),
        ),
      ),
      6 => RepaintBoundary(child: Projects(key: sectionKeys[3])),
      7 => const Education(),
      8 => const PinterestSection(),
      9 => ContactMe(key: sectionKeys[4]),
      _ => const Footer(),
    };
  }

  double padding = 60;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    padding = Responsive.padding(context);
    final bool isDesktopRow = screenWidth >= 1024;
    final double contentWidth = screenWidth - 2 * padding;
    final int sectionCount = isDesktopRow ? 10 : 11;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Lazily built scrollable content
          CustomScrollView(
            controller: scrollController,
            scrollCacheExtent: const ScrollCacheExtent.pixels(300.0),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: padding, vertical: 20),
                sliver: SliverList.builder(
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                  itemCount: sectionCount,
                  itemBuilder: (context, index) {
                    final Widget section = _buildHomeSection(
                      context,
                      index,
                      isDesktopRow: isDesktopRow,
                      contentWidth: contentWidth,
                    );
                    if (index == sectionCount - 1) {
                      return section;
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: section,
                    );
                  },
                ),
              ),
            ],
          ),
          // Fixed Navbar
          Positioned(
            top: 20,
            left: padding,
            right: padding,
            child: RepaintBoundary(
              child: Navbar(
                sectionKeys: sectionKeys,
                scrollController: scrollController,
                onSectionSelected: _scrollToSectionIndex,
                sections: [
                  "Home",
                  "About",
                  "Experience",
                  "Projects",
                  "Contact",
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
