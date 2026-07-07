import 'package:get/get.dart';
import 'package:darzis/core/utils/app_notifier.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class ImageCompressionService extends GetxService {
  Future<String?> compressAndSaveImage(XFile file) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final targetPath = '${dir.path}/img_${DateTime.now().millisecondsSinceEpoch}.jpg';

      var result = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        minWidth: 1024,
        minHeight: 1024,
        quality: 70, // Targeting ~200KB
      );

      if (result != null) {
        return result.path;
      }
    } catch (e) {
      AppNotifier.error('Compression Error', 'Failed to compress image.');
    }
    return null;
  }
}
