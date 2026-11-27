import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rental_models.dart';
import 'shared_ui.dart';

Future<void> showBookingDialog(
  BuildContext context, {
  CarUnit? initialCar,
  RentalPackageType initialPackage = RentalPackageType.harian,
  RentalServiceMode initialMode = RentalServiceMode.lepasKunci,
  String? initialLocation,
  String? prefilledName,
  int rentalDays = 3,
}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _BookingDialog(
        initialCar: initialCar ?? kFleetUnits.first,
        initialPackage: initialPackage,
        initialMode: initialMode,
        initialLocation: initialLocation ?? '',
        prefilledName: prefilledName,
        rentalDays: rentalDays,
      );
    },
  );
}

class _BookingDialog extends StatefulWidget {
  const _BookingDialog({
    required this.initialCar,
    required this.initialPackage,
    required this.initialMode,
    required this.initialLocation,
    this.prefilledName,
    required this.rentalDays,
  });

  final CarUnit initialCar;
  final RentalPackageType initialPackage;
  final RentalServiceMode initialMode;
  final String initialLocation;
  final String? prefilledName;
  final int rentalDays;

  @override
  State<_BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<_BookingDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final TextEditingController _phoneController = TextEditingController();
  late final TextEditingController _locationController;

  late CarUnit _selectedCar;
  late RentalPackageType _selectedPackage;
  late RentalServiceMode _selectedMode;
  String? _confirmedBookingCode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.prefilledName ?? '');
    _locationController = TextEditingController(text: widget.initialLocation);
    _selectedCar = widget.initialCar;
    _selectedPackage = widget.initialPackage;
    _selectedMode = widget.initialMode;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  int get _effectiveDays => switch (_selectedPackage) {
    RentalPackageType.harian => widget.rentalDays,
    RentalPackageType.mingguan => 7,
    RentalPackageType.bulanan => 30,
  };

  int get _baseSubtotal => switch (_selectedPackage) {
    RentalPackageType.harian => _selectedCar.pricePerDay * _effectiveDays,
    RentalPackageType.mingguan => (_selectedCar.pricePerDay * 7 * 0.80).round(),
    RentalPackageType.bulanan => (_selectedCar.pricePerDay * 30 * 0.65).round(),
  };

  int get _driverSubtotal => _selectedMode == RentalServiceMode.denganSupir
      ? 150000 * _effectiveDays
      : 0;

  int get _discountAmount => ((_baseSubtotal + _driverSubtotal) * 0.15).round();

  int get _totalAmount => _baseSubtotal + _driverSubtotal - _discountAmount;

  String _packageTitle(RentalPackageType type) => switch (type) {
    RentalPackageType.harian => 'Sewa Harian (24 Jam)',
    RentalPackageType.mingguan => 'Sewa Mingguan (7 Hari • Hemat 20%)',
    RentalPackageType.bulanan => 'Korporasi Bulanan (30 Hari)',
  };

  void _submitBooking() {
    if (!_formKey.currentState!.validate()) return;
    final int randomCode =
        10000 + (DateTime.now().millisecondsSinceEpoch % 89999);
    setState(() {
      _confirmedBookingCode = 'EGGA-$randomCode';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: EggaColors.primaryBlue,
        content: Text(
          'Reservasi $_confirmedBookingCode berhasil dicatat! Tim kami akan menghubungi ${_phoneController.text.trim()}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: EggaColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(24, 18, 14, 18),
                decoration: const BoxDecoration(
                  color: EggaColors.softBlueBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  children: <Widget>[
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'RESERVASI INSTAN',
                            style: TextStyle(
                              color: EggaColors.primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Form Pemesanan Cepat',
                            style: TextStyle(
                              color: EggaColors.textDark,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),

              if (_confirmedBookingCode != null)
                _buildConfirmationBody()
              else
                _buildFormBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormBody() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Preview Unit
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EggaColors.softBlueBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: EggaColors.borderLight),
              ),
              child: Row(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      _selectedCar.imageAsset,
                      width: 82,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 82,
                        height: 54,
                        color: EggaColors.softBlueChip,
                        child: const Icon(
                          Icons.directions_car_rounded,
                          color: EggaColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _selectedCar.badge.toUpperCase(),
                          style: const TextStyle(
                            color: EggaColors.primaryBlue,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _selectedCar.name,
                          style: const TextStyle(
                            color: EggaColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${formatRupiah(_selectedCar.pricePerDay)} /hari • ${_selectedCar.seats}',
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
            ),
            const SizedBox(height: 16),

            // Pilihan Unit
            _buildDropdownField<CarUnit>(
              label: 'Pilihan Unit Mobil',
              value: _selectedCar,
              items: kFleetUnits
                  .map(
                    (CarUnit car) => DropdownMenuItem<CarUnit>(
                      value: car,
                      child: Text(
                        '${car.name} (${formatRupiah(car.pricePerDay)}/hr)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (CarUnit? car) {
                if (car != null) setState(() => _selectedCar = car);
              },
            ),
            const SizedBox(height: 12),

            // Pilihan Paket & Layanan
            _buildDropdownField<RentalPackageType>(
              label: 'Pilihan Paket Sewa',
              value: _selectedPackage,
              items: RentalPackageType.values
                  .map(
                    (RentalPackageType type) =>
                        DropdownMenuItem<RentalPackageType>(
                          value: type,
                          child: Text(
                            _packageTitle(type),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                  )
                  .toList(),
              onChanged: (RentalPackageType? type) {
                if (type != null) setState(() => _selectedPackage = type);
              },
            ),
            const SizedBox(height: 12),

            _buildDropdownField<RentalServiceMode>(
              label: 'Layanan Pengemudi',
              value: _selectedMode,
              items: const <DropdownMenuItem<RentalServiceMode>>[
                DropdownMenuItem<RentalServiceMode>(
                  value: RentalServiceMode.lepasKunci,
                  child: Text(
                    'Lepas Kunci (Self-Drive)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem<RentalServiceMode>(
                  value: RentalServiceMode.denganSupir,
                  child: Text(
                    'Dengan Supir Profesional (+Rp 150rb/hr)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              onChanged: (RentalServiceMode? mode) {
                if (mode != null) setState(() => _selectedMode = mode);
              },
            ),
            const SizedBox(height: 12),

            // Nama & WhatsApp
            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration(
                'Nama Lengkap Penyewa',
                Icons.person_outline,
              ),
              validator: (String? val) => (val == null || val.trim().isEmpty)
                  ? 'Nama wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration(
                'Nomor WhatsApp Aktif',
                Icons.phone_outlined,
              ),
              validator: (String? val) => (val == null || val.trim().length < 8)
                  ? 'Masukkan nomor WhatsApp yang valid'
                  : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _locationController,
              decoration: _inputDecoration(
                'Alamat Penjemputan',
                Icons.location_on_outlined,
                hintText: kPickupAddressHint,
              ),
            ),
            const SizedBox(height: 16),

            // Ringkasan Harga
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: EggaColors.softBlueBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: EggaColors.borderLight),
              ),
              child: Column(
                children: <Widget>[
                  _SummaryRow(
                    'Tarif Unit ($_effectiveDays hari)',
                    formatRupiah(_baseSubtotal),
                  ),
                  if (_driverSubtotal > 0) ...<Widget>[
                    const SizedBox(height: 6),
                    _SummaryRow(
                      'Jasa Supir Profesional ($_effectiveDays hari)',
                      formatRupiah(_driverSubtotal),
                    ),
                  ],
                  const SizedBox(height: 6),
                  _SummaryRow(
                    'Diskon Online Otomatis (15%)',
                    '-${formatRupiah(_discountAmount)}',
                    valueColor: EggaColors.emeraldText,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: EggaColors.borderLight),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        'Estimasi Total',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: EggaColors.textDark,
                        ),
                      ),
                      Text(
                        formatRupiah(_totalAmount),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: EggaColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: _submitBooking,
              style: ElevatedButton.styleFrom(
                backgroundColor: EggaColors.primaryBlue,
                foregroundColor: EggaColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Konfirmasi Pemesanan',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmationBody() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: <Widget>[
          const CircleAvatar(
            radius: 32,
            backgroundColor: EggaColors.emeraldBg,
            child: Icon(
              Icons.check_rounded,
              size: 36,
              color: EggaColors.emeraldText,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Reservasi Berhasil Dibuat!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EggaColors.textDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Terima kasih ${_nameController.text.trim()}, tim EGGA GROUP CAR RENTAL akan menghubungi WhatsApp ${_phoneController.text.trim()} untuk konfirmasi penjemputan di ${_locationController.text.trim().isEmpty ? kDefaultPickupArea : _locationController.text.trim()}.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: EggaColors.textMuted,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: EggaColors.softBlueBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: <Widget>[
                _SummaryRow(
                  'Kode Booking',
                  _confirmedBookingCode!,
                  valueColor: EggaColors.primaryBlue,
                ),
                const SizedBox(height: 6),
                _SummaryRow('Unit Terpilih', _selectedCar.name),
                const SizedBox(height: 6),
                _SummaryRow('Estimasi Total', formatRupiah(_totalAmount)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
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
                'Selesai',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
      prefixIcon: Icon(icon, size: 19, color: EggaColors.primaryBlue),
      filled: true,
      fillColor: EggaColors.softBlueBg,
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
        borderSide: const BorderSide(color: EggaColors.primaryBlue, width: 1.5),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: EggaColors.softBlueBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EggaColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EggaColors.borderLight),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          items: items,
          onChanged: onChanged,
          style: const TextStyle(
            color: EggaColors.textDark,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: EggaColors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? EggaColors.textDark,
          ),
        ),
      ],
    );
  }
}

Future<String?> showAuthDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) {
      return const _AuthDialog();
    },
  );
}

class _AuthDialog extends StatefulWidget {
  const _AuthDialog();

  @override
  State<_AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<_AuthDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _dialogScrollController = ScrollController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _waController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _isRegister = false;
  bool _obscurePassword = true;
  String? _authSuccessNotice;
  String? _registeredName;
  String? _registeredEmail;
  String? _registeredWa;

  @override
  void dispose() {
    _dialogScrollController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _waController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _scrollDialogToTop() {
    if (_dialogScrollController.hasClients) {
      _dialogScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _switchMode(bool register) {
    if (_isRegister == register) return;
    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _waController.clear();
    _passController.clear();
    setState(() {
      _isRegister = register;
      _authSuccessNotice = null;
    });
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    if (_isRegister) {
      final String name = _nameController.text.trim();
      final String email = _emailController.text.trim();
      final String wa = _waController.text.trim();
      _formKey.currentState?.reset();
      _nameController.clear();
      _waController.clear();
      _passController.clear();
      _emailController.text = email;
      setState(() {
        _registeredName = name;
        _registeredEmail = email;
        _registeredWa = wa;
        _isRegister = false;
        _authSuccessNotice =
            'Pendaftaran berhasil! Silakan masuk menggunakan akun yang baru Anda daftarkan.';
      });
      _scrollDialogToTop();
      return;
    }

    final String identifier = _emailController.text.trim();
    final bool matchesRegistered =
        _registeredName != null &&
        (identifier == _registeredEmail || identifier == _registeredWa);
    final String displayName = matchesRegistered
        ? _registeredName!
        : identifier.split('@').first;
    Navigator.of(context).pop(displayName);
  }

  void _handleGoogleAction() {
    if (_isRegister) {
      _formKey.currentState?.reset();
      _nameController.clear();
      _emailController.clear();
      _waController.clear();
      _passController.clear();
      setState(() {
        _isRegister = false;
        _authSuccessNotice =
            'Akun Google berhasil didaftarkan! Silakan masuk untuk melanjutkan.';
      });
      _scrollDialogToTop();
      return;
    }
    Navigator.of(context).pop('Pengguna Google');
  }

  void _showForgotPasswordNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: EggaColors.primaryBlue,
        content: Text(
          'Tautan reset kata sandi akan dikirim ke Email atau WhatsApp terdaftar Anda.',
        ),
      ),
    );
  }

  void _showCsSupportNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: EggaColors.emeraldText,
        content: Text(
          'CS WhatsApp Rental 24/7 EGGA GROUP siap membantu di +62 811-0000-1234.',
        ),
      ),
    );
  }

  InputDecoration _authInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF94A3B8),
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(prefixIcon, size: 19, color: const Color(0xFF94A3B8)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EggaColors.primaryBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: EggaColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SingleChildScrollView(
          controller: _dialogScrollController,
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Tombol tutup pojok kanan atas
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    key: const Key('auth_close_btn'),
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),

                // Logo EGGA GROUP dari assets/egga_group.svg
                const Center(child: EggaBrandLogo(height: 54)),
                const SizedBox(height: 14),

                // Judul & Subjudul
                Text(
                  _isRegister ? 'Daftar ke EGGA GROUP' : 'Masuk ke EGGA GROUP',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: EggaColors.textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isRegister
                      ? 'Buat akun untuk pemesanan mobil lebih cepat & praktis'
                      : 'Kelola rental mobil & reservasi armada Anda dengan mudah',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: EggaColors.textMuted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),

                // Segmented Pill Tab Toggle (Masuk / Daftar Baru)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _AuthSegmentButton(
                          label: 'Masuk',
                          selected: !_isRegister,
                          onTap: () => _switchMode(false),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _AuthSegmentButton(
                          label: 'Daftar Baru',
                          selected: _isRegister,
                          onTap: () => _switchMode(true),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                if (!_isRegister && _authSuccessNotice != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: EggaColors.emeraldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: EggaColors.emeraldText.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                            color: EggaColors.emeraldText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _authSuccessNotice!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: EggaColors.emeraldText,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Field Daftar Baru (Nama, Email, Nomor WhatsApp terpisah) vs Masuk (Email/WA)
                if (_isRegister) ...<Widget>[
                  const Text(
                    'Nama Lengkap',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: EggaColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: _authInputDecoration(
                      hintText: 'Nama lengkap sesuai KTP',
                      prefixIcon: Icons.badge_outlined,
                    ),
                    validator: (String? v) =>
                        (_isRegister && (v == null || v.trim().isEmpty))
                        ? 'Nama lengkap wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: EggaColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: _authInputDecoration(
                      hintText: 'nama@email.com',
                      prefixIcon: Icons.mail_outline_rounded,
                    ),
                    validator: (String? v) {
                      if (!_isRegister) return null;
                      final String val = (v ?? '').trim();
                      if (val.isEmpty ||
                          !val.contains('@') ||
                          !val.contains('.')) {
                        return 'Masukkan alamat email yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Nomor WhatsApp',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: EggaColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _waController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: _authInputDecoration(
                      hintText: '081234567xxx',
                      prefixIcon: Icons.phone_outlined,
                    ),
                    validator: (String? v) {
                      if (!_isRegister) return null;
                      final String val = (v ?? '').trim();
                      if (val.length < 9) {
                        return 'Masukkan nomor WhatsApp yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ] else ...<Widget>[
                  const Text(
                    'Email atau No. WhatsApp',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: EggaColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    textInputAction: TextInputAction.next,
                    decoration: _authInputDecoration(
                      hintText: 'nama@email.com atau 081234567xxx',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    validator: (String? v) => (v == null || v.trim().isEmpty)
                        ? 'Email atau No. WhatsApp wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                ],

                // Label Kata Sandi + Lupa Kata Sandi?
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Flexible(
                      child: Text(
                        'Kata Sandi',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: EggaColors.textDark,
                        ),
                      ),
                    ),
                    if (!_isRegister)
                      InkWell(
                        onTap: _showForgotPasswordNotice,
                        borderRadius: BorderRadius.circular(6),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 2,
                          ),
                          child: Text(
                            'Lupa Kata Sandi?',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: EggaColors.primaryBlue,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  decoration: _authInputDecoration(
                    hintText: 'Minimal 6 karakter',
                    prefixIcon: Icons.lock_outline_rounded,
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  validator: (String? v) => (v == null || v.length < 6)
                      ? 'Kata sandi minimal 6 karakter'
                      : null,
                ),
                const SizedBox(height: 20),

                // Tombol Primary Masuk / Daftar
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 50),
                  child: ElevatedButton(
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EggaColors.primaryBlue,
                      foregroundColor: EggaColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            _isRegister ? 'Daftar Sekarang' : 'Masuk Sekarang',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 17),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Divider "atau masuk dengan"
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Divider(color: Color(0xFFE2E8F0), height: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        _isRegister
                            ? 'atau daftar dengan'
                            : 'atau masuk dengan',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Divider(color: Color(0xFFE2E8F0), height: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Tombol Google
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: OutlinedButton(
                    onPressed: _handleGoogleAction,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: EggaColors.white,
                      foregroundColor: EggaColors.textDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const _GoogleLogoMark(size: 18),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            _isRegister
                                ? 'Daftar dengan Google'
                                : 'Masuk dengan Google',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: EggaColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Footer tautan bawah
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      _isRegister ? 'Sudah punya akun? ' : 'Belum punya akun? ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: EggaColors.textMuted,
                      ),
                    ),
                    InkWell(
                      onTap: () => _switchMode(!_isRegister),
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 2,
                        ),
                        child: Text(
                          _isRegister ? 'Masuk Sekarang' : 'Daftar Sekarang',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: EggaColors.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    const Text(
                      'Butuh bantuan sewa mobil? ',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: EggaColors.textMuted,
                      ),
                    ),
                    InkWell(
                      onTap: _showCsSupportNotice,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 2,
                        ),
                        child: Text(
                          'Hubungi CS WhatsApp Rental',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: EggaColors.emeraldText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthSegmentButton extends StatelessWidget {
  const _AuthSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? EggaColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? EggaColors.primaryBlue : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _GoogleLogoMark extends StatelessWidget {
  const _GoogleLogoMark({this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = size.width * 0.21;
    final Rect rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Merah (atas)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -math.pi * 0.85, math.pi * 0.57, false, paint);

    // Kuning (kiri)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi * 0.65, math.pi * 0.50, false, paint);

    // Hijau (bawah)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, math.pi * 0.14, math.pi * 0.51, false, paint);

    // Biru (kanan)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, math.pi * 0.22, false, paint);

    // Garis horizontal biru untuk huruf G
    final Paint barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final double barHeight = strokeWidth * 0.92;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.51,
        (size.height - barHeight) / 2,
        size.width * 0.45,
        barHeight,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
