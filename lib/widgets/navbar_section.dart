import 'package:material_ui/material_ui.dart';

import '../models/rental_models.dart';
import 'shared_ui.dart';

class NavItemTarget {
  const NavItemTarget({required this.label, required this.key});

  final String label;
  final GlobalKey key;
}

class EggaNavBar extends StatelessWidget implements PreferredSizeWidget {
  const EggaNavBar({
    super.key,
    required this.navItems,
    required this.activeSectionLabel,
    required this.onNavTap,
    required this.onAuthTap,
    required this.onBookNowTap,
    required this.onLogoTap,
    this.loggedInUserName,
  });

  final List<NavItemTarget> navItems;
  final String activeSectionLabel;
  final ValueChanged<NavItemTarget> onNavTap;
  final VoidCallback onAuthTap;
  final VoidCallback onBookNowTap;
  final VoidCallback onLogoTap;
  final String? loggedInUserName;

  @override
  Size get preferredSize => const Size.fromHeight(78);

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDesktop = screenWidth >= 1000;
    final bool showAuthTextOnBar = screenWidth >= 540;

    return Material(
      color: EggaColors.white,
      elevation: 0,
      child: Container(
        height: preferredSize.height,
        decoration: const BoxDecoration(
          color: EggaColors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: Row(
              children: <Widget>[
                if (!isDesktop) ...<Widget>[
                  Builder(
                    builder: (BuildContext ctx) {
                      return IconButton(
                        tooltip: 'Menu Navigasi',
                        onPressed: () => Scaffold.of(ctx).openDrawer(),
                        icon: const Icon(
                          Icons.menu_rounded,
                          color: EggaColors.textDark,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                ],

                // Kiri: Logo Aset (assets/egga_group.svg)
                EggaBrandLogo(height: 38, onTap: onLogoTap),

                // Tengah (Desktop): Menu navigasi smooth scroll
                if (isDesktop)
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: navItems
                              .where(
                                (NavItemTarget item) =>
                                    item.label.trim().isNotEmpty,
                              )
                              .map((NavItemTarget item) {
                            final bool isActive =
                                item.label == activeSectionLabel;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: TextButton(
                                onPressed: () => onNavTap(item),
                                style: TextButton.styleFrom(
                                  foregroundColor: isActive
                                      ? EggaColors.primaryBlue
                                      : EggaColors.textMuted,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),

                // Kanan: Masuk / Daftar & Sewa Sekarang
                if (showAuthTextOnBar) ...<Widget>[
                  TextButton(
                    onPressed: onAuthTap,
                    style: TextButton.styleFrom(
                      foregroundColor: EggaColors.textDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      loggedInUserName ?? 'Masuk / Daftar',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EggaMobileDrawer extends StatelessWidget {
  const EggaMobileDrawer({
    super.key,
    required this.navItems,
    required this.activeSectionLabel,
    required this.onNavTap,
    required this.onAuthTap,
    required this.onBookNowTap,
    this.onLogoTap,
    this.loggedInUserName,
  });

  final List<NavItemTarget> navItems;
  final String activeSectionLabel;
  final ValueChanged<NavItemTarget> onNavTap;
  final VoidCallback onAuthTap;
  final VoidCallback onBookNowTap;
  final VoidCallback? onLogoTap;
  final String? loggedInUserName;

  @override
  Widget build(BuildContext context) {
    final List<NavItemTarget> visibleItems = navItems
        .where((NavItemTarget item) => item.label.trim().isNotEmpty)
        .toList();

    return Drawer(
      backgroundColor: EggaColors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: EggaBrandLogo(
                      height: 34,
                      onTap: onLogoTap == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              onLogoTap!();
                            },
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: visibleItems.map((NavItemTarget item) {
                  final bool active = item.label == activeSectionLabel;
                  return ListTile(
                    selected: active,
                    selectedTileColor: EggaColors.softBlueBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? EggaColors.primaryBlue
                            : EggaColors.textDark,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: active
                          ? EggaColors.primaryBlue
                          : EggaColors.textMuted,
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onNavTap(item);
                    },
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onAuthTap();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: EggaColors.textDark,
                      side: const BorderSide(color: EggaColors.borderLight),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      loggedInUserName ?? 'Masuk / Daftar',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onBookNowTap();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EggaColors.primaryBlue,
                      foregroundColor: EggaColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Sewa Sekarang',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
