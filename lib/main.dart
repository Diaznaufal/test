import 'package:material_ui/material_ui.dart';

import 'models/rental_models.dart';
import 'widgets/booking_auth_dialogs.dart';
import 'widgets/custom_pickers.dart';
import 'widgets/fleet_catalog_section.dart';
import 'widgets/hero_search_section.dart';
import 'widgets/navbar_section.dart';
import 'widgets/services_pricing_sections.dart';
import 'widgets/testimonials_faq_footer_sections.dart';

void main() {
  runApp(const EggaGroupRentalApp());
}

double resolveResponsiveTextScale(double screenWidth) {
  if (screenWidth >= 960) return 1.25;
  if (screenWidth >= 600) return 1.16;
  return 1.10;
}

class EggaGroupRentalApp extends StatelessWidget {
  const EggaGroupRentalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EGGA GROUP CAR RENTAL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: EggaColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: EggaColors.primaryBlue,
          primary: EggaColors.primaryBlue,
          surface: EggaColors.white,
        ),
      ),
      builder: (BuildContext context, Widget? child) {
        final MediaQueryData mq = MediaQuery.of(context);
        final double factor = resolveResponsiveTextScale(mq.size.width);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(mq.textScaler.scale(factor)),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const EggaLandingPage(),
    );
  }
}

class EggaLandingPage extends StatefulWidget {
  const EggaLandingPage({super.key});

  @override
  State<EggaLandingPage> createState() => _EggaLandingPageState();
}

