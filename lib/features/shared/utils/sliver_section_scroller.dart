import 'package:material_ui/material_ui.dart';

/// Scrolls a lazily built [CustomScrollView] to sections identified by
/// [GlobalKey]s, stepping smoothly into range when a target sits outside the
/// active sliver cache extent.
class SliverSectionScroller {
  SliverSectionScroller({
    required this.scrollController,
    required this.sectionKeys,
    this.navbarOffset = 100.0,
  });

  final ScrollController scrollController;
  final List<GlobalKey> sectionKeys;
  final double navbarOffset;
  int _requestId = 0;

  double? _computeTargetOffset(GlobalKey key) {
    final keyContext = key.currentContext;
    if (keyContext == null || !scrollController.hasClients) return null;
    final box = keyContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;

    final position = box.localToGlobal(Offset.zero);
    return (scrollController.offset + position.dy - navbarOffset).clamp(
      0.0,
      scrollController.position.maxScrollExtent,
    );
  }

  Future<void> scrollToIndex(int index) async {
    if (index == 0) {
      _requestId++;
      if (!scrollController.hasClients) return;
      await scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      return;
    }
    if (index >= 0 && index < sectionKeys.length) {
      await scrollToKey(sectionKeys[index]);
    }
  }

  Future<void> scrollToKey(
    GlobalKey key, {
    bool Function()? isMounted,
  }) async {
    if (!scrollController.hasClients) return;
    final int requestId = ++_requestId;

    final double? immediateOffset = _computeTargetOffset(key);
    if (immediateOffset != null) {
      await scrollController.animateTo(
        immediateOffset,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
      return;
    }

    final int targetIndex = sectionKeys.indexOf(key);
    bool scrollDown = true;
    for (int i = 0; i < sectionKeys.length; i++) {
      if (sectionKeys[i].currentContext != null) {
        scrollDown = targetIndex > i;
        break;
      }
    }

    for (int attempt = 0; attempt < 20; attempt++) {
      if ((isMounted != null && !isMounted()) ||
          requestId != _requestId ||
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
}
