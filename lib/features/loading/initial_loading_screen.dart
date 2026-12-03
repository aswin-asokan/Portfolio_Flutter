import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/assets/app_assets.dart';
import 'package:portfolio/core/constants/app_colors.dart';
import 'package:portfolio/core/constants/app_constants.dart';
import 'package:portfolio/features/shared/widgets/corner_highlight.dart';
import 'package:portfolio/features/shared/widgets/striped_loading_bar.dart';

class InitialLoadingScreen extends StatefulWidget {
  const InitialLoadingScreen({super.key, required this.child});

  final Widget child;

  static bool avoidLoadingScreen = false;

  @override
  State<InitialLoadingScreen> createState() => _InitialLoadingScreenState();
}

class _InitialLoadingScreenState extends State<InitialLoadingScreen> {
  bool _startedLoading = false;
  late bool _isLoaded;
  Object? _loadError;
  double _progress = 0;

  int get _assetCount => AppAssets.criticalImages.length;

  @override
  void initState() {
    super.initState();
    _isLoaded = InitialLoadingScreen.avoidLoadingScreen;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startedLoading) {
      _startedLoading = true;
      if (_isLoaded) {
        _loadAssetsInBackground();
      } else {
        _loadAssets();
      }
    }
  }

  ImageProvider _providerFor(AssetPreload asset) {
    return asset.cacheWidth != null
        ? ResizeImage(AssetImage(asset.path), width: asset.cacheWidth)
        : AssetImage(asset.path);
  }

  Future<void> _precacheInBatches(
    List<AssetPreload> assets, {
    VoidCallback? onItemDone,
  }) async {
    const int batchSize = 4;
    for (int i = 0; i < assets.length; i += batchSize) {
      if (!mounted) return;
      final int end =
          (i + batchSize < assets.length) ? i + batchSize : assets.length;
      final batch = assets.sublist(i, end);
      await Future.wait(
        batch.map((asset) async {
          if (!mounted) return;
          await precacheImage(_providerFor(asset), context);
          onItemDone?.call();
        }),
      );
    }
  }

  Future<void> _loadAssetsInBackground() async {
    try {
      await _precacheInBatches(AppAssets.criticalImages);
      InitialLoadingScreen.avoidLoadingScreen = true;
      _loadSecondaryAssets();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'initial asset preload background',
        ),
      );
    }
  }

  Future<void> _loadAssets() async {
    var loadedAssets = 0;

    void updateProgress() {
      loadedAssets++;
      if (!mounted) return;
      setState(() {
        _progress = loadedAssets / _assetCount;
      });
    }

    try {
      await _precacheInBatches(
        AppAssets.criticalImages,
        onItemDone: updateProgress,
      );

      // Allow time for the striped loading bar to animate to 100% (animation is 250ms)
      await Future.delayed(const Duration(milliseconds: 400));

      if (!mounted) return;
      setState(() {
        _progress = 1;
        _isLoaded = true;
      });

      InitialLoadingScreen.avoidLoadingScreen = true;

      _loadSecondaryAssets();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'initial asset preload',
        ),
      );

      if (!mounted) return;
      setState(() {
        _loadError = error;
      });
    }
  }

  Future<void> _loadSecondaryAssets() async {
    for (final asset in AppAssets.secondaryImages) {
      if (!mounted) return;
      precacheImage(_providerFor(asset), context).catchError((_) {});
    }
  }

  void _retry() {
    setState(() {
      _loadError = null;
      _progress = 0;
    });
    _loadAssets();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child:
          _isLoaded
              ? widget.child
              : _LoadingView(
                key: const ValueKey('initial-loading-screen'),
                progress: _progress,
                error: _loadError,
                onRetry: _retry,
              ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({
    super.key,
    required this.progress,
    required this.error,
    required this.onRetry,
  });

  final double progress;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final imageSize = MediaQuery.sizeOf(context).width.clamp(240.0, 750.0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  Theme.of(context).brightness == Brightness.dark
                      ? "assets/images/logo/dark_logo.png"
                      : "assets/images/logo/light_logo.png",
                  height: 60,
                  cacheWidth: 200,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
                const SizedBox(height: AppConstants.spaceM),
                Image.asset(
                  AppAssets.loadingImage,
                  width: imageSize,
                  cacheWidth: 800,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
                const SizedBox(height: AppConstants.spaceM),
                CornerHighlight(
                  corner: SparkleCorner.topRight,
                  color: AppColors.primaryPurpleDark,
                  child: Text("Loading awesome ideas..."),
                ),
                const SizedBox(height: AppConstants.spaceL),
                StripedLoadingBar(progress: progress),
                if (error != null) ...[
                  const SizedBox(height: AppConstants.spaceM),
                  Text(
                    'Could not load app assets.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppConstants.spaceS),
                  TextButton(onPressed: onRetry, child: const Text('Retry')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