class _EggaLandingPageState extends State<EggaLandingPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _locationController = TextEditingController();

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _armadaKey = GlobalKey();
  final GlobalKey _paketKey = GlobalKey();
  final GlobalKey _layananKey = GlobalKey();
  final GlobalKey _testimoniKey = GlobalKey();
  final GlobalKey _faqKey = GlobalKey();

  late final List<NavItemTarget> _navItems = <NavItemTarget>[
    NavItemTarget(label: 'Pilihan Armada', key: _armadaKey),
    NavItemTarget(label: 'Paket Sewa', key: _paketKey),
    NavItemTarget(label: 'Layanan', key: _layananKey),
    NavItemTarget(label: 'Testimoni', key: _testimoniKey),
  ];

  String _activeNavLabel = 'Beranda';
  RentalServiceMode _serviceMode = RentalServiceMode.lepasKunci;
  FleetCategory _selectedCategory = FleetCategory.semua;
  DateTime? _startDate;
  TimeOfDay? _startTime;
  DateTime? _endDate;
  TimeOfDay? _endTime;
  String? _activeSearchSummary;
  String? _loggedInUser;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollUpdateNavbar);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScrollUpdateNavbar);
    _scrollController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onScrollUpdateNavbar() {
    if (!mounted || !_scrollController.hasClients) return;
    if (_scrollController.offset <= 24) {
      if (_activeNavLabel != 'Beranda') {
        setState(() => _activeNavLabel = 'Beranda');
      }
      return;
    }

    String bestLabel = _activeNavLabel;
    double bestDy = double.negativeInfinity;

    for (final NavItemTarget item in _navItems) {
      final RenderObject? ro = item.key.currentContext?.findRenderObject();
      if (ro is! RenderBox || !ro.hasSize) continue;
      final double dy = ro.localToGlobal(Offset.zero).dy;
      if (dy <= 180 && dy > bestDy) {
        bestDy = dy;
        bestLabel = item.label;
      }
    }

    if (bestLabel != _activeNavLabel) {
      setState(() => _activeNavLabel = bestLabel);
    }
  }

  int get _rentalDays {
    if (_startDate == null || _endDate == null) return 3;
    final DateTime s = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
    );
    final DateTime e = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
    final int diff = e.difference(s).inDays;
    return diff >= 1 ? diff : 1;
  }

  void _scrollToSection(GlobalKey key, [String? navLabel]) {
    if (navLabel != null) {
      setState(() => _activeNavLabel = navLabel);
    }
    final BuildContext? ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _pickStartDate() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showEggaDatePicker(
      context,
      title: 'Tanggal Mulai Sewa',
      initialDate: _startDate ?? today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked;
      if (_endDate != null && !_endDate!.isAfter(picked)) {
        _endDate = picked.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _pickEndDate() async {
    final DateTime now = DateTime.now();
    final DateTime baseStart =
        _startDate ?? DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showEggaDatePicker(
      context,
      title: 'Tanggal Selesai Sewa',
      initialDate: (_endDate != null && _endDate!.isAfter(baseStart))
          ? _endDate!
          : baseStart.add(const Duration(days: 1)),
      firstDate: baseStart,
      lastDate: baseStart.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _endDate = picked);
  }

  Future<void> _pickStartTime() async {
    final TimeOfDay? picked = await showEggaTimePicker(
      context,
      title: 'Jam Mulai Sewa',
      initialTime: _startTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final TimeOfDay? picked = await showEggaTimePicker(
      context,
      title: 'Jam Selesai Sewa',
      initialTime: _endTime ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked != null) setState(() => _endTime = picked);
  }

  String _formatDateLabel(DateTime dt) {
    final String d = dt.day.toString().padLeft(2, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _formatTimeLabel(TimeOfDay t) {
    final String h = t.hour.toString().padLeft(2, '0');
    final String m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _handleSearchSubmit() {
    final String location = _locationController.text.trim().isEmpty
        ? kDefaultPickupArea
        : _locationController.text.trim();
    final String modeLabel = _serviceMode == RentalServiceMode.lepasKunci
        ? 'Lepas Kunci'
        : 'Dengan Supir';

    final String scheduleInfo;
    if (_startDate != null && _endDate != null) {
      final String sTime = _startTime != null
          ? ' ${_formatTimeLabel(_startTime!)}'
          : '';
      final String eTime = _endTime != null
          ? ' ${_formatTimeLabel(_endTime!)}'
          : '';
      scheduleInfo =
          '$_rentalDays Hari (${_formatDateLabel(_startDate!)}$sTime – ${_formatDateLabel(_endDate!)}$eTime)';
    } else if (_startDate != null) {
      scheduleInfo = 'Mulai ${_formatDateLabel(_startDate!)}';
    } else {
      scheduleInfo = 'Jadwal fleksibel';
    }

    setState(() {
      _activeSearchSummary =
          'Menampilkan armada tersedia: $modeLabel • $scheduleInfo di $location — Diskon Online 15% aktif.';
    });
    _scrollToSection(_armadaKey, 'Pilihan Armada');
  }

  Future<void> _openAuthModal() async {
    final String? name = await showAuthDialog(context);
    if (name != null && mounted) {
      setState(() => _loggedInUser = name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: EggaColors.primaryBlue,
          content: Text('Selamat datang, $name! Anda berhasil masuk.'),
        ),
      );
    }
  }

  void _openBookingModal({
    CarUnit? car,
    RentalPackageType package = RentalPackageType.harian,
  }) {
    showBookingDialog(
      context,
      initialCar: car,
      initialPackage: package,
      initialMode: _serviceMode,
      initialLocation: _locationController.text.trim(),
      prefilledName: _loggedInUser,
      rentalDays: _rentalDays,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EggaColors.white,
      appBar: EggaNavBar(
        navItems: _navItems,
        activeSectionLabel: _activeNavLabel,
        loggedInUserName: _loggedInUser,
        onLogoTap: () => _scrollToSection(_heroKey, 'Beranda'),
        onNavTap: (NavItemTarget item) =>
            _scrollToSection(item.key, item.label),
        onAuthTap: _openAuthModal,
        onBookNowTap: () => _openBookingModal(),
      ),
      drawer: EggaMobileDrawer(
        navItems: _navItems,
        activeSectionLabel: _activeNavLabel,
        loggedInUserName: _loggedInUser,
        onLogoTap: () => _scrollToSection(_heroKey, 'Beranda'),
        onNavTap: (NavItemTarget item) =>
            _scrollToSection(item.key, item.label),
        onAuthTap: _openAuthModal,
        onBookNowTap: () => _openBookingModal(),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: <Widget>[
            // 2. Hero Section & Floating Search Card
            KeyedSubtree(
              key: _heroKey,
              child: HeroSearchSection(
                serviceMode: _serviceMode,
                onServiceModeChanged: (RentalServiceMode mode) =>
                    setState(() => _serviceMode = mode),
                locationController: _locationController,
                startDate: _startDate,
                startTime: _startTime,
                endDate: _endDate,
                endTime: _endTime,
                onPickStartDate: _pickStartDate,
                onPickStartTime: _pickStartTime,
                onPickEndDate: _pickEndDate,
                onPickEndTime: _pickEndTime,
                onSearchSubmit: _handleSearchSubmit,
                onFeaturedCarTap: (CarUnit unit) =>
                    _openBookingModal(car: unit),
              ),
            ),

            // 3. Katalog Armada Pilihan
            KeyedSubtree(
              key: _armadaKey,
              child: FleetCatalogSection(
                selectedCategory: _selectedCategory,
                onCategorySelected: (FleetCategory cat) =>
                    setState(() => _selectedCategory = cat),
                activeSearchSummary: _activeSearchSummary,
                onResetSearch: () =>
                    setState(() => _activeSearchSummary = null),
                onQuickBook: (CarUnit car) => _openBookingModal(car: car),
              ),
            ),

            // 4. Keunggulan Layanan
            KeyedSubtree(
              key: _layananKey,
              child: const ServiceExcellenceSection(),
            ),

            // 5. Pilihan Paket Hemat (Pricing)
            KeyedSubtree(
              key: _paketKey,
              child: PricingPackagesSection(
                onSelectPackage: (RentalPackageType type) {
                  final CarUnit defaultCar = type == RentalPackageType.bulanan
                      ? kFleetUnits[2]
                      : kFleetUnits.first;
                  _openBookingModal(car: defaultCar, package: type);
                },
              ),
            ),

            // 6. Testimoni Pelanggan
            KeyedSubtree(
              key: _testimoniKey,
              child: const TestimonialsSection(),
            ),

            // 7. FAQ (Pusat Bantuan)
            KeyedSubtree(key: _faqKey, child: const FaqSection()),

            // 8. Banner CTA Bawah
            BottomCtaBannerSection(
              onChooseCarTap: () =>
                  _scrollToSection(_armadaKey, 'Pilihan Armada'),
              onWhatsappConsultTap: () => _openBookingModal(),
            ),

            // Footer
            EggaFooterSection(
              onNavigateArmada: () =>
                  _scrollToSection(_armadaKey, 'Pilihan Armada'),
              onNavigateLayanan: () => _scrollToSection(_layananKey, 'Layanan'),
              onNavigatePaket: () => _scrollToSection(_paketKey, 'Paket Sewa'),
              onNavigateFaq: () => _scrollToSection(_faqKey),
              onContactCs: () => _openBookingModal(),
            ),
          ],
        ),
      ),
    );
  }
}
