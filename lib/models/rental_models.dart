import 'package:material_ui/material_ui.dart';

/// Palet warna resmi EGGA GROUP CAR RENTAL (Material 3).
abstract final class EggaColors {
  static const Color white = Color(0xFFFFFFFF);
  static const Color softBlueBg = Color(0xFFF4F7FE);
  static const Color softBlueChip = Color(0xFFEAF2FF);
  static const Color skyBadgeBg = Color(0xFFE0F2FE);
  static const Color skyBadgeText = Color(0xFF0369A1);
  static const Color skyAccent = Color(0xFF38BDF8);
  static const Color primaryBlue = Color(0xFF0B57D0);
  static const Color primaryBlueDark = Color(0xFF0842A0);
  static const Color textDark = Color(0xFF111827);
  static const Color textMuted = Color(0xFF4B5563);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color emeraldBg = Color(0xFFECFDF5);
  static const Color emeraldText = Color(0xFF047857);
  static const Color amberGold = Color(0xFFF59E0B);
}

enum RentalServiceMode { lepasKunci, denganSupir }

enum RentalPackageType { harian, mingguan, bulanan }

enum FleetCategory {
  semua('Semua Armada'),
  mpv('MPV Keluarga'),
  suv('SUV Tangguh'),
  city('City Car Ringkas'),
  luxury('Luxury VIP');

  const FleetCategory(this.label);
  final String label;
}

class CarUnit {
  const CarUnit({
    required this.id,
    required this.name,
    required this.badge,
    required this.yearMeta,
    required this.categories,
    required this.imageAsset,
    required this.galleryAssets,
    required this.seats,
    required this.transmission,
    required this.efficiency,
    required this.features,
    required this.pricePerDay,
    this.status = 'Tersedia',
  });

  final String id;
  final String name;
  final String badge;
  final String yearMeta;
  final List<FleetCategory> categories;
  final String imageAsset;
  final List<String> galleryAssets;
  final String seats;
  final String transmission;
  final String efficiency;
  final String features;
  final int pricePerDay;
  final String status;
}

class ServiceFeatureItem {
  const ServiceFeatureItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
}

class RentalPackagePlan {
  const RentalPackagePlan({
    required this.type,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.periodLabel,
    required this.buttonLabel,
    required this.features,
    this.isPopular = false,
    this.popularBadge,
  });

  final RentalPackageType type;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String priceLabel;
  final String periodLabel;
  final String buttonLabel;
  final List<({String text, bool included})> features;
  final bool isPopular;
  final String? popularBadge;
}

class CustomerTestimonial {
  const CustomerTestimonial({
    required this.name,
    required this.tripMeta,
    required this.quote,
    required this.avatarAsset,
  });

  final String name;
  final String tripMeta;
  final String quote;
  final String avatarAsset;
}

class FaqItemData {
  const FaqItemData({required this.question, required this.answer});

  final String question;
  final String answer;
}

String formatRupiah(int amount) {
  final String digits = amount.toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final int posFromRight = digits.length - i;
    buffer.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp $buffer';
}

const String kDefaultPickupArea = 'Area Purwakarta & Sekitarnya';
const String kPickupAddressHint =
    'Contoh: Stasiun Purwakarta, Jl. Veteran, atau alamat lengkap Anda';

/// Daftar area layanan utama Purwakarta (siap disambungkan ke data dinamis BE).
const List<String> kPickupLocations = <String>[
  'Pool EGGA GROUP Purwakarta (Jl. Veteran)',
  'Stasiun Kereta Api Purwakarta',
  'Kawasan Industri BIC (Bukit Indah City)',
  'Gerbang Tol Sadang / Cikopo',
  'Situ Buleud / Alun-Alun Purwakarta',
  'Area Jatiluhur, Plered & Sekitarnya',
];

