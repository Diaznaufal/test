import 'package:material_ui/material_ui.dart';

import '../models/rental_models.dart';
import 'scroll_reveal.dart';
import 'shared_ui.dart';

class ServiceExcellenceSection extends StatelessWidget {
  const ServiceExcellenceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      backgroundColor: EggaColors.softBlueBg,
      child: Column(
        children: <Widget>[
          const ScrollReveal(
            child: SectionHeaderBlock(
              eyebrow: 'KEUNGGULAN LAYANAN',
              title: 'Ketenangan Pikiran di Setiap Kilometer',
              subtitle: 'Kami menyingkirkan kerumitan birokrasi rental konvensional dengan sistem verifikasi digital instan dan jaminan perlindungan tanpa syarat tersembunyi.',
              centered: true,
            ),
          ),
          const SizedBox(height: 40),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double w = constraints.maxWidth;
              final int columns = w >= 1020 ? 4 : (w >= 620 ? 2 : 1);

              if (columns == 1) {
                return Column(
                  children: List<Widget>.generate(
                    kServiceFeatures.length,
                    (int index) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ScrollReveal(
                        delay: Duration(milliseconds: index * 70),
                        child: _FeatureCard(item: kServiceFeatures[index]),
                      ),
                    ),
                  ),
                );
              }

              final List<Widget> rows = <Widget>[];
              for (int i = 0; i < kServiceFeatures.length; i += columns) {
                final List<ServiceFeatureItem> slice = kServiceFeatures.sublist(
                  i,
                  (i + columns > kServiceFeatures.length)
                      ? kServiceFeatures.length
                      : i + columns,
                );
                rows.add(
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i + columns < kServiceFeatures.length ? 20 : 0,
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int j = 0; j < columns; j++) ...<Widget>[
                            if (j > 0) const SizedBox(width: 20),
                            Expanded(
                              child: j < slice.length
                                  ? ScrollReveal(
                                      delay: Duration(milliseconds: j * 90),
                                      child: _FeatureCard(item: slice[j]),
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

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.item});

  final ServiceFeatureItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: softCardDecoration(radius: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.iconColor, size: 24),
          ),
          const SizedBox(height: 18),
          Text(
            item.title,
            style: const TextStyle(
              color: EggaColors.textDark,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.description,
            style: const TextStyle(
              color: EggaColors.textMuted,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class PricingPackagesSection extends StatelessWidget {
  const PricingPackagesSection({super.key, required this.onSelectPackage});

  final ValueChanged<RentalPackageType> onSelectPackage;

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      backgroundColor: EggaColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isDesktop = constraints.maxWidth >= 900;
              const Widget header = SectionHeaderBlock(
                eyebrow: 'PILIHAN PAKET HEMAT',
                title: 'Skema Sewa Sesuai Kebutuhan Anda',
                subtitle: 'Dari kebutuhan darurat satu hari hingga pengelolaan armada korporat bulanan tanpa beban depresiasi aset.',
              );
              final Widget corporateChip = SizedBox.shrink();

              if (isDesktop) {
                return ScrollReveal(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(child: header),
                      const SizedBox(width: 24),
                      corporateChip,
                    ],
                  ),
                );
              }
              return ScrollReveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    header,
                    const SizedBox(height: 18),
                    corporateChip,
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 44),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isDesktop = constraints.maxWidth >= 960;
              if (isDesktop) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (
                        int i = 0;
                        i < kPricingPackages.length;
                        i++
                      ) ...<Widget>[
                        if (i > 0) const SizedBox(width: 24),
                        Expanded(
                          child: ScrollReveal(
                            delay: Duration(milliseconds: i * 100),
                            child: _PricingCard(
                              plan: kPricingPackages[i],
                              stretchHeight: true,
                              onSelect: () =>
                                  onSelectPackage(kPricingPackages[i].type),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }
              return Column(
                children: List<Widget>.generate(kPricingPackages.length, (
                  int index,
                ) {
                  final RentalPackagePlan plan = kPricingPackages[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      top: plan.isPopular ? 16 : 0,
                      bottom: 20,
                    ),
                    child: ScrollReveal(
                      delay: Duration(milliseconds: index * 80),
                      child: _PricingCard(
                        plan: plan,
                        stretchHeight: false,
                        onSelect: () => onSelectPackage(plan.type),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({
    required this.plan,
    required this.stretchHeight,
    required this.onSelect,
  });

  final RentalPackagePlan plan;
  final bool stretchHeight;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
      decoration: softCardDecoration(
        radius: 22,
        borderColor: plan.isPopular
            ? EggaColors.primaryBlue
            : const Color(0xFFE5E7EB),
        borderWidth: plan.isPopular ? 2.2 : 1,
        shadowAlpha: plan.isPopular ? 0.14 : 0.05,
        shadowBlur: plan.isPopular ? 36 : 24,
      ),
      child: Column(
        mainAxisSize: stretchHeight ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            plan.eyebrow,
            style: TextStyle(
              color: plan.isPopular
                  ? EggaColors.primaryBlue
                  : EggaColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            plan.title,
            style: const TextStyle(
              color: EggaColors.textDark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.subtitle,
            style: const TextStyle(
              color: EggaColors.textMuted,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Mulai dari',
            style: TextStyle(fontSize: 12, color: EggaColors.textMuted),
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            children: <Widget>[
              Text(
                plan.priceLabel,
                style: TextStyle(
                  color: plan.isPopular
                      ? EggaColors.primaryBlue
                      : EggaColors.textDark,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  plan.periodLabel,
                  style: const TextStyle(
                    color: EggaColors.textMuted,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 18),
          ...plan.features.map(
            (({String text, bool included}) feature) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    feature.included
                        ? Icons.check_circle_outline_rounded
                        : Icons.remove_rounded,
                    size: 18,
                    color: feature.included
                        ? EggaColors.primaryBlue
                        : const Color(0xFF9CA3AF),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      feature.text,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: feature.included
                            ? EggaColors.textDark
                            : const Color(0xFF9CA3AF),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (stretchHeight) const Spacer(),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onSelect,
            style: ElevatedButton.styleFrom(
              backgroundColor: plan.isPopular
                  ? EggaColors.primaryBlue
                  : EggaColors.softBlueChip,
              foregroundColor: plan.isPopular
                  ? EggaColors.white
                  : EggaColors.primaryBlue,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              plan.buttonLabel,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (!plan.isPopular || plan.popularBadge == null) {
      return card;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        card,
        Positioned(
          top: -14,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: EggaColors.primaryBlue,
                borderRadius: BorderRadius.circular(999),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: EggaColors.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                plan.popularBadge!,
                style: const TextStyle(
                  color: EggaColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
