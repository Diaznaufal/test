import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../models/rental_models.dart';

/// Popup galeri foto horizontal transparan tanpa container tambahan.
Future<void> showCarGalleryPopup(
  BuildContext context, {
  required CarUnit car,
}) {
  final List<String> photos = car.galleryAssets.isNotEmpty
      ? car.galleryAssets
      : <String>[car.imageAsset];

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.84),
    builder: (BuildContext dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double maxW = constraints.maxWidth;
            final double screenH = MediaQuery.sizeOf(context).height;
            final bool isWide = maxW >= 720;
            final double itemHeight = isWide
                ? (screenH * 0.44).clamp(240.0, 320.0)
                : (maxW * 0.52).clamp(170.0, 230.0);
            final double itemWidth = isWide
                ? itemHeight * 16 / 10
                : (maxW * 0.84).clamp(240.0, 380.0);

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                IconButton(
                  key: const Key('gallery_close_btn'),
                  tooltip: 'Tutup galeri',
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close_rounded, size: 22),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: itemHeight,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: <PointerDeviceKind>{
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                        PointerDeviceKind.stylus,
                      },
                    ),
                    child: Center(
                      child: ListView.separated(
                        key: const Key('car_gallery_list'),
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: photos.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (BuildContext context, int index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: SizedBox(
                              width: itemWidth,
                              height: itemHeight,
                              child: Image.asset(
                                photos[index],
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: const Color(0xFF1F2937),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.directions_car_rounded,
                                    size: 56,
                                    color: Colors.white54,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