const List<CarUnit> kFleetUnits = <CarUnit>[
  CarUnit(
    id: 'zenix',
    name: 'Toyota Innova Zenix Hybrid',
    badge: 'MPV Premium',
    yearMeta: 'Tahun 2024 • Model Generasi V',
    categories: <FleetCategory>[FleetCategory.mpv],
    imageAsset: 'assets/images/car-zenix.jpg',
    galleryAssets: <String>[
      'assets/images/car-zenix.jpg',
      'assets/images/hero-zenix.jpg',
      'assets/images/car-zenix-interior.jpg',
    ],
    seats: '7 Kursi',
    transmission: 'Otomatis (e-CVT)',
    efficiency: '1:21 km/L',
    features: 'Double Blower AC Digital • Sunroof',
    pricePerDay: 750000,
  ),
  CarUnit(
    id: 'hrv',
    name: 'Honda HR-V Turbo RS',
    badge: 'Compact SUV',
    yearMeta: 'Tahun 2024 • VTEC Turbocharged',
    categories: <FleetCategory>[FleetCategory.suv, FleetCategory.city],
    imageAsset: 'assets/images/car-hrv.jpg',
    galleryAssets: <String>[
      'assets/images/car-hrv.jpg',
      'assets/images/car-hrv-interior.jpg',
    ],
    seats: '5 Kursi',
    transmission: 'CVT Sport',
    efficiency: '1:15 km/L',
    features: 'Honda Sensing • Panoramic Glass',
    pricePerDay: 650000,
  ),
  CarUnit(
    id: 'xpander',
    name: 'Mitsubishi Xpander Ultimate',
    badge: 'Favorit Keluarga',
    yearMeta: 'Tahun 2024 • Dynamic Shield Design',
    categories: <FleetCategory>[FleetCategory.mpv],
    imageAsset: 'assets/images/car-xpander.jpg',
    galleryAssets: <String>[
      'assets/images/car-xpander.jpg',
      'assets/images/car-xpander-interior.jpg',
    ],
    seats: '7 Kursi',
    transmission: 'CVT Halus',
    efficiency: '1:16 km/L',
    features: 'Double Blower AC • Cruise Control',
    pricePerDay: 450000,
  ),
  CarUnit(
    id: 'ioniq5',
    name: 'Hyundai Ioniq 5 Signature',
    badge: '100% Listrik (EV)',
    yearMeta: 'Tahun 2024 • Long Range 481 KM',
    categories: <FleetCategory>[FleetCategory.city, FleetCategory.luxury],
    imageAsset: 'assets/images/car-ioniq5.jpg',
    galleryAssets: <String>[
      'assets/images/car-ioniq5.jpg',
      'assets/images/car-ioniq5-interior.jpg',
    ],
    seats: '5 Kursi',
    transmission: 'Electric AWD',
    efficiency: '481 km / Charge',
    features: 'Relaxation Comfort Seat • V2L Power',
    pricePerDay: 1100000,
  ),
  CarUnit(
    id: 'alphard',
    name: 'All New Toyota Alphard',
    badge: 'Executive VIP',
    yearMeta: 'Tahun 2024 • Model Executive Lounge',
    categories: <FleetCategory>[FleetCategory.luxury, FleetCategory.mpv],
    imageAsset: 'assets/images/car-alphard.jpg',
    galleryAssets: <String>[
      'assets/images/car-alphard.jpg',
      'assets/images/car-alphard-ext2.jpg',
      'assets/images/car-alphard-interior.jpg',
    ],
    seats: '6 Captain',
    transmission: 'Automatic E-Four',
    efficiency: 'Massage Seat',
    features: 'Free Wi-Fi Onboard • Executive Chauffeur',
    pricePerDay: 2200000,
  ),
  CarUnit(
    id: 'fortuner',
    name: 'Toyota Fortuner 2.8 GR Sport',
    badge: 'Tough SUV',
    yearMeta: 'Tahun 2024 • 4x2 Diesel High Power',
    categories: <FleetCategory>[FleetCategory.suv],
    imageAsset: 'assets/images/car-fortuner.jpg',
    galleryAssets: <String>[
      'assets/images/car-fortuner.jpg',
      'assets/images/car-fortuner-interior.jpg',
    ],
    seats: '7 Kursi',
    transmission: '6-Speed AT',
    efficiency: 'Diesel 2.8L',
    features: 'Ground Clearance Tinggi • Cruise Assist',
    pricePerDay: 850000,
  ),
];

