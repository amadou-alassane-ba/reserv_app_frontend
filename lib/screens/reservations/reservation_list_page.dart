import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:reserv_app/models/reservation.dart';
import 'package:reserv_app/providers/auth_provider.dart';
import 'package:reserv_app/services/reservation_service.dart';
import 'package:reserv_app/l10n/app_localizations.dart';

class ReservationsListPage extends StatefulWidget {
  const ReservationsListPage({super.key});

  @override
  State<ReservationsListPage> createState() => _ReservationsListPageState();
}

class _ReservationsListPageState extends State<ReservationsListPage>
    with SingleTickerProviderStateMixin {
  final ReservationService reservationService = ReservationService();
  List<Reservation> _reservations = [];
  bool isLoading = true;
  String? _userRole;
  String? _userId;

  Map<int, String> terrainNames = {}; // terrainId → name
  Map<int, String> phoneNumbers = {}; // userId → phone
  Map<int, int> reservationOwnerIds = {}; // reservationId → ownerId

  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    _loadReservations();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _loadReservations() async {
    setState(() => isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token!;
    _userRole = authProvider.role;
    _userId = authProvider.userId;

    List<Reservation> reservations = [];

    try {
      if (_userRole == 'owner') {
        reservations = await reservationService.getOwnerReservations(token);
      } else {
        reservations = await reservationService.getPlayerReservations(token);
      }

      final Set<int> userIdsToFetch = {};
      final Set<int> ownerIdsToFetch = {};
      final Set<int> terrainIdsToFetch = {};

      for (var r in reservations) {
        terrainIdsToFetch.add(r.terrainId);

        if (_userRole == 'owner') {
          userIdsToFetch.add(r.userId);
        } else {
          ownerIdsToFetch.add(r.userId);
        }
      }

      for (var terrainId in terrainIdsToFetch) {
        if (!terrainNames.containsKey(terrainId)) {
          final terrainData =
              await reservationService.getTerrainById(token, terrainId);
          terrainNames[terrainId] =
              terrainData['name'] ?? AppLocalizations.of(context)!.unknownTerrain;

          if (_userRole != 'owner') {
            final ownerId = terrainData['ownerId'];
            for (var r
                in reservations.where((res) => res.terrainId == terrainId)) {
              reservationOwnerIds[r.id] = ownerId;
              ownerIdsToFetch.add(ownerId);
            }
          }
        }
      }

      final allUserIds =
          _userRole == 'owner' ? userIdsToFetch : ownerIdsToFetch;
      for (var userId in allUserIds) {
        if (!phoneNumbers.containsKey(userId)) {
          final user = await reservationService.getUserById(userId, token);
          phoneNumbers[userId] =
              user?['phoneNumber'] ?? AppLocalizations.of(context)!.unknownUser;
        }
      }

      setState(() {
        _reservations = reservations;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              "${AppLocalizations.of(context)!.failedLoadReservations}: $e"),
        ),
      );
    }
  }

  Future<void> _updateStatus(int reservationId, String newStatus) async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final token = authProvider.token ?? '';
  final locale = Localizations.localeOf(context).toLanguageTag();

  try {
    // Get reservation and terrain info for notifications
    final reservation = _reservations.firstWhere((r) => r.id == reservationId);
    final playerName = phoneNumbers[reservation.userId] ?? 'Player';
    final terrainName = terrainNames[reservation.terrainId] ?? 'Unknown Terrain';

    await reservationService.updateReservationStatus(
      token: token,
      reservationId: reservationId,
      status: newStatus,
      locale: locale,
      playerName: playerName,
      terrainName: terrainName,
    );

    // Update local state
    setState(() {
      _reservations = _reservations.map((r) {
        if (r.id == reservationId) {
          return Reservation(
            id: r.id,
            userId: r.userId,
            terrainId: r.terrainId,
            startTime: r.startTime,
            endTime: r.endTime,
            status: newStatus,
          );
        }
        return r;
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.statusUpdated(newStatus))),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${AppLocalizations.of(context)!.failedUpdateStatus}: $e")),
    );
  }
}

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'declined':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  Widget _shimmerBox({double height = 16, double width = 100}) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                Colors.grey.shade300,
                Colors.grey.shade100,
                Colors.grey.shade300
              ],
              stops: [
                (_shimmerController.value - 0.3).clamp(0.0, 1.0),
                _shimmerController.value.clamp(0.0, 1.0),
                (_shimmerController.value + 0.3).clamp(0.0, 1.0),
              ],
              begin: const Alignment(-1, 0),
              end: const Alignment(1, 0),
            ).createShader(bounds);
          },
          child: Container(
            height: height,
            width: width,
            color: Colors.grey.shade300,
          ),
          blendMode: BlendMode.srcATop,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.reservations),
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reservations.isEmpty
              ? Center(child: Text(loc.noReservations))
              : ListView.builder(
                  itemCount: _reservations.length,
                  itemBuilder: (context, index) {
                    final r = _reservations[index];
                    final dateStart =
                        DateFormat('HH:mm dd/MM/yyyy').format(r.startTime);
                    final dateEnd =
                        DateFormat('HH:mm dd/MM/yyyy').format(r.endTime);
                    final terrainName = terrainNames[r.terrainId] ?? '';

                    final phone = _userRole == 'owner'
                        ? phoneNumbers[r.userId]
                        : phoneNumbers[reservationOwnerIds[r.id]];

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Terrain Name + Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: terrainName.isEmpty
                                      ? _shimmerBox(height: 20, width: 120)
                                      : Text(
                                          terrainName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.deepPurple,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _statusColor(r.status),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    loc.statusLabel(r.status),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Phone Number
                            Row(
                              children: [
                                const Icon(Icons.phone,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: phone == null || phone.isEmpty
                                      ? _shimmerBox(height: 16, width: 100)
                                      : Text(
                                          phone,
                                          style: const TextStyle(fontSize: 14),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            // Start & End
                            Row(
                              children: [
                                const Icon(Icons.access_time,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text("${loc.start}: $dateStart"),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(Icons.access_time_filled,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 6),
                                Text("${loc.end}: $dateEnd"),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Status dropdown for owner
                            if (_userRole == 'owner')
                              Row(
                                children: [
                                  const Icon(Icons.edit,
                                      size: 18, color: Colors.grey),
                                  const SizedBox(width: 6),
                                  DropdownButton<String>(
                                    value: r.status,
                                    items: [
                                      'pending',
                                      'accepted',
                                      'declined',
                                      'cancelled'
                                    ]
                                        .map((status) => DropdownMenuItem(
                                              value: status,
                                              child: Text(
                                                  loc.statusLabel(status)),
                                            ))
                                        .toList(),
                                    onChanged: (newStatus) {
                                      if (newStatus != null) {
                                        _updateStatus(r.id, newStatus);
                                      }
                                    },
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
