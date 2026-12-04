import 'package:flutter/widgets.dart';

/// Layout variants for [AdShimmerPlaceholder].
enum AdShimmerVariant {
  /// Standard banner (320x50 or 100% width x 50).
  banner,

  /// Reserved 140dp inline banner with icon, copy and CTA skeleton.
  banner140,

  /// Large banner / medium rectangle (300x250).
  mediumRectangle,

  /// Small native card with icon, title, and button (~90dp).
  nativeSmall,

  /// Horizontal native card with square media and a compact CTA (~128dp).
  nativeHorizontal,

  /// Medium native ad card with media view, icon, text, and button (~320dp).
  nativeMedium,
}

/// Reserves ad space and displays a shimmer while a placement is loading.
class AdShimmerPlaceholder extends StatefulWidget {
  /// The height of the shimmer placeholder.
  final double? height;

  /// The width of the shimmer placeholder.
  final double? width;

  /// The layout style preset.
  final AdShimmerVariant variant;

  /// Base background color.
  final Color? baseColor;

  /// Shimmer highlight color.
  final Color? highlightColor;

  /// Border radius of the container.
  final BorderRadius? borderRadius;

  /// Creates an [AdShimmerPlaceholder].
  const AdShimmerPlaceholder({
    super.key,
    this.height,
    this.width,
    this.variant = AdShimmerVariant.banner,
    this.baseColor,
    this.highlightColor,
    this.borderRadius,
  });

  @override
  State<AdShimmerPlaceholder> createState() => _AdShimmerPlaceholderState();
}

class _AdShimmerPlaceholderState extends State<AdShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Uses the device brightness so the placeholder works without Material.
  /// Pass [AdShimmerPlaceholder.baseColor] and `highlightColor` to match an
  /// app theme that differs from the device setting.
  bool _isDark(BuildContext context) =>
      (MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light) ==
      Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);

    final base =
        widget.baseColor ??
        (isDark ? const Color(0xFF424242) : const Color(0xFFE0E0E0));
    final highlight =
        widget.highlightColor ??
        (isDark ? const Color(0xFF616161) : const Color(0xFFF5F5F5));

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final gradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, highlight, base],
          stops: [
            (_controller.value - 0.3).clamp(0.0, 1.0),
            _controller.value.clamp(0.0, 1.0),
            (_controller.value + 0.3).clamp(0.0, 1.0),
          ],
        );

        switch (widget.variant) {
          case AdShimmerVariant.banner:
            return _buildBannerPlaceholder(gradient);
          case AdShimmerVariant.banner140:
            return _buildBanner140Placeholder(gradient);
          case AdShimmerVariant.mediumRectangle:
            return _buildMediumRectanglePlaceholder(gradient);
          case AdShimmerVariant.nativeSmall:
            return _buildNativeSmallPlaceholder(gradient, base);
          case AdShimmerVariant.nativeHorizontal:
            return _buildNativeHorizontalPlaceholder(gradient, base);
          case AdShimmerVariant.nativeMedium:
            return _buildNativeMediumPlaceholder(gradient, base);
        }
      },
    );
  }

  Widget _buildBannerPlaceholder(Gradient gradient) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 50.0,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(4.0),
      ),
    );
  }

  Widget _buildBanner140Placeholder(Gradient gradient) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 140,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _isDark(context)
            ? const Color(0xFF141218)
            : const Color(0xFFFEF7FF),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
        border: Border.all(
          color: _isDark(context)
              ? const Color(0x1FFFFFFF)
              : const Color(0x1F000000),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconWidth = (constraints.maxWidth * 0.18).clamp(0.0, 44.0);
          final ctaWidth = (constraints.maxWidth * 0.25).clamp(0.0, 68.0);
          return Row(
            children: [
              Container(
                width: iconWidth,
                height: iconWidth,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 7),
                    FractionallySizedBox(
                      widthFactor: 0.75,
                      child: Container(
                        height: 9,
                        decoration: BoxDecoration(
                          gradient: gradient,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: ctaWidth,
                height: 28,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMediumRectanglePlaceholder(Gradient gradient) {
    return Container(
      width: widget.width ?? 300.0,
      height: widget.height ?? 250.0,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8.0),
      ),
    );
  }

  Widget _buildNativeSmallPlaceholder(Gradient gradient, Color bg) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 90.0,
      padding: const EdgeInsets.all(5.0),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.3),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8.0),
        border: Border.all(color: bg.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(6.0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 18,
                      decoration: BoxDecoration(
                        color: bg.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(3.0),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 15,
                        decoration: BoxDecoration(
                          gradient: gradient,
                          borderRadius: BorderRadius.circular(3.0),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 90,
            height: 40,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(6.0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNativeHorizontalPlaceholder(Gradient gradient, Color bg) {
    final height = widget.height ?? 128.0;
    return Container(
      width: widget.width ?? double.infinity,
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.3),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
        border: Border.all(color: bg.withValues(alpha: 0.5)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mediaSize = constraints.maxHeight
              .clamp(0.0, 120.0)
              .clamp(0.0, constraints.maxWidth * 0.4);
          final titleHeight = (constraints.maxHeight * 0.3).clamp(0.0, 18.0);
          final gap = (constraints.maxHeight * 0.05).clamp(0.0, 5.0);
          final ctaHeight = (constraints.maxHeight * 0.45).clamp(0.0, 36.0);
          return Row(
            children: [
              Container(
                width: mediaSize,
                height: mediaSize,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: titleHeight,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: gap),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: FractionallySizedBox(
                          widthFactor: 0.8,
                          child: Container(
                            height: 12,
                            decoration: BoxDecoration(
                              gradient: gradient,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: ctaHeight,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNativeMediumPlaceholder(Gradient gradient, Color bg) {
    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 320.0,
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.3),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(12.0),
        border: Border.all(color: bg.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      width: 100,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 44,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ],
      ),
    );
  }
}