const List<ServiceFeatureItem> kServiceFeatures = <ServiceFeatureItem>[
  ServiceFeatureItem(
    title: 'Asuransi All-Risk Komprehensif',
    description: 'Seluruh armada dilindungi proteksi menyeluruh untuk insiden baret ringan, benturan, hingga kehilangan tanpa biaya tak terduga.',
    icon: Icons.verified_user_outlined,
    iconBg: EggaColors.softBlueChip,
    iconColor: EggaColors.primaryBlue,
  ),
  ServiceFeatureItem(
    title: 'Armada Terawat & Steril',
    description: 'Pengecekan 40 titik mesin sebelum setiap serah terima unit, disertai pembersihan ozon mendalam agar kabin selalu segar dan higienis.',
    icon: Icons.auto_awesome_outlined,
    iconBg: EggaColors.skyBadgeBg,
    iconColor: EggaColors.skyBadgeText,
  ),
  ServiceFeatureItem(
    title: 'Pembatalan Fleksibel',
    description: 'Rencana perjalanan berubah? Reschedule jadwal tanpa biaya atau batalkan hingga 24 jam sebelum jadwal tanpa potongan penalti.',
    icon: Icons.event_repeat_outlined,
    iconBg: Color(0xFFFEF3C7),
    iconColor: Color(0xFFD97706),
  ),
  ServiceFeatureItem(
    title: 'Antar-Jemput Gratis',
    description: 'Layanan antar unit gratis langsung ke lobi kedatangan bandara, stasiun kereta, maupun hotel tempat Anda menginap.',
    icon: Icons.directions_car,
    iconBg: EggaColors.softBlueChip,
    iconColor: EggaColors.primaryBlue,
  ),
];

const List<RentalPackagePlan> kPricingPackages = <RentalPackagePlan>[
  RentalPackagePlan(
    type: RentalPackageType.harian,
    eyebrow: 'KEBUTUHAN SINGKAT',
    title: 'Sewa Harian',
    subtitle: 'Ideal untuk liburan akhir pekan singkat, perjalanan dinas, atau menghadiri acara keluarga.',
    priceLabel: 'Rp 450rb',
    periodLabel: '/ 24 Jam',
    buttonLabel: 'Pilih Paket Harian',
    features: <({String text, bool included})>[
      (text: 'Durasi sewa murni 24 Jam', included: true),
      (text: 'Antar unit area dalam kota', included: true),
      (text: 'Asuransi standar termasuk', included: true),
      (text: 'Deposit reguler diperlukan', included: false),
    ],
  ),
  RentalPackagePlan(
    type: RentalPackageType.mingguan,
    eyebrow: 'EKSPLORASI SANTAI',
    title: 'Sewa Mingguan',
    subtitle: 'Solusi sempurna untuk liburan keluarga keliling kota atau penugasan kerja mingguan.',
    priceLabel: 'Rp 2.75jt',
    periodLabel: '/ 7 Hari',
    buttonLabel: 'Pilih Paket Mingguan',
    isPopular: true,
    popularBadge: 'PALING POPULER • HEMAT 20%',
    features: <({String text, bool included})>[
      (text: 'Diskon langsung 20% dibanding tarif harian', included: true),
      (text: 'Gratis ganti pengemudi resmi ke-2', included: true),
      (text: 'Gratis antar & jemput unit bandara', included: true),
      (text: 'Emergency roadside assistance prioritas', included: true),
    ],
  ),
  RentalPackagePlan(
    type: RentalPackageType.bulanan,
    eyebrow: 'BISNIS & JANGKA PANJANG',
    title: 'Korporasi Bulanan',
    subtitle: 'Pengganti pembelian unit kantor tanpa pusing urusan servis rutin, pajak STNK, & depresiasi.',
    priceLabel: 'Rp 9.5jt',
    periodLabel: '/ Bulan',
    buttonLabel: 'Hubungi Tim Korporasi',
    features: <({String text, bool included})>[
      (text: 'Unit pengganti gratis saat servis berkala', included: true),
      (text: 'Dedicated Corporate Account Manager', included: true),
      (text: 'Sistem pembayaran Term of Payment (TOP)', included: true),
      (text: 'Faktur pajak resmi dan asuransi VIP', included: true),
    ],
  ),
];

