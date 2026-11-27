import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_rental/main.dart';
import 'package:web_rental/models/rental_models.dart';
import 'package:web_rental/widgets/featured_car_billboard.dart';
import 'package:web_rental/widgets/fleet_catalog_section.dart';

void main() {
  testWidgets(
    'Desktop (1440px): renders all sections, billboard auto-fade & hover pause, filters fleet, opens booking modal & FAQ',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const EggaGroupRentalApp());
      await tester.pumpAndSettle();

      final MediaQueryData desktopMq = MediaQuery.of(
        tester.element(find.text('RENTAL KENDARAAN TERPERCAYA')),
      );
      expect(desktopMq.textScaler.scale(14), greaterThanOrEqualTo(17.0));

      expect(find.text('RENTAL KENDARAAN TERPERCAYA'), findsOneWidget);
      expect(find.text('UNIT REKOMENDASI'), findsOneWidget);
      expect(find.text('Mulai Rp 750rb'), findsOneWidget);
      expect(find.text(kPickupAddressHint), findsOneWidget);
      expect(find.text('Pilih tanggal'), findsNWidgets(2));
      expect(find.text('Jam'), findsNWidgets(2));
      expect(
        find.text('Bandara Internasional Soekarno-Hatta (CGK)'),
        findsNothing,
      );
      expect(find.text('Katalog Mobil Siap Meluncur'), findsOneWidget);
      expect(find.text('Toyota Innova Zenix Hybrid'), findsWidgets);
      expect(find.text('Toyota Fortuner 2.8 GR Sport'), findsOneWidget);

      // Test FeaturedCarBillboard auto-fade after 4s
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Mulai Rp 2.2jt'), findsOneWidget);

      // Test manual dot indicator click (index 2 -> Fortuner)
      await tester.tap(find.byKey(const Key('billboard_dot_2')));
      await tester.pumpAndSettle();
      expect(find.text('Mulai Rp 850rb'), findsOneWidget);

      // Test hover pause via mouse pointer
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(FeaturedCarBillboard)));
      await tester.pump();
      expect(find.byIcon(Icons.pause_rounded), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Mulai Rp 850rb'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pump();

      // Test custom Date Picker & Time Picker dialogs
      await Scrollable.ensureVisible(
        tester.element(find.text('Pilih tanggal').first),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pilih tanggal').first);
      await tester.pumpAndSettle();
      expect(find.text('TANGGAL MULAI SEWA'), findsOneWidget);
      await tester.tap(find.text('Besok'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih Tanggal'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih tanggal'), findsOneWidget);

      await tester.tap(find.text('Jam').first);
      await tester.pumpAndSettle();
      expect(find.text('JAM MULAI SEWA'), findsOneWidget);
      await tester.tap(find.text('10:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih Jam'));
      await tester.pumpAndSettle();
      expect(find.text('10:00'), findsOneWidget);

      // Scroll down to FleetCatalogSection so ScrollReveal triggers cleanly
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -700),
      );
      await tester.pumpAndSettle();

      // Test interactive category filter (including horizontal scroll to Luxury VIP)
      final Finder catalogFinder = find.byType(FleetCatalogSection);

      await tester.tap(find.text('SUV Tangguh'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('Toyota Fortuner 2.8 GR Sport'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('Honda HR-V Turbo RS'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('Mitsubishi Xpander Ultimate'),
        ),
        findsNothing,
      );

      await tester.ensureVisible(find.text('Luxury VIP'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Luxury VIP'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('All New Toyota Alphard'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('Hyundai Ioniq 5 Signature'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('Toyota Fortuner 2.8 GR Sport'),
        ),
        findsNothing,
      );

      await tester.ensureVisible(find.text('Semua Armada'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Semua Armada'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: catalogFinder,
          matching: find.text('Mitsubishi Xpander Ultimate'),
        ),
        findsOneWidget,
      );

      // Test clicking car image opens transparent horizontal photo gallery popup
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('car_image_zenix'))),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('car_image_zenix')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('car_gallery_list')), findsOneWidget);
      await tester.tap(find.byKey(const Key('gallery_close_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('car_gallery_list')), findsNothing);

      // Scroll down to FAQ so ScrollReveal completes inside the viewport
      final Finder faqFinder = find.text(
        'Apa saja syarat menyewa mobil lepas kunci di EGGA GROUP CAR RENTAL?',
      );
      await Scrollable.ensureVisible(
        tester.element(faqFinder),
        alignment: 0.35,
      );
      await tester.pumpAndSettle();
      await tester.tap(faqFinder);
      await tester.pumpAndSettle();
      expect(find.textContaining('e-KTP asli'), findsOneWidget);

      // Scroll back up to FleetCatalogSection and test booking modal
      final Finder quickBookFinder = find.text('Sewa Cepat').first;
      await Scrollable.ensureVisible(
        tester.element(quickBookFinder),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.tap(quickBookFinder);
      await tester.pumpAndSettle();

      expect(find.text('Form Pemesanan Cepat'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Lengkap Penyewa'),
        'Budi Santoso',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nomor WhatsApp Aktif'),
        '081234567890',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Alamat Penjemputan'),
        'Jl. Veteran No. 12, Purwakarta',
      );
      await tester.ensureVisible(find.text('Konfirmasi Pemesanan'));
      await tester.tap(find.text('Konfirmasi Pemesanan'));
      await tester.pumpAndSettle();

      expect(find.text('Reservasi Berhasil Dibuat!'), findsOneWidget);
      expect(
        find.textContaining('Jl. Veteran No. 12, Purwakarta'),
        findsOneWidget,
      );
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();

      // Test Auth Dialog (Login & Register)
      await tester.tap(find.text('Masuk / Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk ke EGGA GROUP'), findsOneWidget);
      expect(find.text('Email atau No. WhatsApp'), findsOneWidget);
      expect(find.text('Minimal 6 karakter'), findsOneWidget);
      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
      expect(find.text('Masuk dengan Google'), findsOneWidget);

      await tester.tap(find.text('Daftar Sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar ke EGGA GROUP'), findsOneWidget);
      expect(find.text('Nama Lengkap'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Nomor WhatsApp'), findsOneWidget);
      expect(find.text('Email atau No. WhatsApp'), findsNothing);
      expect(find.text('Minimal 6 karakter'), findsOneWidget);
      expect(find.text('Daftar dengan Google'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.textContaining('Cashback'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.textContaining('cashback'),
        ),
        findsNothing,
      );

      // Validasi minimal 6 karakter pada kata sandi
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama lengkap sesuai KTP'),
        'Budi Santoso',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'nama@email.com'),
        'budi@email.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '081234567xxx'),
        '081234567890',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Minimal 6 karakter'),
        '12345',
      );
      final Finder submitRegisterBtn = find.widgetWithText(
        ElevatedButton,
        'Daftar Sekarang',
      );
      await tester.ensureVisible(submitRegisterBtn);
      await tester.tap(submitRegisterBtn);
      await tester.pumpAndSettle();
      expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
      expect(find.text('Daftar ke EGGA GROUP'), findsOneWidget);

      // Daftar dengan 6 karakter -> tidak langsung login, dialihkan ke tab Masuk
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Minimal 6 karakter'),
        '123456',
      );
      await tester.ensureVisible(submitRegisterBtn);
      await tester.tap(submitRegisterBtn);
      await tester.pumpAndSettle();

      expect(find.text('Masuk ke EGGA GROUP'), findsOneWidget);
      expect(
        find.text(
          'Pendaftaran berhasil! Silakan masuk menggunakan akun yang baru Anda daftarkan.',
        ),
        findsOneWidget,
      );
      expect(find.text('Masuk / Daftar'), findsOneWidget);
      expect(find.text('budi@email.com'), findsOneWidget);

      // Masuk setelah daftar menggunakan kata sandi
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Minimal 6 karakter'),
        '123456',
      );
      final Finder submitLoginBtn = find.widgetWithText(
        ElevatedButton,
        'Masuk Sekarang',
      );
      await tester.ensureVisible(submitLoginBtn);
      await tester.tap(submitLoginBtn);
      await tester.pumpAndSettle();

      expect(find.text('Masuk ke EGGA GROUP'), findsNothing);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(
        find.text('Selamat datang, Budi Santoso! Anda berhasil masuk.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Mobile (375px): renders entire page and opens mobile drawer without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const EggaGroupRentalApp());
      await tester.pumpAndSettle();

      final MediaQueryData desktopMq = MediaQuery.of(
        tester.element(find.text('RENTAL KENDARAAN TERPERCAYA')),
      );
      expect(desktopMq.textScaler.scale(14), greaterThanOrEqualTo(17.0));

      expect(find.text('RENTAL KENDARAAN TERPERCAYA'), findsOneWidget);

      // Scroll through page on 375px mobile to catch any layout overflow below the fold
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -1800),
      );
      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -2400),
      );
      await tester.pumpAndSettle();

      // Open mobile drawer and verify exactly 4 nav items (no empty leading row)
      await tester.tap(find.byTooltip('Menu Navigasi'));
      await tester.pumpAndSettle();
      expect(find.text('Pilihan Armada'), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.byType(ListTile),
        ),
        findsNWidgets(4),
      );
    },
  );

  testWidgets(
    'Narrow Web (1000px): renders enlarged desktop fonts without layout overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const EggaGroupRentalApp());
      await tester.pumpAndSettle();

      final MediaQueryData narrowDesktopMq = MediaQuery.of(
        tester.element(find.text('RENTAL KENDARAAN TERPERCAYA')),
      );
      expect(narrowDesktopMq.textScaler.scale(14), greaterThanOrEqualTo(17.0));
      expect(find.text('Pilihan Armada'), findsOneWidget);
      expect(find.text('Cari Mobil Tersedia'), findsOneWidget);
    },
  );
}
