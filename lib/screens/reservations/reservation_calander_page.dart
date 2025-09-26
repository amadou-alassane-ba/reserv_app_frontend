import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:reserv_app/models/terrain.dart';
import 'package:reserv_app/providers/auth_provider.dart';
import 'package:reserv_app/services/reservation_service.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:reserv_app/l10n/app_localizations.dart';

class ReservationCalendarPage extends StatefulWidget {
  final Terrain terrain;

  const ReservationCalendarPage({super.key, required this.terrain});

  @override
  State<ReservationCalendarPage> createState() =>
      _ReservationCalendarPageState();
}

class _ReservationCalendarPageState extends State<ReservationCalendarPage> {
  late ReservationService reservationService;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<int>> _reservedHours = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    reservationService = ReservationService();
    _selectedDay = normalizeDate(_focusedDay);
    _loadReservations();
  }

  /// ✅ Normalise une date (année, mois, jour) pour éviter les décalages
  DateTime normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _loadReservations() async {
    setState(() => isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token ?? '';

    try {
      final times = await reservationService.getReservationsForTerrain(
        widget.terrain.id,
        token,
      );

      final Map<DateTime, List<int>> tempMap = {};
      for (var t in times) {
        final date = normalizeDate(t);
        tempMap[date] = tempMap[date] ?? [];
        tempMap[date]!.add(t.hour);

        // ✅ Log des réservations reçues
        print("📥 Réservation chargée -> "
            "date: $date | heure: ${t.hour}");
      }

      setState(() {
        _reservedHours = tempMap;
        isLoading = false;
      });

      print("✅ _reservedHours final: $_reservedHours");
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                "${AppLocalizations.of(context)!.failedLoadReservations}: $e")),
      );
    }
  }

  bool _isReserved(DateTime dateTime) {
    final date = normalizeDate(dateTime);
    final reserved = _reservedHours[date]?.contains(dateTime.hour) ?? false;

    // ✅ Log de vérification
    print("🔍 Vérif réservation -> ${dateTime.toIso8601String()} "
        "| date normalisée: $date "
        "| heure: ${dateTime.hour} "
        "| réservé ? $reserved");

    return reserved;
  }

  Future<void> _reserveTime(DateTime dateTime) async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final token = authProvider.token ?? '';
  final userId = int.parse(authProvider.userId!);
  final locale = Localizations.localeOf(context).toLanguageTag();

  final startTime = dateTime;
  final endTime = dateTime.add(const Duration(hours: 1));

  if (_isReserved(startTime)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.slotAlreadyReserved)),
    );
    return;
  }

  try {
    final success = await reservationService.createReservation(
      token: token,
      terrainId: widget.terrain.id,
      userId: userId,
      startTime: startTime,
      endTime: endTime,
      locale: locale,
    );

    if (success) {
      final date = normalizeDate(startTime);
      setState(() {
        _reservedHours[date] = _reservedHours[date] ?? [];
        _reservedHours[date]!.add(startTime.hour);
        if (isSameDay(date, _selectedDay)) _selectedDay = date;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.reservationConfirmed)),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("${AppLocalizations.of(context)!.reservationFailed}: ${e.toString()}")),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final availableHours = List.generate(12, (i) => 8 + i);

    return Scaffold(
      appBar: AppBar(
        title: Text(
            "${AppLocalizations.of(context)!.reserve} ${widget.terrain.name}"),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar(
                  locale: Localizations.localeOf(context).languageCode,
                  focusedDay: _focusedDay,
                  firstDay: DateTime.now(),
                  lastDay: DateTime.now().add(const Duration(days: 30)),
                  selectedDayPredicate: (day) =>
                      isSameDay(_selectedDay, normalizeDate(day)),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay = normalizeDate(selected);
                      _focusedDay = normalizeDate(focused);
                    });
                    final reservedHours =
                        _reservedHours[normalizeDate(selected)] ?? [];
                    if (reservedHours.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              "${AppLocalizations.of(context)!.reservedHours}: ${reservedHours.map((h) => DateFormat.Hm(Localizations.localeOf(context).toLanguageTag()).format(DateTime(0, 1, 1, h))).join(', ')}"),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, _) {
                      final reservedHours =
                          _reservedHours[normalizeDate(day)] ?? [];
                      return _wrapWithTooltip(day, reservedHours);
                    },
                    todayBuilder: (context, day, _) {
                      final reservedHours =
                          _reservedHours[normalizeDate(day)] ?? [];
                      return _wrapWithTooltip(day, reservedHours,
                          baseColor: Colors.orange);
                    },
                    selectedBuilder: (context, day, _) {
                      final reservedHours =
                          _reservedHours[normalizeDate(day)] ?? [];
                      return _wrapWithTooltip(day, reservedHours,
                          baseColor: Colors.deepPurple);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _buildHourlyList(availableHours),
                ),
              ],
            ),
    );
  }

  Widget _buildHourlyList(List<int> availableHours) {
    final date = normalizeDate(_selectedDay!);
    final reservedHours = _reservedHours[date] ?? [];

    if (reservedHours.length >= availableHours.length) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            AppLocalizations.of(context)!.fullyBooked,
            style: const TextStyle(
                color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    final localeTag = Localizations.localeOf(context).toLanguageTag();

    return ListView.builder(
      itemCount: availableHours.length,
      itemBuilder: (context, index) {
        final hour = availableHours[index];
        final dateTime = DateTime(
          _selectedDay!.year,
          _selectedDay!.month,
          _selectedDay!.day,
          hour,
        );

        final reserved = _isReserved(dateTime);

        return ListTile(
          title:
              Text(DateFormat.jm(localeTag).format(dateTime)), // ✅ localisé
          trailing: reserved
              ? const Icon(Icons.block, color: Colors.red)
              : const Icon(Icons.check_circle, color: Colors.green),
          onTap: reserved ? null : () => _reserveTime(dateTime),
          tileColor: reserved ? Colors.red.shade50 : Colors.green.shade50,
          leading: reserved
              ? Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _wrapWithTooltip(DateTime day, List<int> reservedHours,
      {Color baseColor = Colors.grey}) {
    final fractionReserved = (reservedHours.length / 12).clamp(0.0, 1.0);
    final reservedText = reservedHours.isNotEmpty
        ? reservedHours
            .map((h) => DateFormat.Hm(Localizations.localeOf(context).toLanguageTag())
                .format(DateTime(0, 1, 1, h)))
            .join(', ')
        : AppLocalizations.of(context)!.noReservations;
    final isFull = reservedHours.length >= 12;

    Color cellColor;
    if (isFull) {
      cellColor = Colors.redAccent;
    } else if (fractionReserved > 0.5) {
      cellColor = Colors.orangeAccent;
    } else if (fractionReserved > 0) {
      cellColor = Colors.greenAccent.shade700;
    } else {
      cellColor = baseColor;
    }

    return Tooltip(
      message: reservedText +
          (isFull ? ' (${AppLocalizations.of(context)!.fullyBooked})' : ''),
      waitDuration: const Duration(milliseconds: 500),
      child: Stack(
        children: [
          _buildDayCell(day, reservedHours, cellColor, fractionReserved),
          if (isFull)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade900,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  AppLocalizations.of(context)!.fullLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayCell(DateTime day, List<int> reservedHours, Color baseColor,
      [double? fractionReserved]) {
    fractionReserved ??= (reservedHours.length / 12).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text('${day.day}', style: const TextStyle(color: Colors.white)),
          if (reservedHours.isNotEmpty)
            Positioned(
              bottom: 2,
              left: 2,
              right: 2,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 2,
                runSpacing: 2,
                children: reservedHours
                    .map((_) => Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                        ))
                    .toList(),
              ),
            ),
          if (fractionReserved > 0)
            Positioned(
              bottom: 0,
              left: 2,
              right: 2,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.red.shade200.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fractionReserved,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
