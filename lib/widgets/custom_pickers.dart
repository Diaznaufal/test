import 'package:material_ui/material_ui.dart';
import '../models/rental_models.dart';

const List<String> _kShortDayNames = <String>[
  'Min',
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
];

const List<String> _kFullMonthNames = <String>[
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _kShortMonthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _formatFullIndoDate(DateTime dt) {
  final String dayName = _kShortDayNames[dt.weekday % 7];
  final String monthName = _kShortMonthNames[dt.month - 1];
  return '$dayName, ${dt.day} $monthName ${dt.year}';
}

/// Custom Date Picker Dialog bergaya modern sesuai palet EGGA GROUP CAR RENTAL.
Future<DateTime?> showEggaDatePicker(
  BuildContext context, {
  required String title,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _EggaDatePickerDialog(
        title: title,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
      );
    },
  );
}

class _EggaDatePickerDialog extends StatefulWidget {
  const _EggaDatePickerDialog({
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_EggaDatePickerDialog> createState() => _EggaDatePickerDialogState();
}

class _EggaDatePickerDialogState extends State<_EggaDatePickerDialog> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    final DateTime minDate = _dateOnly(widget.firstDate);
    final DateTime maxDate = _dateOnly(widget.lastDate);
    DateTime init = _dateOnly(widget.initialDate);
    if (init.isBefore(minDate)) init = minDate;
    if (init.isAfter(maxDate)) init = maxDate;
    _selectedDate = init;
    _displayedMonth = DateTime(init.year, init.month);
  }

  bool get _canGoPrevMonth {
    final DateTime minMonth =
        DateTime(widget.firstDate.year, widget.firstDate.month);
    return _displayedMonth.isAfter(minMonth);
  }

