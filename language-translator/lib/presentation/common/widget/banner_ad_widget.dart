import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    this.adSize = AdSize.mediumRectangle,
    this.padding,
    this.useAdaptiveSize = false,
  });

  /// Default:
  /// 300 x 250 Medium Rectangle
  ///
  /// Other possible values:
  /// - AdSize.banner
  /// - AdSize.largeBanner
  /// - AdSize.fullBanner
  final AdSize adSize;

  final EdgeInsets? padding;

  /// When true, the ad width is calculated from the actual
  /// available width of the parent.
  ///
  /// This should only be used for banner-style ads.
  final bool useAdaptiveSize;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;

  bool _isLoaded = false;
  bool _isLoading = false;

  AdSize? _adSize;

  late final GlobalViewModel _globalViewModel;

  @override
  void initState() {
    super.initState();

    _globalViewModel = context.read<GlobalViewModel>();

    if (_globalViewModel.state.isAdmobReady && !_globalViewModel.state.isPro) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _loadAd();
      });
    }
  }

  @override
  void dispose() {
    // IMPORTANT:
    // Do not call setState() while disposing the widget.
    _disposeAd(updateState: false);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GlobalViewModel, GlobalViewModelState>(
      listenWhen: (previous, current) {
        final admobBecameReady = !previous.isAdmobReady && current.isAdmobReady;

        final proStatusChanged = previous.isPro != current.isPro;

        return admobBecameReady || proStatusChanged;
      },
      listener: (_, state) {
        if (!mounted) return;

        if (state.isPro) {
          _disposeAd();
          return;
        }

        if (state.isAdmobReady) {
          _loadAd();
        }
      },
      child: BlocBuilder<GlobalViewModel, GlobalViewModelState>(
        buildWhen: (previous, current) => previous.isPro != current.isPro,
        builder: (_, state) {
          if (state.isPro) {
            return const SizedBox.shrink();
          }

          return _buildAd();
        },
      ),
    );
  }

  Widget _buildAd() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (widget.useAdaptiveSize &&
            _bannerAd == null &&
            !_isLoading &&
            constraints.hasBoundedWidth &&
            constraints.maxWidth > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            _loadAd(availableWidth: constraints.maxWidth);
          });
        }

        final ad = _bannerAd;
        final adSize = _adSize;

        // No ad loaded yet -> do not occupy any space.
        if (ad == null || !_isLoaded || adSize == null) {
          return const SizedBox.shrink();
        }

        final adWidget = Center(
          child: SizedBox(
            width: adSize.width.toDouble(),
            height: adSize.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        );

        // Apply padding only when the ad is actually available.
        if (widget.padding != null) {
          return Padding(padding: widget.padding!, child: adWidget);
        }

        return adWidget;
      },
    );
  }

  Future<void> _loadAd({double? availableWidth}) async {
    if (!mounted) return;

    // Prevent multiple requests.
    if (_isLoading) {
      return;
    }

    // An ad is already created/loading/loaded.
    if (_bannerAd != null) {
      return;
    }

    if (_globalViewModel.state.isPro) {
      return;
    }

    if (!_globalViewModel.state.isAdmobReady) {
      return;
    }

    _isLoading = true;

    final adSize = await _resolveAdSize();

    // Widget may have been disposed while resolving size.
    if (!mounted) {
      _isLoading = false;
      return;
    }

    if (_globalViewModel.state.isPro) {
      _isLoading = false;
      return;
    }

    if (adSize == null) {
      _isLoading = false;
      return;
    }

    _adSize = adSize;
    _isLoaded = false;

    final bannerAd = _globalViewModel.createBannerAd(
      adSize: adSize,
      onLoaded: () {
        _isLoading = false;

        if (!mounted) return;

        setState(() {
          _isLoaded = true;
        });
      },
      onFailed: (_) {
        _isLoading = false;

        if (!mounted) return;

        _disposeAd();
      },
    );

    _bannerAd = bannerAd;

    if (!mounted) {
      // Very defensive. Normally this won't happen because
      // createBannerAd is synchronous.
      _globalViewModel.disposeBannerAd(bannerAd);
      return;
    }

    setState(() {});
  }

  Future<AdSize?> _resolveAdSize() async {
    if (!widget.useAdaptiveSize) {
      return _getFixedAdSize();
    }

    final width = _getAvailableWidth();

    if (width <= 0) {
      return null;
    }

    return AdSize.getCurrentOrientationInlineAdaptiveBannerAdSize(
      width.toInt(),
    );
  }

  AdSize _getFixedAdSize() {
    final screenWidth = MediaQuery.sizeOf(context).width;

    final availableWidth = screenWidth - context.w(40);

    // Medium Rectangle = 300 x 250.
    //
    // If the screen is too narrow, fallback to adaptive banner
    // so that the ad does not exceed the available width.
    if (widget.adSize == AdSize.mediumRectangle && availableWidth < 300) {
      return AdSize.getCurrentOrientationInlineAdaptiveBannerAdSize(
        availableWidth.toInt(),
      );
    }

    return widget.adSize;
  }

  double _getAvailableWidth() {
    final screenWidth = MediaQuery.sizeOf(context).width;

    // Account for horizontal padding used by the parent layout.
    final availableWidth = screenWidth - context.w(40);

    return availableWidth;
  }

  void _disposeAd({bool updateState = true}) {
    final ad = _bannerAd;

    _bannerAd = null;
    _isLoaded = false;
    _isLoading = false;
    _adSize = null;

    if (ad != null) {
      _globalViewModel.disposeBannerAd(ad);
    }

    // Never call setState while the State is being disposed.
    if (updateState && mounted) {
      setState(() {});
    }
  }
}
