import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:portfolio/features/shared/widgets/shimmer_placeholder.dart';

class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.path,
    required this.radius,
    required this.height,
  });
  final String path;
  final double radius;
  final double height;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: kIsWeb
          ? Image.network(
              path,
              cacheWidth: 250,
              height: height,
              width: height,
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) return child;
                return frame != null
                    ? child
                    : ShimmerPlaceholder(
                        width: height,
                        height: height,
                        borderRadius: radius,
                      );
              },
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey.shade300,
                width: height,
                height: height,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image),
              ),
            )
          : CachedNetworkImage(
              imageUrl: path,
              memCacheWidth: 400,
              height: height,
              width: height,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 1200),
              fadeOutDuration: const Duration(milliseconds: 800),
              placeholder: (context, url) => ShimmerPlaceholder(
                width: height,
                height: height,
                borderRadius: radius,
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey.shade300,
                width: height,
                height: height,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image),
              ),
            ),
    );
  }
}