  bool get _canGoNextMonth {
    final DateTime maxMonth =
        DateTime(widget.lastDate.year, widget.lastDate.month);
    return _displayedMonth.isBefore(maxMonth);
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month + delta);
    });
  }

  void _selectPreset(DateTime target) {
    final DateTime minDate = _dateOnly(widget.firstDate);
    final DateTime maxDate = _dateOnly(widget.lastDate);
    DateTime clean = _dateOnly(target);
    if (clean.isBefore(minDate)) clean = minDate;
    if (clean.isAfter(maxDate)) clean = maxDate;
    setState(() {
      _selectedDate = clean;
      _displayedMonth = DateTime(clean.year, clean.month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = _dateOnly(DateTime.now());
    final DateTime minDate = _dateOnly(widget.firstDate);
    final DateTime maxDate = _dateOnly(widget.lastDate);
    final int daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final int leadingEmpty =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7;

    final int totalCells = leadingEmpty + daysInMonth;
    final int rowCount = (totalCells / 7).ceil();

    final List<({String label, DateTime date})> presets =
        <({String label, DateTime date})>[
      (
        label: minDate == today ? 'Hari Ini' : 'Hari ke-1',
        date: minDate,
      ),
      (label: 'Besok', date: minDate.add(const Duration(days: 1))),
      (label: '+3 Hari', date: minDate.add(const Duration(days: 3))),
      (label: '+7 Hari', date: minDate.add(const Duration(days: 7))),
    ];

    return Dialog(
      backgroundColor: EggaColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Custom Brand Header
              Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 12, 18),
                decoration: const BoxDecoration(
                  color: EggaColors.softBlueBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.title.toUpperCase(),
                            style: const TextStyle(
                              color: EggaColors.primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatFullIndoDate(_selectedDate),
                            style: const TextStyle(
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
                      icon: const Icon(
                        Icons.close_rounded,
                        color: EggaColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Quick Preset Pills
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: presets.map((({String label, DateTime date}) p) {
                        final bool isSelected = p.date == _selectedDate;
                        return InkWell(
                          onTap: () => _selectPreset(p.date),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? EggaColors.primaryBlue
                                  : EggaColors.softBlueBg,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isSelected
                                    ? EggaColors.primaryBlue
                                    : EggaColors.borderLight,
                              ),
                            ),
                            child: Text(
                              p.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? EggaColors.white
                                    : EggaColors.textMuted,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Month Navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _CircleNavBtn(
                          icon: Icons.chevron_left_rounded,
                          enabled: _canGoPrevMonth,
                          onTap: () => _changeMonth(-1),
                        ),
                        Text(
                          '${_kFullMonthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                          style: const TextStyle(
                            color: EggaColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        _CircleNavBtn(
                          icon: Icons.chevron_right_rounded,
                          enabled: _canGoNextMonth,
                          onTap: () => _changeMonth(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Weekday Headers
                    Row(
                      children: _kShortDayNames.map((String name) {
                        return Expanded(
                          child: Center(
                            child: Text(
                              name,
                              style: const TextStyle(
                                color: EggaColors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),

                    // Calendar Days Grid
                    for (int row = 0; row < rowCount; row++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: List<Widget>.generate(7, (int col) {
                            final int cellIndex = row * 7 + col;
                            final int dayNumber = cellIndex - leadingEmpty + 1;
                            if (dayNumber < 1 || dayNumber > daysInMonth) {
                              return const Expanded(child: SizedBox(height: 42));
                            }
                            final DateTime cellDate = DateTime(
                              _displayedMonth.year,
                              _displayedMonth.month,
                              dayNumber,
                            );
                            final bool isDisabled = cellDate.isBefore(minDate) ||
                                cellDate.isAfter(maxDate);
                            final bool isSelected = cellDate == _selectedDate;
                            final bool isToday = cellDate == today;

                            return Expanded(
                              child: InkWell(
                                onTap: isDisabled
                                    ? null
                                    : () => setState(() => _selectedDate = cellDate),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? EggaColors.primaryBlue
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: isToday && !isSelected
                                        ? Border.all(
                                            color: EggaColors.primaryBlue,
                                            width: 1.4,
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? EggaColors.white
                                          : isDisabled
                                              ? const Color(0xFFCBD5E1)
                                              : isToday
                                                  ? EggaColors.primaryBlue
                                                  : EggaColors.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Actions
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: EggaColors.textMuted,
                              side: const BorderSide(
                                color: EggaColors.borderLight,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Batal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () =>
                                Navigator.of(context).pop(_selectedDate),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: EggaColors.primaryBlue,
                              foregroundColor: EggaColors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Pilih Tanggal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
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

/// Custom Time Picker Dialog 24 Jam bergaya modern (slot cepat + penyesuaian jam/menit).
Future<TimeOfDay?> showEggaTimePicker(
  BuildContext context, {
  required String title,
  required TimeOfDay initialTime,
}) {
  return showDialog<TimeOfDay>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _EggaTimePickerDialog(
        title: title,
        initialTime: initialTime,
      );
    },
  );
}

class _EggaTimePickerDialog extends StatefulWidget {
  const _EggaTimePickerDialog({
    required this.title,
    required this.initialTime,
  });

  final String title;
  final TimeOfDay initialTime;

  @override
  State<_EggaTimePickerDialog> createState() => _EggaTimePickerDialogState();
}

class _EggaTimePickerDialogState extends State<_EggaTimePickerDialog> {
  late int _hour;
  late int _minute;

  static const List<int> _quickHours = <int>[
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
  ];

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
  }

  void _stepHour(int delta) {
    setState(() {
      _hour = (_hour + delta + 24) % 24;
    });
  }

  void _stepMinute(int delta) {
    setState(() {
      _minute = (_minute + delta + 60) % 60;
    });
  }

  String _pad2(int val) => val.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: EggaColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 12, 18),
                decoration: const BoxDecoration(
                  color: EggaColors.softBlueBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.title.toUpperCase(),
                            style: const TextStyle(
                              color: EggaColors.primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Pilih Waktu (Format 24 Jam)',
                            style: TextStyle(
                              color: EggaColors.textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: EggaColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Digital Hour & Minute Stepper Preview
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: EggaColors.softBlueBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: EggaColors.borderLight),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          _TimeUnitStepper(
                            label: 'Jam',
                            value: _pad2(_hour),
                            onIncrement: () => _stepHour(1),
                            onDecrement: () => _stepHour(-1),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              ':',
                              style: TextStyle(
                                color: EggaColors.primaryBlue,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          _TimeUnitStepper(
                            label: 'Menit',
                            value: _pad2(_minute),
                            onIncrement: () => _stepMinute(15),
                            onDecrement: () => _stepMinute(-15),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      'Atau pilih jam cepat',
                      style: TextStyle(
                        color: EggaColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 4-Column Quick Time Slots
                    for (int row = 0; row < 4; row++)
                      Padding(
                        padding: EdgeInsets.only(bottom: row < 3 ? 8 : 0),
                        child: Row(
                          children: List<Widget>.generate(4, (int col) {
                            final int h = _quickHours[row * 4 + col];
                            final bool isSelected = _hour == h && _minute == 0;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: col < 3 ? 8 : 0),
                                child: InkWell(
                                  onTap: () => setState(() {
                                    _hour = h;
                                    _minute = 0;
                                  }),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? EggaColors.primaryBlue
                                          : EggaColors.softBlueBg,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected
                                            ? EggaColors.primaryBlue
                                            : EggaColors.borderLight,
                                      ),
                                    ),
                                    child: Text(
                                      '${_pad2(h)}:00',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? EggaColors.white
                                            : EggaColors.textDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    const SizedBox(height: 20),

                    // Actions
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: EggaColors.textMuted,
                              side: const BorderSide(
                                color: EggaColors.borderLight,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Batal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context)
                                .pop(TimeOfDay(hour: _hour, minute: _minute)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: EggaColors.primaryBlue,
                              foregroundColor: EggaColors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Pilih Jam',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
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

class _CircleNavBtn extends StatelessWidget {
  const _CircleNavBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: EggaColors.softBlueBg,
          shape: BoxShape.circle,
          border: Border.all(color: EggaColors.borderLight),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? EggaColors.textDark : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }
}

class _TimeUnitStepper extends StatelessWidget {
  const _TimeUnitStepper({
    required this.label,
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String label;
  final String value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: EggaColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _StepperMiniButton(icon: Icons.remove_rounded, onTap: onDecrement),
            Container(
              width: 58,
              height: 48,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: EggaColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: EggaColors.primaryBlue.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  color: EggaColors.primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            _StepperMiniButton(icon: Icons.add_rounded, onTap: onIncrement),
          ],
        ),
      ],
    );
  }
}

class _StepperMiniButton extends StatelessWidget {
  const _StepperMiniButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: EggaColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: EggaColors.borderLight),
        ),
        child: Icon(icon, size: 16, color: EggaColors.textDark),
      ),
    );
  }
}
