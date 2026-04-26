import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:dream_cart/models/item_model.dart';
import 'package:dream_cart/services/supabase_service.dart';

class AddItemUi extends StatefulWidget {
  const AddItemUi({super.key});

  @override
  State<AddItemUi> createState() => _AddItemUiState();
}

class _AddItemUiState extends State<AddItemUi> {
  final _service = SupabaseService();
  bool _isLoading = false;

  final _itemNameCtrl = TextEditingController();
  final _storeCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _isPurchased = false;
  DateTime? _targetDate;
  final _dateCtrl = TextEditingController();

  File? _imageFile;
  XFile? _xFile;

  Future<void> _pickImage(ImageSource source) async {
    final picked =
        await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
        _xFile = picked;
      });
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2)),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: Colors.deepOrange),
                title: Text('ถ่ายรูปสินค้า', style: GoogleFonts.nunito()),
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: Colors.deepOrange),
                title: Text('เลือกจากคลังรูป', style: GoogleFonts.nunito()),
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.deepOrange),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _targetDate = picked;
        _dateCtrl.text = DateFormat('d MMM yyyy').format(picked);
      });
    }
  }

  Future<void> _addToWishlist() async {
    if (_itemNameCtrl.text.trim().isEmpty ||
        _storeCtrl.text.trim().isEmpty ||
        _targetDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณากรอกชื่อสินค้า, ร้านค้า และวันที่ให้ครบ'),
          backgroundColor: Colors.deepOrange,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      String? imageUrl;
      if (_xFile != null) imageUrl = await _service.uploadImage(_xFile!);
      final newItem = ItemModel(
        name: _itemNameCtrl.text.trim(),
        storeName: _storeCtrl.text.trim(),
        price: double.tryParse(_priceCtrl.text.replaceAll(',', '')) ?? 0.0,
        isCompleted: _isPurchased,
        targetDate: _targetDate!,
        imagePath: imageUrl,
      );
      await _service.addItem(newItem);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        elevation: 0,
        centerTitle: true,
        title: Text('Add to Wishlist',
            style: GoogleFonts.nunito(
                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepOrange))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item image
                  Center(
                    child: GestureDetector(
                      onTap: _showImageSourceSheet,
                      child: Container(
                        width: 150, height: 150,
                        decoration: BoxDecoration(
                          color: Colors.deepOrange.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: Colors.deepOrange.withValues(alpha: 0.3), width: 2),
                        ),
                        child: _imageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: Image.file(_imageFile!, fit: BoxFit.cover))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_a_photo_rounded,
                                      size: 48, color: Colors.deepOrange),
                                  const SizedBox(height: 8),
                                  Text('เพิ่มรูปสินค้า',
                                      style: GoogleFonts.nunito(
                                          fontSize: 13, color: Colors.deepOrange)),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  _label('ชื่อสินค้า (Item Name)'),
                  _textField(_itemNameCtrl, 'เช่น Nike Air Max 90, iPad Pro',
                      prefixIcon: Icons.shopping_bag_outlined),

                  _label('ร้านค้า / เว็บไซต์ (Store)'),
                  _textField(_storeCtrl, 'เช่น Shopee, Lazada, Apple Store',
                      prefixIcon: Icons.storefront_rounded),

                  _label('ราคา (Price)'),
                  _textField(_priceCtrl, '0.00',
                      prefixIcon: Icons.attach_money_rounded,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true)),

                  _label('วันที่ตั้งใจจะซื้อ (Target Date)'),
                  _textField(_dateCtrl, 'เลือกวันที่',
                      prefixIcon: Icons.calendar_today_rounded,
                      readOnly: true,
                      onTap: _pickDate),

                  const SizedBox(height: 8),
                  _label('สถานะ (Status)'),
                  _statusToggle(),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _addToWishlist,
                      icon: const Icon(Icons.favorite_rounded, color: Colors.white),
                      label: Text('Add to Wishlist',
                          style: GoogleFonts.nunito(
                              fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.deepOrange),
                      label: Text('ยกเลิก',
                          style: GoogleFonts.nunito(
                              fontSize: 16, fontWeight: FontWeight.w700,
                              color: Colors.deepOrange)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.deepOrange),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 16),
        child: Text(text,
            style: GoogleFonts.nunito(
                fontSize: 14, fontWeight: FontWeight.w700, color: Colors.grey[700])),
      );

  Widget _textField(TextEditingController ctrl, String hint,
      {IconData? prefixIcon, TextInputType? keyboardType,
      bool readOnly = false, VoidCallback? onTap}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      style: GoogleFonts.nunito(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(color: Colors.grey[400]),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: Colors.deepOrange, size: 20)
            : null,
        filled: true, fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey[200]!)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey[200]!)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.deepOrange, width: 1.5)),
      ),
    );
  }

  Widget _statusToggle() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey[200]!)),
      child: Row(children: [
        Expanded(child: _toggleBtn('✅  ซื้อแล้ว', true)),
        Expanded(child: _toggleBtn('🛒  อยากได้', false)),
      ]),
    );
  }

  Widget _toggleBtn(String label, bool value) {
    final selected = _isPurchased == value;
    return GestureDetector(
      onTap: () => setState(() => _isPurchased = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.deepOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : Colors.grey[600])),
      ),
    );
  }
}
