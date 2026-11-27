import 'package:material_ui/material_ui.dart';

import '../models/rental_models.dart';
import 'featured_car_billboard.dart';
import 'scroll_reveal.dart';
import 'shared_ui.dart';

class HeroSearchSection extends StatelessWidget {
  const HeroSearchSection({
    super.key,
    required this.serviceMode,
    required this.onServiceModeChanged,
    required this.locationController,
    required this.startDate,
    required this.startTime,
    required this.endDate,
    required this.endTime,
    required this.onPickStartDate,
    required this.onPickStartTime,
    required this.onPickEndDate,
    required this.onPickEndTime,
    required this.onSearchSubmit,
    required this.onFeaturedCarTap,
  });

  final RentalServiceMode serviceMode;
  final ValueChanged<RentalServiceMode> onServiceModeChanged;
  final TextEditingController locationController;
  final DateTime? startDate;
  final TimeOfDay? startTime;
  final DateTime? endDate;
  final TimeOfDay? endTime;
  final VoidCallback onPickStartDate;
  final VoidCallback onPickStartTime;
  final VoidCallback onPickEndDate;
  final VoidCallback onPickEndTime;
  final VoidCallback onSearchSubmit;
  final ValueChanged<CarUnit> onFeaturedCarTap;

  String? _formatDate(DateTime? dt) {
    if (dt == null) return null;
    final String d = dt.day.toString().padLeft(2, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String? _formatTime(TimeOfDay? t) {
    if (t == null) return null;
    final String h = t.hour.toString().padLeft(2, '0');
    final String m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDesktop = screenWidth >= 960;
    final bool isMobile = screenWidth < 600;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[EggaColors.white, EggaColors.softBlueBg],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : (screenWidth >= 600 ? 24 : 16),
        vertical: isDesktop ? 48 : 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Column(
            children: <Widget>[
              // Hero 2 Kolom (Desktop) / 1 Kolom (Mobile/Tablet)
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      flex: 6,
                      child: ScrollReveal(
                        offsetY: 22,
                        child: _buildHeroLeft(isMobile),
                      ),
                    ),
                    const SizedBox(width: 44),
                    Expanded(
                      flex: 6,
                      child: ScrollReveal(
                        delay: const Duration(milliseconds: 120),
                        offsetY: 22,
                        child: FeaturedCarBillboard(onUnitTap: onFeaturedCarTap),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ScrollReveal(
                      offsetY: 20,
                      child: _buildHeroLeft(isMobile),
                    ),
                    const SizedBox(height: 28),
                    ScrollReveal(
                      delay: const Duration(milliseconds: 100),
                      offsetY: 20,
                      child: FeaturedCarBillboard(onUnitTap: onFeaturedCarTap),
                    ),
                  ],
                ),

              const SizedBox(height: 36),

              // Floating Search Box
              ScrollReveal(
                delay: const Duration(milliseconds: 200),
                offsetY: 24,
                child: _buildFloatingSearchBox(context, screenWidth),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroLeft(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Chip/Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: EggaColors.softBlueChip,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: EggaColors.primaryBlue.withValues(alpha: 0.16),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.verified_outlined,
                size: 15,
                color: EggaColors.primaryBlue,
              ),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  'RENTAL KENDARAAN TERPERCAYA',
                  style: TextStyle(
                    color: EggaColors.primaryBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Headline utama menggunakan Text.rich agar mengikuti skala font responsif
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: isMobile ? 28 : 42,
              fontWeight: FontWeight.w800,
              color: EggaColors.textDark,
              height: 1.18,
              letterSpacing: -0.6,
            ),
            children: const <InlineSpan>[
              TextSpan(text: 'Sewa Mobil Nyaman, '),
              TextSpan(
                text: 'Cepat & Terpercaya',
                style: TextStyle(
                  color: EggaColors.primaryBlue,
                  decoration: TextDecoration.underline,
                  decorationColor: EggaColors.skyAccent,
                  decorationThickness: 2.2,
                ),
              ),
              TextSpan(text: ' untuk Setiap Perjalanan Anda.'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Subjudul deskripsi
        const Text(
          'Solusi mobilitas modern bersama EGGA GROUP CAR RENTAL dengan armada prima terawat berkala. Nikmati fleksibilitas sewa lepas kunci untuk kebebasan berkendara atau gunakan layanan pengemudi profesional bersertifikat.',
          style: TextStyle(
            color: EggaColors.textMuted,
            fontSize: 15.5,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 26),

        // Baris 3 statistik berikon
        const Wrap(
          spacing: 24,
          runSpacing: 14,
          children: <Widget>[
            _HeroStatItem(
              icon: Icons.speed_rounded,
              value: '15.000+',
              label: 'Perjalanan Sukses',
            ),
            _HeroStatItem(
              icon: Icons.cleaning_services_outlined,
              value: '100%',
              label: 'Higienis & Steril',
            ),
            _HeroStatItem(
              icon: Icons.support_agent_rounded,
              value: '24/7',
              label: 'Bantuan Darurat',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFloatingSearchBox(BuildContext context, double screenWidth) {
    final bool isWide = screenWidth >= 1060;

    return Container(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      decoration: softCardDecoration(
        radius: 22,
        shadowAlpha: 0.08,
        shadowBlur: 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Baris Atas: Tab ChoiceChip & Badge Diskon 15%
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _buildModeChip(
                    label: 'Lepas Kunci',
                    icon: Icons.vpn_key_outlined,
                    selected: serviceMode == RentalServiceMode.lepasKunci,
                    onTap: () =>
                        onServiceModeChanged(RentalServiceMode.lepasKunci),
                  ),
                  _buildModeChip(
                    label: 'Dengan Supir',
                    icon: Icons.person_outline_rounded,
                    selected: serviceMode == RentalServiceMode.denganSupir,
                    onTap: () =>
                        onServiceModeChanged(RentalServiceMode.denganSupir),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 18),

          // Input Form Horizontal (Desktop) / Vertikal (Mobile)
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(flex: 7, child: _buildLocationInput()),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: _buildDateTimeField(
                    label: 'Mulai Sewa',
                    dateText: _formatDate(startDate),
                    timeText: _formatTime(startTime),
                    onDateTap: onPickStartDate,
                    onTimeTap: onPickStartTime,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: _buildDateTimeField(
                    label: 'Selesai Sewa',
                    dateText: _formatDate(endDate),
                    timeText: _formatTime(endTime),
                    onDateTap: onPickEndDate,
                    onTimeTap: onPickEndTime,
                  ),
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: ElevatedButton.icon(
                    onPressed: onSearchSubmit,
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text(
                      'Cari Mobil Tersedia',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EggaColors.primaryBlue,
                      foregroundColor: EggaColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildLocationInput(),
                const SizedBox(height: 12),
                _buildDateTimeField(
                  label: 'Mulai Sewa',
                  dateText: _formatDate(startDate),
                  timeText: _formatTime(startTime),
                  onDateTap: onPickStartDate,
                  onTimeTap: onPickStartTime,
                ),
                const SizedBox(height: 12),
                _buildDateTimeField(
                  label: 'Selesai Sewa',
                  dateText: _formatDate(endDate),
                  timeText: _formatTime(endTime),
                  onDateTap: onPickEndDate,
                  onTimeTap: onPickEndTime,
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: ElevatedButton.icon(
                    onPressed: onSearchSubmit,
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text(
                      'Cari Mobil Tersedia',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EggaColors.primaryBlue,
                      foregroundColor: EggaColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildModeChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      avatar: Icon(
        icon,
        size: 16,
        color: selected ? EggaColors.white : EggaColors.textMuted,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: selected ? EggaColors.white : EggaColors.textMuted,
        ),
      ),
      selectedColor: EggaColors.primaryBlue,
      backgroundColor: EggaColors.softBlueBg,
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildLocationInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Row(
          children: <Widget>[
            Icon(
              Icons.location_on_outlined,
              size: 15,
              color: EggaColors.primaryBlue,
            ),
            SizedBox(width: 5),
            Flexible(
              child: Text(
                'Lokasi Penjemputan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: EggaColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: locationController,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: EggaColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: kPickupAddressHint,
            hintStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF9CA3AF),
            ),
            filled: true,
            fillColor: EggaColors.softBlueBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: EggaColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: EggaColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: EggaColors.primaryBlue,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeField({
    required String label,
    required String? dateText,
    required String? timeText,
    required VoidCallback onDateTap,
    required VoidCallback onTimeTap,
  }) {
    final bool hasDate = dateText != null;
    final bool hasTime = timeText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.calendar_today_outlined,
              size: 14,
              color: EggaColors.primaryBlue,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: EggaColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              flex: 11,
              child: InkWell(
                onTap: onDateTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: EggaColors.softBlueBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EggaColors.borderLight),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          dateText ?? 'Pilih tanggal',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                hasDate ? FontWeight.w600 : FontWeight.w500,
                            color: hasDate
                                ? EggaColors.textDark
                                : const Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.date_range_outlined,
                        size: 16,
                        color: hasDate
                            ? EggaColors.textMuted
                            : const Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 8,
              child: InkWell(
                onTap: onTimeTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: EggaColors.softBlueBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EggaColors.borderLight),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          timeText ?? 'Jam',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                hasTime ? FontWeight.w600 : FontWeight.w500,
                            color: hasTime
                                ? EggaColors.textDark
                                : const Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: hasTime
                            ? EggaColors.textMuted
                            : const Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroStatItem extends StatelessWidget {
  const _HeroStatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: EggaColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: 20, color: EggaColors.primaryBlue),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              value,
              style: const TextStyle(
                color: EggaColors.textDark,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: EggaColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}
