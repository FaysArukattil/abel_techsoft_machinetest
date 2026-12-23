import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../utils/app_theme.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_label.dart';

class ProductDetailView extends StatefulWidget {
  const ProductDetailView({super.key, required this.product});
  final ProductModel product;

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final images = p.images.isEmpty ? [p.thumbnail] : p.images;
    final hasDiscount = p.discount >= 1;
    final originalPrice = (p.discount > 0 && p.discount < 100)
        ? p.price / (1 - p.discount / 100)
        : null;

    return Scaffold(
      backgroundColor: AppTheme.surfaceBg,
      appBar: AppBar(title: const Text('Product details')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscapeSplit = constraints.maxWidth >= 660;
            if (isLandscapeSplit) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _buildGallery(
                        p,
                        images,
                        hasDiscount,
                        height: constraints.maxHeight - 24,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _buildDetailsContent(
                          p,
                          hasDiscount,
                          originalPrice,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final galleryHeight =
                (constraints.maxHeight * 0.36).clamp(210.0, 310.0);
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _buildGallery(p, images, hasDiscount, height: galleryHeight),
                const SizedBox(height: 18),
                _buildDetailsContent(p, hasDiscount, originalPrice),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGallery(
    ProductModel p,
    List<String> images,
    bool hasDiscount, {
    required double height,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Stack(
        children: [
          PageView.builder(
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.all(20),
              child: i == 0
                  ? Hero(
                      tag: 'product-${p.id}',
                      child: ProductImage(images[i]),
                    )
                  : ProductImage(images[i]),
            ),
          ),
          if (hasDiscount)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.brandLime,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${p.discount.toStringAsFixed(1)}% OFF',
                  style: const TextStyle(
                    color: AppTheme.brandDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          if (images.length > 1)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.brandDark.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_page + 1} / ${images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? AppTheme.brandCyan : AppTheme.cardBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailsContent(
    ProductModel p,
    bool hasDiscount,
    double? originalPrice,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.brandCyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                p.category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppTheme.brandCyanDark,
                ),
              ),
            ),
            _stockBadge(p.stock),
            RatingLabel(p.rating),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          p.title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            height: 1.25,
            color: AppTheme.textPrimary,
          ),
        ),
        if (p.brand.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'by ${p.brand}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '\$${p.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (originalPrice != null && hasDiscount) ...[
                    const SizedBox(width: 8),
                    Text(
                      '\$${originalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textSecondary,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ],
              ),
              if (p.discount > 0)
                Text(
                  'Save ${p.discount.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF15803D),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          p.description,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.55,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Product Specifications',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            children: [
              if (p.brand.isNotEmpty) _specRow('Brand', p.brand),
              _specRow('Category', p.category),
              _specRow('Stock', '${p.stock} units'),
              for (final entry in p.details.entries)
                _specRow(entry.key, entry.value),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stockBadge(int stock) {
    final inStock = stock > 0;
    final lowStock = stock > 0 && stock <= 10;
    final bg = !inStock
        ? const Color(0xFFFEE2E2)
        : lowStock
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFDCFCE7);
    final fg = !inStock
        ? const Color(0xFFB91C1C)
        : lowStock
            ? const Color(0xFFB45309)
            : const Color(0xFF15803D);
    final label = !inStock
        ? 'Out of stock'
        : lowStock
            ? 'Low stock ($stock)'
            : 'In stock ($stock)';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _specRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.cardBorder)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
