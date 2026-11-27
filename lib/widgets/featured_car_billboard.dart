import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/rental_models.dart';

class _BillboardItem {
  const _BillboardItem({
    required this.carId,
    required this.name,
    required this.priceBadge,
    required this.imageAsset,
  });

  final String carId;
  final String name;
  final String priceBadge;
  final String imageAsset;
}

const List<_BillboardItem> _kBillboardItems = <_BillboardItem>[
  _BillboardItem(
    carId: 'zenix',
    name: 'Toyota Innova Zenix Hybrid',
    priceBadge: 'Mulai Rp 750rb',
    imageAsset: 'assets/images/hero-zenix.jpg',
  ),
  _BillboardItem(
    carId: 'alphard',
    name: 'All New Toyota Alphard',
    priceBadge: 'Mulai Rp 2.2jt',
    imageAsset: 'assets/images/car-alphard.jpg',
  ),
  _BillboardItem(
    carId: 'fortuner',
    name: 'Toyota Fortuner 2.8 GR Sport',
    priceBadge: 'Mulai Rp 850rb',
    imageAsset: 'assets/images/car-fortuner.jpg',
  ),
  _BillboardItem(
    carId: 'ioniq5',
    name: 'Hyundai Ioniq 5 Signature',
    priceBadge: 'Mulai Rp 1.1jt',
    imageAsset: 'assets/images/car-ioniq5.jpg',
  ),
];

/// Hero Billboard Showcase dengan animasi auto-fade, dot indicator, dan pause saat hover.
class FeaturedCarBillboard extends StatefulWidget {
  const FeaturedCarBillboard({
    super.key,
    required this.onUnitTap,
  });

  final ValueChanged<CarUnit> onUnitTap;

  @override
  State<FeaturedCarBillboard> createState() => _FeaturedCarBillboardState();
}

class _FeaturedCarBillboardState extends State<FeaturedCarBillboard> {
  int _currentIndex = 0;
  bool _isHovered = false;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _startAutoPlayTimer();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  void _startAutoPlayTimer() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _isHovered) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _kBillboardItems.length;
      });
    });
  }

  void _selectSlide(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
    _startAutoPlayTimer();
  }

  CarUnit _resolveCarUnit(String carId) {
    return kFleetUnits.firstWhere(
      (CarUnit unit) => unit.id == carId,
      orElse: () => kFleetUnits.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final _BillboardItem activeItem = _kBillboardItems[_currentIndex];

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _isHovered = true,
      onExit: (_) => _isHovered = false,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: EggaColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: EggaColors.primaryBlue.withValues(alpha: 0.12),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: <Widget>[
              // Auto-Fade Image & Floating Info Card
              InkWell(
                onTap: () => widget.onUnitTap(_resolveCarUnit(activeItem.carId)),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 800),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  child: AspectRatio(
                    key: ValueKey<int>(_currentIndex),
                    aspectRatio: 16 / 10.5,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.asset(
                          activeItem.imageAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return Container(
                              color: EggaColors.softBlueBg,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.directions_car_rounded,
                                size: 72,
                                color: EggaColors.primaryBlue,
                              ),
                            );
                          },
                        ),
                        // Subtle bottom gradient scrim
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.14),
                              ],
                            ),
                          ),
                        ),
                        // Floating bottom card
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: EggaColors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const Text(
                                        'UNIT REKOMENDASI',
                                        style: TextStyle(
                                          color: EggaColors.primaryBlue,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.7,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        activeItem.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: EggaColors.textDark,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: EggaColors.softBlueChip,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    activeItem.priceBadge,
                                    style: const TextStyle(
                                      color: EggaColors.primaryBlue,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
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
              ),

              // Minimalist Clickable Dot Indicator (Tanpa container pembungkus & tanpa ikon jeda)
              Positioned(
                top: 14,
                right: 16,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < _kBillboardItems.length; i++)
                      GestureDetector(
                        key: Key('billboard_dot_$i'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _selectSlide(i),
                        child: Semantics(
                          button: true,
                          label: 'Tampilkan ${_kBillboardItems[i].name}',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3.5,
                              vertical: 4,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              width: i == _currentIndex ? 20 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _currentIndex
                                    ? EggaColors.primaryBlue
                                    : EggaColors.white.withValues(alpha: 0.78),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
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
            ],
          ),
        ),
      ),
    );
  }
}
