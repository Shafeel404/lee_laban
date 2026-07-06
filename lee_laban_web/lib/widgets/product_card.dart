import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onAddToCart;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: _isHovered
            ? (Matrix4.identity()..translate(0.0, -10.0, 0.0))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? const Color(0xFF1545A5).withOpacity(0.12)
                  : Colors.black.withOpacity(0.04),
              blurRadius: _isHovered ? 20.0 : 10.0,
              offset: _isHovered ? const Offset(0, 10) : const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: _isHovered ? const Color(0xFF90CAF9) : const Color(0xFFF0F2F6),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Graphic Header with Custom Sauce Visuals
              Expanded(
                flex: 5,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF5F8FF), Color(0xFFE9F0FE)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Premium Custom SVG-like Vector Drawing or Network Image
                      Positioned.fill(
                        child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(24),
                                  topRight: Radius.circular(24),
                                ),
                                child: Image.network(
                                  product.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: CustomPaint(
                                        size: const Size(120, 100),
                                        painter: DessertCupPainter(sauceType: product.sauceType),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Center(
                                child: CustomPaint(
                                  size: const Size(120, 100),
                                  painter: DessertCupPainter(sauceType: product.sauceType),
                                ),
                              ),
                      ),

                      // Playful Hanging Price Tag styled after images (e.g. 350/-)
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1545A5),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1545A5).withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${product.price.toInt()}/-',
                                style: const TextStyle(
                                  fontFamily: 'Courier',
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // New Arrival Tag
                      if (product.category == 'New Arrival')
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE53935), Color(0xFFD32F2F)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'NEW',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Title and Info
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.category.toUpperCase(),
                            style: TextStyle(
                              color: const Color(0xFF1545A5).withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1F36),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFF1A1F36).withOpacity(0.6),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                      
                      // Add to Cart Action
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onAddToCart,
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _isHovered ? const Color(0xFF1545A5) : const Color(0xFFE9F0FE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_shopping_cart,
                                    size: 16,
                                    color: _isHovered ? Colors.white : const Color(0xFF1545A5),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Add to Cart',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: _isHovered ? Colors.white : const Color(0xFF1545A5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom Painter to draw beautifully styled dessert cups and layers based on the toppings
class DessertCupPainter extends CustomPainter {
  final SauceType sauceType;

  DessertCupPainter({required this.sauceType});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Colors mapping
    const Color glassBorder = Color(0xFF90CAF9);
    const Color glassFill = Color(0x22E3F2FD);
    
    final Paint paint = Paint()..style = PaintingStyle.fill;
    final Paint linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = glassBorder;

    // Draw background shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h - 8), width: w * 0.7, height: 10),
      Paint()..color = Colors.black12,
    );

    // 1. Draw Biscuit base layer inside the cup
    final Path baseLayer = Path();
    baseLayer.moveTo(w * 0.23, h * 0.65);
    baseLayer.lineTo(w * 0.77, h * 0.65);
    baseLayer.quadraticBezierTo(w * 0.75, h * 0.82, w * 0.68, h * 0.88);
    baseLayer.lineTo(w * 0.32, h * 0.88);
    baseLayer.quadraticBezierTo(w * 0.25, h * 0.82, w * 0.23, h * 0.65);
    baseLayer.close();
    paint.color = const Color(0xFFD7CCC8); // Cookie crust color
    canvas.drawPath(baseLayer, paint);

    // 2. Draw Sauce/Cream layers based on selection
    final Path sauceLayer = Path();
    sauceLayer.moveTo(w * 0.18, h * 0.40);
    sauceLayer.lineTo(w * 0.82, h * 0.40);
    sauceLayer.quadraticBezierTo(w * 0.80, h * 0.58, w * 0.77, h * 0.65);
    sauceLayer.lineTo(w * 0.23, h * 0.65);
    sauceLayer.quadraticBezierTo(w * 0.20, h * 0.58, w * 0.18, h * 0.40);
    sauceLayer.close();

    switch (sauceType) {
      case SauceType.nutella:
        paint.color = const Color(0xFF4E342E); // Rich dark chocolate
        canvas.drawPath(sauceLayer, paint);
        break;
      case SauceType.lotus:
        paint.color = const Color(0xFFC7A75C); // Lotus cookie spread
        canvas.drawPath(sauceLayer, paint);
        // Draw a tiny custom Lotus biscuit sticking out
        final Path biscuit = Path();
        biscuit.moveTo(w * 0.70, h * 0.20);
        biscuit.lineTo(w * 0.85, h * 0.30);
        biscuit.lineTo(w * 0.75, h * 0.45);
        biscuit.lineTo(w * 0.60, h * 0.35);
        biscuit.close();
        canvas.drawPath(biscuit, Paint()..color = const Color(0xFFA1887F));
        break;
      case SauceType.kinder:
        paint.color = const Color(0xFFFFF3E0); // White Kinder cream
        canvas.drawPath(sauceLayer, paint);
        // Kinder orange stripes
        final Paint stripe = Paint()..color = const Color(0xFFFF7043)..style = PaintingStyle.fill;
        canvas.drawRect(Rect.fromLTWH(w * 0.35, h * 0.42, 10, h * 0.2), stripe);
        canvas.drawRect(Rect.fromLTWH(w * 0.55, h * 0.42, 10, h * 0.2), stripe);
        break;
      case SauceType.pistachio:
        paint.color = const Color(0xFFA5D6A7); // Soft pistachio green
        canvas.drawPath(sauceLayer, paint);
        break;
      case SauceType.trio:
        // Draw three stripes for Trio
        final Path stripe1 = Path();
        stripe1.moveTo(w * 0.18, h * 0.40);
        stripe1.lineTo(w * 0.40, h * 0.40);
        stripe1.quadraticBezierTo(w * 0.41, h * 0.55, w * 0.42, h * 0.65);
        stripe1.lineTo(w * 0.23, h * 0.65);
        stripe1.quadraticBezierTo(w * 0.20, h * 0.58, w * 0.18, h * 0.40);
        paint.color = const Color(0xFFA5D6A7); // Pistachio
        canvas.drawPath(stripe1, paint);

        final Path stripe2 = Path();
        stripe2.moveTo(w * 0.40, h * 0.40);
        stripe2.lineTo(w * 0.60, h * 0.40);
        stripe2.lineTo(w * 0.59, h * 0.65);
        stripe2.lineTo(w * 0.42, h * 0.65);
        paint.color = const Color(0xFFFFF3E0); // Kinder
        canvas.drawPath(stripe2, paint);

        final Path stripe3 = Path();
        stripe3.moveTo(w * 0.60, h * 0.40);
        stripe3.lineTo(w * 0.82, h * 0.40);
        stripe3.quadraticBezierTo(w * 0.80, h * 0.58, w * 0.77, h * 0.65);
        stripe3.lineTo(w * 0.59, h * 0.65);
        paint.color = const Color(0xFF4E342E); // Nutella
        canvas.drawPath(stripe3, paint);
        break;
      case SauceType.strawberry:
        paint.color = Colors.white; // Whipped cream base
        canvas.drawPath(sauceLayer, paint);
        // Strawberry glaze on top
        final Path strawberryGlaze = Path();
        strawberryGlaze.moveTo(w * 0.17, h * 0.38);
        strawberryGlaze.lineTo(w * 0.83, h * 0.38);
        strawberryGlaze.lineTo(w * 0.80, h * 0.46);
        strawberryGlaze.lineTo(w * 0.20, h * 0.46);
        strawberryGlaze.close();
        paint.color = const Color(0xFFEF5350); // Bright strawberry red
        canvas.drawPath(strawberryGlaze, paint);
        break;
      case SauceType.tender:
        paint.color = const Color(0xFFF3E5F5); // Tender milky purple/cream
        canvas.drawPath(sauceLayer, paint);
        break;
      case SauceType.none:
        // Plain custard cream
        paint.color = const Color(0xFFFFFDE7);
        canvas.drawPath(sauceLayer, paint);
        break;
    }

    // 3. Draw The Glass Dessert Cup Outline
    final Path cupGlass = Path();
    cupGlass.moveTo(w * 0.15, h * 0.30); // Top left flange
    cupGlass.lineTo(w * 0.85, h * 0.30); // Top right flange
    cupGlass.quadraticBezierTo(w * 0.82, h * 0.55, w * 0.75, h * 0.75); // Side curve down
    cupGlass.lineTo(w * 0.65, h * 0.75); // base join
    cupGlass.lineTo(w * 0.65, h * 0.85); // short stem
    cupGlass.lineTo(w * 0.72, h * 0.88); // bottom base right
    cupGlass.lineTo(w * 0.28, h * 0.88); // bottom base left
    cupGlass.lineTo(w * 0.35, h * 0.85); // short stem left
    cupGlass.lineTo(w * 0.35, h * 0.75); // stem join
    cupGlass.lineTo(w * 0.25, h * 0.75); // base join left
    cupGlass.quadraticBezierTo(w * 0.18, h * 0.55, w * 0.15, h * 0.30); // Side curve up
    cupGlass.close();

    // Draw the cup glass fill
    paint.color = glassFill;
    canvas.drawPath(cupGlass, paint);

    // Draw the cup glass reflection & borders
    canvas.drawPath(cupGlass, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
