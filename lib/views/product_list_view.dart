import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/product_controller.dart';
import '../utils/app_theme.dart';
import '../widgets/abel_logo_mark.dart';
import '../widgets/custom_loader.dart';
import '../widgets/product_card.dart';
import '../widgets/state_message.dart';
import 'product_detail_view.dart';

class ProductListView extends StatefulWidget {
  const ProductListView({super.key});

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final AnimationController _refreshSpinController;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _refreshSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _refreshSpinController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh(ProductController controller) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    _refreshSpinController.repeat();
    try {
      await controller.load();
    } finally {
      if (mounted) {
        _refreshSpinController.stop();
        _refreshSpinController.reset();
        setState(() => _refreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProductController>();
    return Scaffold(
      backgroundColor: AppTheme.surfaceBg,
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            AbelLogoMark(size: 28),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Product Explorer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Abel Techsoft Machine Test',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (controller.state == ViewState.success)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.brandCyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${controller.filteredProducts.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.brandCyanDark,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Refresh catalogue',
            onPressed: _refreshing ? null : () => _handleRefresh(controller),
            icon: AnimatedBuilder(
              animation: _refreshSpinController,
              builder: (_, child) => Transform.rotate(
                angle: _refreshSpinController.value * 2 * math.pi,
                child: child,
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: switch (controller.state) {
          ViewState.loading => const ProductListSkeleton(),
          ViewState.error => StateMessage(
              icon: Icons.cloud_off_rounded,
              title: 'Connection unavailable',
              message:
                  'Could not load products. Please check your internet connection and try again.',
              onRetry: controller.load,
            ),
          ViewState.empty => StateMessage(
              icon: Icons.inventory_2_outlined,
              title: 'No products found',
              message: 'The product catalogue is currently empty.',
              onRetry: controller.load,
            ),
          ViewState.success => _buildSuccess(context, controller),
        },
      ),
    );
  }

  Widget _buildSuccess(BuildContext context, ProductController controller) {
    final items = controller.filteredProducts;
    final categories = controller.categories;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactPhone = constraints.maxWidth < 360;
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final useGrid = constraints.maxWidth >= 600;

        return Column(
          children: [
            if (controller.isOffline)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCD34D)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 18,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Offline mode • Showing cached products',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: controller.load,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF92400E),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 30),
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                isLandscape ? 4 : 6,
                16,
                isLandscape ? 4 : 8,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: controller.setSearchQuery,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Search products, brands, categories...',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.textSecondary,
                  ),
                  suffixIcon: controller.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppTheme.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.cardBg,
                  isDense: isLandscape,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: isLandscape ? 10 : 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppTheme.brandCyan,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            if (categories.length > 1)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: controller.selectedCategory == null,
                        onSelected: (_) => controller.setCategory(null),
                      ),
                    ),
                    for (final cat in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_formatLabel(cat)),
                          selected: controller.selectedCategory == cat,
                          onSelected: (_) => controller.setCategory(
                            controller.selectedCategory == cat ? null : cat,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: items.isEmpty
                  ? StateMessage(
                      icon: Icons.search_off_rounded,
                      title: 'No matching products',
                      message:
                          'Try a different search term or clear your filters.',
                      actionLabel: 'Clear filters',
                      onRetry: () {
                        _searchController.clear();
                        controller.clearFilters();
                      },
                    )
                  : NotificationListener<ScrollNotification>(
                      onNotification: (scroll) {
                        if (scroll.metrics.extentAfter < 300 &&
                            !controller.loadMoreFailed) {
                          controller.loadMore();
                        }
                        return false;
                      },
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        slivers: [
                          CupertinoSliverRefreshControl(
                            refreshTriggerPullDistance: 84,
                            refreshIndicatorExtent: 64,
                            onRefresh: () => _handleRefresh(controller),
                            builder: (
                              context,
                              refreshState,
                              pulledExtent,
                              refreshTriggerPullDistance,
                              refreshIndicatorExtent,
                            ) {
                              final progress = (pulledExtent /
                                      refreshTriggerPullDistance)
                                  .clamp(0.0, 1.0);
                              final isRefreshing = refreshState ==
                                      RefreshIndicatorMode.refresh ||
                                  refreshState == RefreshIndicatorMode.armed;
                              return SizedBox(
                                height: pulledExtent,
                                child: ClipRect(
                                  child: OverflowBox(
                                    minHeight: 0,
                                    maxHeight: 84,
                                    alignment: Alignment.center,
                                    child: isRefreshing
                                        ? const BrandLoader(size: 36)
                                        : Opacity(
                                            opacity: progress,
                                            child: Transform.scale(
                                              scale: 0.55 + 0.45 * progress,
                                              child: GlassLogoMedallion(
                                                size: 36,
                                                angle: progress * math.pi,
                                                shimmerProgress: progress,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            sliver: useGrid
                                ? SliverGrid(
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount:
                                          constraints.maxWidth >= 960 ? 3 : 2,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      mainAxisExtent: 158,
                                    ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final product = items[index];
                                        return ProductCard(
                                          product: product,
                                          compact: true,
                                          onTap: () => _openDetail(
                                            context,
                                            product,
                                          ),
                                        );
                                      },
                                      childCount: items.length,
                                    ),
                                  )
                                : SliverList.separated(
                                    itemCount: items.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final product = items[index];
                                      return ProductCard(
                                        product: product,
                                        compact: isCompactPhone,
                                        onTap: () => _openDetail(
                                          context,
                                          product,
                                        ),
                                      );
                                    },
                                  ),
                          ),
                          if (controller.hasMore)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: controller.loadMoreFailed
                                      ? TextButton.icon(
                                          onPressed: controller.loadMore,
                                          icon:
                                              const Icon(Icons.refresh_rounded),
                                          label: const Text(
                                            'Could not load more. Retry',
                                          ),
                                        )
                                      : const BrandLoader(
                                          size: 26,
                                          label: 'Loading more products...',
                                        ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  void _openDetail(BuildContext context, dynamic product) {
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => ProductDetailView(product: product),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  String _formatLabel(String raw) {
    if (raw.isEmpty) return raw;
    return raw
        .split('-')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
