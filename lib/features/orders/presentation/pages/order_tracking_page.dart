import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Mock data models (local to this page)
// ---------------------------------------------------------------------------
class _OrderItem {
  const _OrderItem({
    required this.name,
    required this.brand,
    required this.weight,
    required this.imagePath,
    required this.price,
  });
  final String name;
  final String brand;
  final String weight;
  final String imagePath;
  final String price;
}

// ---------------------------------------------------------------------------
// OrderTrackingPage
// ---------------------------------------------------------------------------
class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({super.key});

  static const _items = [
    _OrderItem(
      name: 'AMADA MOOD',
      brand: 'AMADA',
      weight: '135 g',
      imagePath: 'assets/images/Order_produit1.png',
      price: '175,95 DH',
    ),
    _OrderItem(
      name: 'AMADA PIA ORANGE',
      brand: 'AMADA',
      weight: '100 g',
      imagePath: 'assets/images/Order_produit2.png',
      price: '50,65 DH',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header with bg image + back button ─────────────────
                  _buildHeader(context),

                  // ── Order info card (overlaps header) ──────────────────
                  Transform.translate(
                    offset: const Offset(0, -120),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildOrderCard(),
                    ),
                  ),

                  // ── "Votre commande" section ───────────────────────────
                  Transform.translate(
                    offset: const Offset(0, -104),
                    child: _buildCommandeSection(),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // ── "Détails de réglement" — fixed bottom card ─────────────────
          _buildDetailsCard(),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Header: bg image + back button
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 284,
      child: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_suive_commande.png',
              fit: BoxFit.cover,
            ),
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: GestureDetector(
              onTap: () {
                if (context.canPop()) context.pop();
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(48),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Order info card
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildOrderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x23000000),
            blurRadius: 20,
            offset: Offset(-6, 11.60),
          ),
          BoxShadow(
            color: Color(0x23000000),
            blurRadius: 6,
            offset: Offset(0, 4.80),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Text(
            'Votre commande a bien\nété reçue.',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 24,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.42,
            ),
          ),

          const SizedBox(height: 32),

          // Order number + date
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'N°  ',
                      style: TextStyle(
                        color: Color(0xFF2999D0),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                    TextSpan(
                      text: 'SMD0035090_MADEC',
                      style: TextStyle(
                        color: Color(0xFF2999D0),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Le 14 février 2024 à 11H34',
                style: TextStyle(
                  color: Color(0xFF181725),
                  fontSize: 14,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  height: 1.43,
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Progress bar (3 steps: step 1 active)
          Row(
            children: [
              _progressSegment(filled: true),
              const SizedBox(width: 4),
              _progressSegment(filled: false),
              const SizedBox(width: 4),
              _progressSegment(filled: false),
            ],
          ),

          const SizedBox(height: 32),

          const Text(
            'Merci de votre patience !',
            style: TextStyle(
              color: Color(0xFF616161),
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              height: 1.43,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressSegment({required bool filled}) {
    return Expanded(
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: filled
              ? AppColors.primary
              : Colors.black.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(50),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // "Votre commande" product list
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildCommandeSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.only(top: 32, bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Votre commande',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${_items.length} produits',
                  style: const TextStyle(
                    color: Color(0xFF2999D0),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Product rows
          ...List.generate(_items.length, (i) => _buildProductRow(_items[i], i)),
        ],
      ),
    );
  }

  Widget _buildProductRow(_OrderItem item, int index) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: index == 0
                ? const Color(0xFFDADADA)
                : const Color(0xFFEFF1F5),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Image.asset(item.imagePath, fit: BoxFit.contain),
          ),
          const SizedBox(width: 16),

          // Name / brand / weight
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Color(0xFF181725),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.10,
                    height: 1.13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.brand,
                  style: const TextStyle(
                    color: Color(0xFF7C7C7C),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.29,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.weight,
                  style: const TextStyle(
                    color: Color(0xFF7C7C7C),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    height: 1.29,
                  ),
                ),
              ],
            ),
          ),

          // Price
          Text(
            item.price,
            style: const TextStyle(
              color: Color(0xFF181725),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 1.13,
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // "Détails de réglement" — fixed bottom section
  // ──────────────────────────────────────────────────────────────────────────
  Widget _buildDetailsCard() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(34),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Text(
              'Détails de réglement',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Total row
          _detailRow(label: 'Total', value: '126,6 DH', valueBold: true),

          // Payment method
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.credit_card_outlined,
                  color: Color(0xFF7C7C7C),
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Paiement par carte se terminant par 1234.',
                    style: TextStyle(
                      color: Color(0xFF7C7C7C),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // MONTANT TOTAL row
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFEAEAEA), width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'MONTANT TOTAL',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '126,6 DH',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _detailRow({
    required String label,
    required String value,
    bool valueBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7C7C7C),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: const Color(0xFF181725),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: valueBold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
