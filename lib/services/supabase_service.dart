import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dream_cart/models/item_model.dart';

class SupabaseService {
  final _supabase = Supabase.instance.client;
  static const _table = 'items';
  static const _bucket = 'item_images';

  // ─── Stream (realtime) ───────────────────────────────────────────────────
  Stream<List<ItemModel>> watchItems() {
    return _supabase
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('target_date')
        .map((rows) => rows.map(ItemModel.fromJson).toList());
  }

  // ─── Insert ──────────────────────────────────────────────────────────────
  Future<void> addItem(ItemModel item) async {
    await _supabase.from(_table).insert(item.toJson());
  }

  // ─── Update ──────────────────────────────────────────────────────────────
  Future<void> updateItem(ItemModel item) async {
    await _supabase
        .from(_table)
        .update(item.toJson())
        .eq('id', item.id!);
  }

  // Toggle purchased status
  Future<void> toggleCompleted(String id, bool current) async {
    await _supabase
        .from(_table)
        .update({'is_completed': !current})
        .eq('id', id);
  }

  // ─── Delete ──────────────────────────────────────────────────────────────
  Future<void> deleteItem(String id) async {
    await _supabase.from(_table).delete().eq('id', id);
  }

  // ─── Image Upload ─────────────────────────────────────────────────────────
  Future<String?> uploadImage(XFile imageFile) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'items/$fileName';
      final bytes = await imageFile.readAsBytes();

      await _supabase.storage.from(_bucket).uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      return _supabase.storage.from(_bucket).getPublicUrl(path);
    } catch (e) {
      debugPrint('UploadImage Error: $e');
      return null;
    }
  }

  // ─── Image Delete ─────────────────────────────────────────────────────────
  Future<void> deleteImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      // path segments after /object/public/<bucket>/
      final segments = uri.pathSegments;
      final bucketIndex = segments.indexOf(_bucket);
      if (bucketIndex == -1) return;
      final filePath = segments.sublist(bucketIndex + 1).join('/');
      await _supabase.storage.from(_bucket).remove([filePath]);
    } catch (e) {
      debugPrint('DeleteImage Error: $e');
    }
  }
}