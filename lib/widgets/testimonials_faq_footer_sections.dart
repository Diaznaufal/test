import 'package:material_ui/material_ui.dart';

import '../models/rental_models.dart';
import 'scroll_reveal.dart';
import 'shared_ui.dart';

class TestimonialsSection extends StatelessWidget {
  const TestimonialsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      backgroundColor: EggaColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isDesktop = constraints.maxWidth >= 860;
              const Widget header = SectionHeaderBlock(
                eyebrow: 'KISAH PERJALANAN NYATA',
                title: 'Dipercaya oleh Ribuan Penyewa',
              );
              const Widget ratingRow = Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  _FiveGoldStars(size: 20),
                  Text(
                    '4.9 / 5.0',
                    style: TextStyle(
                      color: EggaColors.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '(3.420+ Ulasan Google)',
                    style: TextStyle(
                      color: EggaColors.textMuted,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              );

              if (isDesktop) {
                return const ScrollReveal(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(child: header),
                      SizedBox(width: 24),
                      ratingRow,
                    ],
                  ),
                );
              }
              return const ScrollReveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[header, SizedBox(height: 14), ratingRow],
                ),
              );
            },
          ),
          const SizedBox(height: 36),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isDesktop = constraints.maxWidth >= 900;
              if (isDesktop) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (
                        int i = 0;
                        i < kTestimonials.length;
                        i++
                      ) ...<Widget>[
                        if (i > 0) const SizedBox(width: 22),
                        Expanded(
                          child: ScrollReveal(
                            delay: Duration(milliseconds: i * 100),
                            child: _TestimonialCard(
                              testimonial: kTestimonials[i],
                              stretchHeight: true,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }
              return Column(
                children: List<Widget>.generate(
                  kTestimonials.length,
                  (int index) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: ScrollReveal(
                      delay: Duration(milliseconds: index * 80),
                      child: _TestimonialCard(
                        testimonial: kTestimonials[index],
                        stretchHeight: false,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({
    required this.testimonial,
    required this.stretchHeight,
  });

  final CustomerTestimonial testimonial;
  final bool stretchHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: softCardDecoration(radius: 20),
      child: Column(
        mainAxisSize: stretchHeight ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _FiveGoldStars(size: 16),
          const SizedBox(height: 16),
          Text(
            testimonial.quote,
            style: const TextStyle(
              color: EggaColors.textMuted,
              fontSize: 13.5,
              height: 1.65,
            ),
          ),
          if (stretchHeight) const Spacer(),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 22,
                backgroundColor: EggaColors.softBlueChip,
                backgroundImage: AssetImage(testimonial.avatarAsset),
                onBackgroundImageError: (Object error, StackTrace? stack) {},
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      testimonial.name,
                      style: const TextStyle(
                        color: EggaColors.textDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      testimonial.tripMeta,
                      style: const TextStyle(
                        color: EggaColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FiveGoldStars extends StatelessWidget {
  const _FiveGoldStars({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(
        5,
        (_) =>
            Icon(Icons.star_rounded, size: size, color: EggaColors.amberGold),
      ),
    );
  }
}

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      backgroundColor: EggaColors.softBlueBg,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: <Widget>[
              const ScrollReveal(
                child: SectionHeaderBlock(
                  eyebrow: 'PUSAT BANTUAN',
                  title: 'Pertanyaan yang Sering Diajukan',
                  subtitle: 'Semua yang perlu Anda ketahui tentang syarat rental, kebijakan deposit, dan jangkauan wilayah kami.',
                  centered: true,
                ),
              ),
              const SizedBox(height: 32),
              ...List<Widget>.generate(kFaqItems.length, (int index) {
                final FaqItemData item = kFaqItems[index];
                return ScrollReveal(
                  delay: Duration(milliseconds: index * 75),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: softCardDecoration(
                      radius: 16,
                      shadowAlpha: 0.04,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: ExpansionTile(
                        backgroundColor: EggaColors.white,
                        collapsedBackgroundColor: EggaColors.white,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        iconColor: EggaColors.primaryBlue,
                        collapsedIconColor: EggaColors.primaryBlue,
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 8,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          22,
                          0,
                          22,
                          18,
                        ),
                        title: Text(
                          item.question,
                          style: const TextStyle(
                            color: EggaColors.textDark,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        children: <Widget>[
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 12),
                          Text(
                            item.answer,
                            style: const TextStyle(
                              color: EggaColors.textMuted,
                              fontSize: 13.5,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class BottomCtaBannerSection extends StatelessWidget {
  const BottomCtaBannerSection({
    super.key,
    required this.onChooseCarTap,
    required this.onWhatsappConsultTap,
  });

  final VoidCallback onChooseCarTap;
  final VoidCallback onWhatsappConsultTap;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isDesktop = width >= 960;
    final bool isMobile = width < 600;

    return SectionContainer(
      backgroundColor: EggaColors.white,
      child: ScrollReveal(
        child: Container(
          padding: EdgeInsets.all(isDesktop ? 48 : 26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                EggaColors.primaryBlue,
                EggaColors.primaryBlueDark,
              ],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: EggaColors.primaryBlue.withValues(alpha: 0.28),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: isDesktop
              ? Row(
                  children: <Widget>[
                    Expanded(flex: 7, child: _buildLeftContent(isMobile)),
                    const SizedBox(width: 36),
                    Expanded(flex: 5, child: _buildRightMetrics()),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildLeftContent(isMobile),
                    const SizedBox(height: 28),
                    _buildRightMetrics(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildLeftContent(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: EggaColors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: EggaColors.white.withValues(alpha: 0.2)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.auto_awesome, size: 14, color: EggaColors.white),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Promo Pengguna Baru Terbatas',
                  style: TextStyle(
                    color: EggaColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Siap Memulai Perjalanan Nyaman Anda Hari Ini?',
          style: TextStyle(
            color: EggaColors.white,
            fontSize: isMobile ? 26 : 36,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Daftar sekarang dan nikmati cashback langsung Rp 100.000 untuk reservasi pertama Anda bersama EGGA GROUP CAR RENTAL. Proses serah terima unit dijamin tepat waktu.',
          style: TextStyle(
            color: Color(0xFFDBEAFE),
            fontSize: 14.5,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            ElevatedButton(
              onPressed: onChooseCarTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: EggaColors.white,
                foregroundColor: EggaColors.primaryBlue,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Pilih Mobil Sekarang',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onWhatsappConsultTap,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
              label: const Text(
                'Konsultasi WhatsApp',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: EggaColors.white.withValues(alpha: 0.14),
                foregroundColor: EggaColors.white,
                side: BorderSide(
                  color: EggaColors.white.withValues(alpha: 0.32),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRightMetrics() {
    return const Row(
      children: <Widget>[
        Expanded(
          child: _GlassMetricCard(
            value: '99.4%',
            label: 'Ketepatan Serah Terima',
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: _GlassMetricCard(
            value: '< 10 Menit',
            label: 'Persetujuan Digital',
          ),
        ),
      ],
    );
  }
}

class _GlassMetricCard extends StatelessWidget {
  const _GlassMetricCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: EggaColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EggaColors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: EggaColors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFDBEAFE),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class EggaFooterSection extends StatelessWidget {
  const EggaFooterSection({
    super.key,
    required this.onNavigateArmada,
    required this.onNavigateLayanan,
    required this.onNavigatePaket,
    required this.onNavigateFaq,
    required this.onContactCs,
  });

  final VoidCallback onNavigateArmada;
  final VoidCallback onNavigateLayanan;
  final VoidCallback onNavigatePaket;
  final VoidCallback onNavigateFaq;
  final VoidCallback onContactCs;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: EggaColors.softBlueBg,
      padding: const EdgeInsets.fromLTRB(16, 52, 16, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ScrollReveal(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double w = constraints.maxWidth;
                    if (w >= 960) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 4, child: _buildBrandColumn()),
                          const SizedBox(width: 28),
                          Expanded(flex: 2, child: _buildServiceLinks()),
                          const SizedBox(width: 24),
                          Expanded(flex: 3, child: _buildHelpLinks()),
                          const SizedBox(width: 24),
                          Expanded(flex: 3, child: _buildSecurityBadges()),
                        ],
                      );
                    }
                    if (w >= 620) {
                      return Column(
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: _buildBrandColumn()),
                              const SizedBox(width: 24),
                              Expanded(child: _buildServiceLinks()),
                            ],
                          ),
                          const SizedBox(height: 28),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: _buildHelpLinks()),
                              const SizedBox(width: 24),
                              Expanded(child: _buildSecurityBadges()),
                            ],
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _buildBrandColumn(),
                        const SizedBox(height: 28),
                        _buildServiceLinks(),
                        const SizedBox(height: 24),
                        _buildHelpLinks(),
                        const SizedBox(height: 24),
                        _buildSecurityBadges(),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 36),
              const Divider(height: 1, color: EggaColors.borderLight),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 10,
                spacing: 20,
                children: <Widget>[
                  const Text(
                    '© 2026 EGGA GROUP CAR RENTAL. Seluruh hak cipta dilindungi undang-undang.',
                    style: TextStyle(
                      color: EggaColors.textMuted,
                      fontSize: 12.5,
                    ),
                  ),
                  Wrap(
                    spacing: 18,
                    children: <Widget>[
                      _FooterTextLink(
                        'Kebijakan Privasi',
                        onTap: onNavigateFaq,
                      ),
                      _FooterTextLink(
                        'Syarat Penggunaan',
                        onTap: onNavigateFaq,
                      ),
                      _FooterTextLink('Sitemap', onTap: onNavigateArmada),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const EggaBrandLogo(height: 40),
        const SizedBox(height: 14),
        const Text(
          'Solusi mobilitas modern dan rental armada terdepan EGGA GROUP CAR RENTAL dengan standar pemeliharaan tertinggi, transparansi harga mutlak, dan proses pemesanan instan.',
          style: TextStyle(
            color: EggaColors.textMuted,
            fontSize: 13.5,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            _FooterIconCircle(icon: Icons.phone_outlined, onTap: onContactCs),
            const SizedBox(width: 10),
            _FooterIconCircle(
              icon: Icons.mail_outline_rounded,
              onTap: onContactCs,
            ),
            const SizedBox(width: 10),
            _FooterIconCircle(
              icon: Icons.location_on_outlined,
              onTap: onNavigateArmada,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServiceLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Layanan Sewa',
          style: TextStyle(
            color: EggaColors.textDark,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        _FooterTextLink('Sewa Lepas Kunci', onTap: onNavigateArmada),
        const SizedBox(height: 10),
        _FooterTextLink('Sewa dengan Supir', onTap: onNavigateArmada),
        const SizedBox(height: 10),
        _FooterTextLink('Paket Korporasi', onTap: onNavigatePaket),
        const SizedBox(height: 10),
        _FooterTextLink('Antar Jemput Bandara', onTap: onNavigateLayanan),
        const SizedBox(height: 10),
        _FooterTextLink('Sewa Jangka Panjang', onTap: onNavigatePaket),
      ],
    );
  }

  Widget _buildHelpLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Pusat Bantuan',
          style: TextStyle(
            color: EggaColors.textDark,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        _FooterTextLink('Syarat & Ketentuan', onTap: onNavigateFaq),
        const SizedBox(height: 10),
        _FooterTextLink('Kebijakan Privasi', onTap: onNavigateFaq),
        const SizedBox(height: 10),
        _FooterTextLink('Panduan Asuransi', onTap: onNavigateLayanan),
        const SizedBox(height: 10),
        _FooterTextLink('FAQ Rental', onTap: onNavigateFaq),
        const SizedBox(height: 10),
        _FooterTextLink('Hubungi CS 24/7', onTap: onContactCs),
      ],
    );
  }

  Widget _buildSecurityBadges() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Keamanan & Lisensi',
          style: TextStyle(
            color: EggaColors.textDark,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Seluruh kendaraan terproteksi asuransi comprehensive dan telematika real-time.',
          style: TextStyle(
            color: EggaColors.textMuted,
            fontSize: 13,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const <Widget>[
            _LicenseChip('ISO 9001:2015'),
            _LicenseChip('24/7 Telematics'),
            _LicenseChip('Secure Pay'),
          ],
        ),
      ],
    );
  }
}

class _FooterTextLink extends StatelessWidget {
  const _FooterTextLink(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          label,
          style: const TextStyle(color: EggaColors.textMuted, fontSize: 13.5),
        ),
      ),
    );
  }
}

class _FooterIconCircle extends StatelessWidget {
  const _FooterIconCircle({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: EggaColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: EggaColors.borderLight),
        ),
        child: Icon(icon, size: 17, color: EggaColors.primaryBlue),
      ),
    );
  }
}

class _LicenseChip extends StatelessWidget {
  const _LicenseChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: EggaColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EggaColors.borderLight),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: EggaColors.textDark,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
