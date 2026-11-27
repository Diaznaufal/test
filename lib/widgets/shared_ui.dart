import 'package:material_ui/material_ui.dart';

import '../models/rental_models.dart';

import 'package:flutter_svg/flutter_svg.dart';

/// Kontainer pembungkus maksimal lebar 1240px dengan padding responsif.
class SectionContainer extends StatelessWidget {
  const SectionContainer({
    super.key,
    required this.child,
    this.backgroundColor = Colors.transparent,
    this.padding,
  });

  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double horizontalPad = width >= 1024 ? 32 : (width >= 600 ? 24 : 16);

    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding:
          padding ??
          EdgeInsets.symmetric(horizontal: horizontalPad, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1220),
          child: child,
        ),
      ),
    );
  }
}

/// Logo EGGA GROUP CAR RENTAL dari assets/logo.png dengan fallback aman.
class EggaBrandLogo extends StatelessWidget {
  const EggaBrandLogo({super.key, this.height = 36, this.onTap});

  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget logo = SvgPicture.asset(
      'assets/egga_group.svg',
      height: height,
      fit: BoxFit.contain,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.directions_car_filled_rounded,
                  color: EggaColors.primaryBlue,
                  size: height * 0.75,
                ),
                const SizedBox(width: 8),
                const Text(
                  'EGGA GROUP',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: EggaColors.textDark,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            );
          },
    );

    if (onTap == null) return logo;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: logo,
      ),
    );
  }
}

/// Judul section standar (eyebrow biru + heading besar + subjudul opsional).
class SectionHeaderBlock extends StatelessWidget {
  const SectionHeaderBlock({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.centered = false,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 600;
    final CrossAxisAlignment align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      children: <Widget>[
        Text(
          eyebrow,
          textAlign: textAlign,
          style: const TextStyle(
            color: EggaColors.primaryBlue,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: textAlign,
          style: TextStyle(
            color: EggaColors.textDark,
            fontSize: isMobile ? 26 : 34,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -0.4,
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              subtitle!,
              textAlign: textAlign,
              style: const TextStyle(
                color: EggaColors.textMuted,
                fontSize: 15,
                height: 1.55,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// BoxDecoration kartu standar dengan sudut membulat & bayangan lembut.
BoxDecoration softCardDecoration({
  Color color = EggaColors.white,
  double radius = 20,
  Color borderColor = const Color(0xFFEFF2F7),
  double borderWidth = 1,
  double shadowAlpha = 0.06,
  double shadowBlur = 26,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: borderWidth),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: shadowAlpha),
        blurRadius: shadowBlur,
        offset: const Offset(0, 10),
      ),
    ],
  );
}
