import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'abel_logo_mark.dart';

/// Clean 3D spinning Abel Techsoft logo used for loading & refresh.
class GlassLogoMedallion extends StatelessWidget {
  const GlassLogoMedallion({
    super.key,
    required this.size,
    required this.angle,
    this.shimmerProgress = 0.5,
  });

  final double size;
  final double angle;
  final double shimmerProgress;

  @override
  Widget build(BuildContext context) {
    final facing = math.cos(angle).abs();

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0022)
      ..rotateY(angle);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: AbelLogoMark(size: size * 0.85),
            ),
          ),
        ),
        SizedBox(height: size * 0.10),
        // Soft shadow indicator below the spinning logo
        Container(
          width: (size * (0.32 + 0.44 * facing)).clamp(6.0, size),
          height: (size * 0.07).clamp(2.0, 3.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size),
            color: Colors.black.withValues(alpha: 0.08 + 0.08 * facing),
          ),
        ),
      ],
    );
  }
}

/// Continuously spinning 3D glass loader used for images, pagination, etc.
class BrandLoader extends StatefulWidget {
  const BrandLoader({
    super.key,
    this.size = 38,
    this.label,
    this.light = false,
  });

  final double size;
  final String? label;
  final bool light;

  @override
  State<BrandLoader> createState() => _BrandLoaderState();
}

class _BrandLoaderState extends State<BrandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final t = _controller.value;
            return GlassLogoMedallion(
              size: widget.size,
              angle: t * math.pi * 2,
              shimmerProgress: t,
            );
          },
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.label!,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: widget.light ? Colors.white70 : AppTheme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Shimmering skeleton list/grid shown during initial product loading.
class ProductListSkeleton extends StatefulWidget {
  const ProductListSkeleton({super.key, this.itemCount = 6});
  final int itemCount;

  @override
  State<ProductListSkeleton> createState() => _ProductListSkeletonState();
}

class _ProductListSkeletonState extends State<ProductListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final slide = _controller.value * 2 - 0.5;
            if (isWide) {
              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth >= 960 ? 3 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 158,
                ),
                itemCount: widget.itemCount,
                itemBuilder: (_, __) => _SkeletonCard(slide: slide),
              );
            }
            return ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: widget.itemCount,
              itemBuilder: (_, __) => _SkeletonCard(slide: slide),
            );
          },
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.slide});
  final double slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          _shimmerBox(width: 96, height: 96, radius: 12),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _shimmerBox(width: 72, height: 18, radius: 9),
                const SizedBox(height: 8),
                _shimmerBox(width: double.infinity, height: 16, radius: 6),
                const SizedBox(height: 6),
                _shimmerBox(width: 130, height: 14, radius: 6),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _shimmerBox(width: 68, height: 20, radius: 6),
                    _shimmerBox(width: 48, height: 22, radius: 11),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(slide - 1, -0.2),
          end: Alignment(slide + 1, 0.2),
          colors: const [
            Color(0xFFDDE4ED),
            Color(0xFFEDF2F7),
            Color(0xFFDDE4ED),
          ],
        ),
      ),
    );
  }
}
