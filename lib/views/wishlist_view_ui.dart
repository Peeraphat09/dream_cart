import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:dream_cart/models/item_model.dart';
import 'package:dream_cart/services/supabase_service.dart';
import 'package:dream_cart/views/add_item_ui.dart';
import 'package:dream_cart/views/item_details_ui.dart';

class WishlistViewUi extends StatefulWidget {
  const WishlistViewUi({super.key});

  @override
  State<WishlistViewUi> createState() => _WishlistViewUiState();
}

class _WishlistViewUiState extends State<WishlistViewUi> {
  final _service = SupabaseService();

  Color _cardColor(int index) {
    const colors = [
      Color(0xFFFFF3E0),
      Color(0xFFFBE9E7),
      Color(0xFFFCE4EC),
      Color(0xFFF3E5F5),
    ];
    return colors[index % colors.length];
  }

  Widget _buildItemCard(ItemModel item, int index) {
    final formattedDate = DateFormat('d MMM yyyy').format(item.targetDate);
    final formattedPrice = NumberFormat('#,##0.00').format(item.price);

    return GestureDetector(
      onTap: () async {
        final updated = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => ItemDetailsUi(item: item)),
        );
        if (updated == true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('อัปเดต Wishlist เรียบร้อยแล้ว'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {});
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _cardColor(index),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.deepOrange.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: _buildThumbnail(item.imagePath),
            ),

            // Item info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF212121),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _purchasedBadge(item.isCompleted),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.storefront_rounded,
                            size: 13, color: Colors.deepOrange),
                        const SizedBox(width: 4),
                        Text(item.storeName,
                            style: GoogleFonts.nunito(
                                fontSize: 13, color: Colors.grey[600])),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Image.asset('assets/images/coin.png',
                            width: 16, height: 16),
                        const SizedBox(width: 4),
                        Text('฿$formattedPrice',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.deepOrange[700],
                            )),
                        const Spacer(),
                        const Icon(Icons.calendar_today_rounded,
                            size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(formattedDate,
                            style: GoogleFonts.nunito(
                                fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded,
                  color: Colors.deepOrange, size: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(String? url) {
    const size = 90.0;
    if (url != null && url.isNotEmpty) {
      return Image.network(url,
          width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => _thumbnailPlaceholder(size));
    }
    return _thumbnailPlaceholder(size);
  }

  Widget _thumbnailPlaceholder(double size) {
    return Container(
      width: size, height: size,
      color: Colors.deepOrange.withValues(alpha: 0.08),
      child: const Icon(Icons.shopping_bag_outlined,
          color: Colors.deepOrange, size: 36),
    );
  }

  Widget _purchasedBadge(bool purchased) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: purchased
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.deepOrange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        purchased ? 'ซื้อแล้ว' : 'อยากได้',
        style: GoogleFonts.nunito(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: purchased ? Colors.green[700] : Colors.deepOrange[700],
        ),
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/images/out-of-stock.png', width: 180, height: 180),
          const SizedBox(height: 20),
          Text('My DreamCart is Empty',
              style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('กดปุ่ม + เพื่อเพิ่มสินค้าที่อยากได้',
              style: GoogleFonts.nunito(fontSize: 14, color: Colors.grey[400])),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'My DreamCart',
          style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset('assets/icons/shopping-bag.png',
                width: 28, height: 28),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepOrange,
        onPressed: () {
          Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddItemUi()),
          ).then((value) {
            if (value == true && mounted) {
              setState(() {});
            }
          });
        },
        icon: const Icon(Icons.favorite_rounded, color: Colors.white),
        label: Text('Add to Wishlist',
            style: GoogleFonts.nunito(
                color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: StreamBuilder<List<ItemModel>>(
        stream: _service.watchItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.deepOrange));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('เกิดข้อผิดพลาด: ${snapshot.error}',
                  style: GoogleFonts.nunito(color: Colors.red)),
            );
          }

          final items = snapshot.data ?? [];
          if (items.isEmpty) return _buildEmptyWishlist();

          return ListView.builder(
            padding: const EdgeInsets.only(top: 12, bottom: 100),
            itemCount: items.length,
            itemBuilder: (_, i) => _buildItemCard(items[i], i),
          );
        },
      ),
    );
  }
}
