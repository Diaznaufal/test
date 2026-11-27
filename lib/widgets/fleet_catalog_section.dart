import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../models/rental_models.dart';
import 'car_gallery_popup.dart';
import 'scroll_reveal.dart';
import 'shared_ui.dart';

class FleetCatalogSection extends StatelessWidget {
  const FleetCatalogSection({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onQuickBook,
    this.activeSearchSummary,
    this.onResetSearch,
  });

  final FleetCategory selectedCategory;
  final ValueChanged<FleetCategory> onCategorySelected;
  final ValueChanged<CarUnit> onQuickBook;
  final String? activeSearchSummary;
  final VoidCallback? onResetSearch;

  @override
  Widget build(BuildContext context) {
    final List<CarUnit> filteredCars = selectedCategory == FleetCategory.semua
        ? kFleetUnits
        : kFleetUnits
            .where((CarUnit c) => c.categories.contains(selectedCategory))
            .toList();

    return SectionContainer(
      backgroundColor: EggaColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header & Filter Kategori
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isDesktopHeader = constraints.maxWidth >= 960;
              final Widget titleBlock = const SectionHeaderBlock(
                eyebrow: 'ARMADA PILIHAN',
                title: 'Katalog Mobil Siap Meluncur',
                subtitle:
                    'Setiap unit diuji kelayakannya secara ketat sebelum serah terima. Dilengkapi asuransi menyeluruh dan bantuan darurat jalan raya.',
              );
              final Widget filterChips = ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: <PointerDeviceKind>{
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.hardEdge,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List<Widget>.generate(
                      FleetCategory.values.length,
                      (int index) {
                        final FleetCategory category =
                            FleetCategory.values[index];
                        final bool isSelected = category == selectedCategory;
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index < FleetCategory.values.length - 1
                                ? 8
                                : 0,
                          ),
                          child: ChoiceChip(
                            selected: isSelected,
                            showCheckmark: false,
                            onSelected: (_) => onCategorySelected(category),
                            label: Text(
                              category.label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? EggaColors.white
                                    : EggaColors.textMuted,
                              ),
                            ),
                            selectedColor: EggaColors.primaryBlue,
                            backgroundColor: EggaColors.softBlueBg,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );

              if (isDesktopHeader) {
                return ScrollReveal(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(flex: 5, child: titleBlock),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 5,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: filterChips,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ScrollReveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    titleBlock,
                    const SizedBox(height: 20),
                    filterChips,
                  ],
                ),
              );
            },
          ),

          // Active Search Banner (optional)
          if (activeSearchSummary != null) ...<Widget>[
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: EggaColors.softBlueBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: EggaColors.primaryBlue.withValues(alpha: 0.16),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const CircleAvatar(
                    radius: 15,
                    backgroundColor: EggaColors.primaryBlue,
                    child: Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: EggaColors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      activeSearchSummary!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: EggaColors.textDark,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (onResetSearch != null)
                    TextButton(
                      onPressed: onResetSearch,
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: EggaColors.primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Responsive 3-column (Desktop) / 2-column (Tablet) / 1-column (Mobile) Grid
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = constraints.maxWidth;
              final int columns = width >= 1080 ? 3 : (width >= 640 ? 2 : 1);

              if (columns == 1) {
                return Column(
                  children: List<Widget>.generate(filteredCars.length, (int index) {
                    final CarUnit car = filteredCars[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: ScrollReveal(
                        key: ValueKey<String>(
                          'fleet_${car.id}_${selectedCategory.name}_m',
                        ),
                        delay: Duration(milliseconds: (index % 2) * 80),
                        child: _FleetCard(
                          car: car,
                          stretchHeight: false,
                          onQuickBook: () => onQuickBook(car),
                        ),
                      ),
                    );
                  }),
                );
              }

              final List<Widget> rows = <Widget>[];
              for (int i = 0; i < filteredCars.length; i += columns) {
                final List<CarUnit> rowCars = filteredCars.sublist(
                  i,
                  (i + columns > filteredCars.length)
                      ? filteredCars.length
                      : i + columns,
                );
                rows.add(
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i + columns < filteredCars.length ? 22 : 0,
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int j = 0; j < columns; j++) ...<Widget>[
                            if (j > 0) const SizedBox(width: 22),
                            Expanded(
                              child: j < rowCars.length
                                  ? ScrollReveal(
                                      key: ValueKey<String>(
                                        'fleet_${rowCars[j].id}_${selectedCategory.name}',
                                      ),
                                      delay: Duration(milliseconds: j * 95),
                                      child: _FleetCard(
                                        car: rowCars[j],
                                        stretchHeight: true,
                                        onQuickBook: () =>
                                            onQuickBook(rowCars[j]),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }
              return Column(children: rows);
            },
          ),
        ],
      ),
    );
  }
}

class _FleetCard extends StatelessWidget {
  const _FleetCard({
    required this.car,
    required this.stretchHeight,
    required this.onQuickBook,
  });

  final CarUnit car;
  final bool stretchHeight;
  final VoidCallback onQuickBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: softCardDecoration(radius: 20),
      child: Column(
        mainAxisSize: stretchHeight ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Badge Kategori & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: EggaColors.softBlueChip,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    car.badge,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EggaColors.primaryBlue,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: EggaColors.emeraldBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: EggaColors.emeraldText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      car.status,
                      style: const TextStyle(
                        color: EggaColors.emeraldText,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Nama & Tahun Mobil
          Text(
            car.name,
            style: const TextStyle(
              color: EggaColors.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            car.yearMeta,
            style: const TextStyle(
              color: EggaColors.textMuted,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 14),

          // Foto Mobil (klik untuk buka popup galeri horizontal)
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              key: Key('car_image_${car.id}'),
              onTap: () => showCarGalleryPopup(context, car: car),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.asset(
                    car.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return Container(
                        color: EggaColors.softBlueBg,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.directions_car_filled_rounded,
                          size: 48,
                          color: EggaColors.primaryBlue,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Kotak Spesifikasi Berikon
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
            decoration: BoxDecoration(
              color: EggaColors.softBlueBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _SpecItem(
                    icon: Icons.airline_seat_recline_normal_rounded,
                    label: car.seats,
                  ),
                ),
                Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: _SpecItem(
                    icon: Icons.settings_outlined,
                    label: car.transmission,
                  ),
                ),
                Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: _SpecItem(
                    icon: Icons.bolt_rounded,
                    label: car.efficiency,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Fitur Singkat
          Row(
            children: <Widget>[
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: EggaColors.primaryBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  car.features,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: EggaColors.textMuted,
                  ),
                ),
              ),
            ],
          ),

          if (stretchHeight) const Spacer(),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          // Harga & Tombol Sewa Cepat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Mulai dari',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: EggaColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: <Widget>[
                        Text(
                          formatRupiah(car.pricePerDay),
                          style: const TextStyle(
                            color: EggaColors.primaryBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          ' /hari',
                          style: TextStyle(
                            color: EggaColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onQuickBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: EggaColors.primaryBlue,
                  foregroundColor: EggaColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Sewa Cepat',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  const _SpecItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: EggaColors.primaryBlue),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: EggaColors.textDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