const List<CustomerTestimonial> kTestimonials = <CustomerTestimonial>[
  CustomerTestimonial(
    name: 'Bambang Pratama',
    tripMeta: 'Liburan Keluarga • Jakarta - Jogja',
    quote: '"Kami sewa Innova Zenix untuk liburan keliling Jawa Tengah bersama anak dan orang tua. Mobil datang dalam kondisi super bersih, wangi, dan tangki bensin penuh. Driver dari EGGA GROUP sangat sopan dan mengerti rute terbaik."',
    avatarAsset: 'assets/images/avatar-bambang.jpg',
  ),
  CustomerTestimonial(
    name: 'Clarissa Wijaya',
    tripMeta: 'Managing Partner • Perjalanan Bisnis',
    quote: '"Proses verifikasi lepas kuncinya luar biasa kilat, hanya lewat upload foto KTP dan SIM secara digital. Mobil langsung di-drop di Terminal 3 Soekarno-Hatta tepat waktu saat pesawat saya mendarat. Sangat recommended untuk pebisnis!"',
    avatarAsset: 'assets/images/avatar-clarissa.jpg',
  ),
  CustomerTestimonial(
    name: 'Marcus Lindqvist',
    tripMeta: 'Expat & Remote Worker • Bali Trip',
    quote: '"Rented the Hyundai Ioniq 5 in Bali for 2 weeks. English customer service was remarkably responsive via WhatsApp 24/7. Charging adapter and access pass were all prepared upfront. Top notch service standard."',
    avatarAsset: 'assets/images/avatar-marcus.jpg',
  ),
];

const List<FaqItemData> kFaqItems = <FaqItemData>[
  FaqItemData(
    question:
        'Apa saja syarat menyewa mobil lepas kunci di EGGA GROUP CAR RENTAL?',
    answer: 'Anda cukup menyiapkan e-KTP asli, SIM A aktif yang masih berlaku, serta verifikasi identitas digital tambahan (seperti ID Karyawan/NPWP atau akun media sosial aktif) melalui formulir daring kami. Seluruh proses persetujuan digital berlangsung kurang dari 10 menit tanpa survei rumah.',
  ),
  FaqItemData(
    question: 'Bagaimana mekanisme deposit jaminan dan kapan dikembalikan?',
    answer: 'Untuk layanan lepas kunci, terdapat deposit jaminan ringan sebesar Rp 1.000.000 (atau bebas deposit untuk anggota terverifikasi & layanan Dengan Supir). Dana deposit dikembalikan 100% maksimal 1×24 jam setelah unit dikembalikan dalam kondisi baik.',
  ),
  FaqItemData(
    question: 'Apakah mobil boleh dibawa ke luar kota dari area penjemputan?',
    answer: 'Ya, seluruh armada EGGA GROUP CAR RENTAL diperbolehkan untuk perjalanan luar kota di wilayah Pulau Jawa, Bali, dan jalur lintas utama sesuai konfirmasi rute pada saat pemesanan agar cakupan asuransi All-Risk dan layanan darurat 24/7 tetap aktif.',
  ),
  FaqItemData(
    question:
        'Bagaimana jika terjadi kendala teknis atau ban bocor di tengah jalan?',
    answer: 'Hubungi hotline Emergency Roadside Assistance 24/7 kami melalui WhatsApp atau telepon. Tim teknisi mitra terdekat akan meluncur dalam waktu rata-rata 30–45 menit, atau kami menyediakan unit pengganti setara secara gratis.',
  ),
];
