import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:reserv_app/l10n/app_localizations.dart';
import 'package:reserv_app/models/terrain.dart';
import 'package:reserv_app/providers/auth_provider.dart';
import 'package:reserv_app/screens/maps/map_picker_page.dart';
import 'package:reserv_app/screens/reservations/reservation_calander_page.dart';
import 'package:reserv_app/services/terrain_service.dart';

class TerrainsPage extends StatefulWidget {
  const TerrainsPage({super.key});
  @override
  State<TerrainsPage> createState() => _TerrainsPageState();
}

class _TerrainsPageState extends State<TerrainsPage> with TickerProviderStateMixin {
  final TerrainService terrainService = TerrainService();
  final ConfettiController _confettiController =
      ConfettiController(duration: const Duration(seconds: 1));

  List<Terrain> terrains = [];
  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();
  String? selectedCity;
  final List<String> cities = ['Tunis', 'Sousse', 'Sfax', 'Monastir', 'Gabes'];

  @override
  void initState() {
    super.initState();
    _loadTerrains();
    searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTerrains() async {
    setState(() => isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token ?? '';

    if (authProvider.role == 'owner') {
      terrains = await terrainService.getMyTerrains(token);
    } else {
      terrains = await terrainService.getAllTerrains(token: token);
    }

    setState(() => isLoading = false);
  }

  Future<void> _deleteTerrain(Terrain terrain) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.confirmDelete),
        content: Text(
          AppLocalizations.of(context)!.confirmDeleteMessage(terrain.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await terrainService.deleteTerrain(
        terrain.id,
        Provider.of<AuthProvider>(context, listen: false).token ?? '',
      );
      setState(() => terrains.removeWhere((t) => t.id == terrain.id));
      _confettiController.play();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.deleted} ${terrain.name}')),
      );
    }
  }

   Future<void> _editTerrain(Terrain terrain) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final nameController = TextEditingController(text: terrain.name);
    final priceController = TextEditingController(text: terrain.pricePerHour.toString());
    final addressController = TextEditingController(text: terrain.address);

    LatLng? pickedLocation;
    String pickedAddress = terrain.address;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.editTerrain),
            content: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.name,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.pricePerHour,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MapPicker(
                              onLocationPicked: (latLng, address) {
                                pickedLocation = latLng;
                                pickedAddress = address;
                                addressController.text = pickedAddress;
                              },
                            ),
                          ),
                        );
                        setStateDialog(() {});
                      },
                      child: Text(AppLocalizations.of(context)!.pickAddress),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: addressController,
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.selectedAddress,
                        hintText: pickedAddress.isEmpty
                            ? AppLocalizations.of(context)!.noAddressSelected
                            : pickedAddress,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context)!.cancel),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      priceController.text.isEmpty) return;

                  final updated = await terrainService.updateTerrain(
                    id: terrain.id,
                    token: authProvider.token ?? '',
                    name: nameController.text,
                    address: pickedAddress,
                    pricePerHour: double.tryParse(priceController.text) ?? terrain.pricePerHour,
                  );

                  if (updated != null) {
                    setState(() {
                      final index = terrains.indexWhere((t) => t.id == terrain.id);
                      if (index != -1) terrains[index] = updated;
                    });
                    _confettiController.play();
                  }

                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context)!.save),
              ),
            ],
          );
        },
      ),
    );
  }

 Future<void> _reserveTerrain(Terrain terrain) async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);

  if (authProvider.token == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("You must log in to reserve a field.")),
    );
    return;
  }

  // Navigate to reservation calendar page
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ReservationCalendarPage(terrain: terrain)
    ),
  );
}


Future<void> _createTerrainDialog() async {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final addressController = TextEditingController(); // ✅ Nouveau contrôleur
  LatLng? pickedLocation;
  String pickedAddress = "";

  await showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setStateDialog) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.createTerrain),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.name,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.pricePerHour,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MapPicker(
                            onLocationPicked: (latLng, address) {
                              pickedLocation = latLng;
                              pickedAddress = address;
                              addressController.text = pickedAddress; // ✅ maj champ
                            },
                          ),
                        ),
                      );
                      setStateDialog(() {});
                    },
                    child: Text(AppLocalizations.of(context)!.pickAddress),
                  ),
                  const SizedBox(height: 8),

                  // ✅ Champ adresse affiché
                  TextField(
                    controller: addressController,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.selectedAddress,
                      hintText: pickedAddress.isEmpty
                          ? AppLocalizations.of(context)!.noAddressSelected
                          : pickedAddress,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    priceController.text.isEmpty ||
                    pickedLocation == null) return;

                final newTerrain = await terrainService.createTerrain(
                  token: authProvider.token ?? '',
                  name: nameController.text,
                  address: pickedAddress,
                  pricePerHour: double.tryParse(priceController.text) ?? 0.0,
                );

                if (newTerrain != null) {
                  setState(() => terrains.add(newTerrain));
                  _confettiController.play();
                }

                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.create),
            ),
          ],
        );
      },
    ),
  );
}


  bool _canEditOrDelete(Terrain terrain, String role, String? userId) {
    return (role == 'admin') || (role == 'owner' && terrain.ownerId.toString() == userId);
  }

  /// Highlight text
  RichText _highlightText(String text, String query, {bool isAddress = false}) {
    if (query.isEmpty) {
      return RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.white,
            fontSize: isAddress ? 14 : 18,
            fontWeight: isAddress ? FontWeight.normal : FontWeight.bold,
          ),
        ),
      );
    }

    final lcText = text.toLowerCase();
    final lcQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final index = lcText.indexOf(lcQuery, start);
      if (index < 0) {
        spans.add(TextSpan(
          text: text.substring(start),
          style: TextStyle(
            color: Colors.white,
            fontSize: isAddress ? 14 : 18,
            fontWeight: isAddress ? FontWeight.normal : FontWeight.bold,
          ),
        ));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(
          text: text.substring(start, index),
          style: TextStyle(
            color: Colors.white,
            fontSize: isAddress ? 14 : 18,
            fontWeight: isAddress ? FontWeight.normal : FontWeight.bold,
          ),
        ));
      }
      spans.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: TextStyle(
          color: isAddress ? Colors.lightGreenAccent : Colors.orangeAccent,
          fontSize: isAddress ? 14 : 18,
          fontWeight: FontWeight.bold,
        ),
      ));
      start = index + query.length;
    }
    return RichText(text: TextSpan(children: spans));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final role = authProvider.role ?? 'player';

    final filteredTerrains = terrains.where((terrain) {
      final matchesName = terrain.name.toLowerCase().contains(searchController.text.toLowerCase());
      final matchesCity = selectedCity == null ||
          terrain.address.toLowerCase().contains(selectedCity!.toLowerCase());
      return matchesName && matchesCity;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.terrains),
        centerTitle: true,
        backgroundColor: Colors.deepPurpleAccent,
        actions: [
          if (role == 'owner' || role == 'admin')
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _createTerrainDialog,
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 250,
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.searchHint,
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 120,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      hint: Text(AppLocalizations.of(context)!.city, overflow: TextOverflow.ellipsis),
                      value: selectedCity,
                      items: cities.map((city) {
                        return DropdownMenuItem(
                          value: city,
                          child: Text(city, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => selectedCity = val),
                    ),
                  ),
                ),
                if (selectedCity != null)
                  IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white),
                    onPressed: () => setState(() => selectedCity = null),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else
            RefreshIndicator(
              onRefresh: _loadTerrains,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  itemCount: filteredTerrains.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final terrain = filteredTerrains[index];
                    return _buildTerrainCard(
                        terrain, _canEditOrDelete(terrain, role, authProvider.userId));
                  },
                ),
              ),
            ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.red, Colors.blue, Colors.yellow, Colors.green, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerrainCard(Terrain terrain, bool showActions) {
    final hasPickedAddress = terrain.address.isNotEmpty;

    return Dismissible(
      key: ValueKey(terrain.id),
      direction: showActions ? DismissDirection.endToStart : DismissDirection.none,
      confirmDismiss: (_) async {
        if (!showActions) return false;
        _deleteTerrain(terrain);
        return false;
      },
      background: Container(
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: () {},
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurpleAccent.withOpacity(0.9), Colors.purpleAccent.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: hasPickedAddress
                ? Border.all(color: Colors.greenAccent, width: 3)
                : null,
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 3),
              )
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.sports_soccer, size: 40, color: Colors.white),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _highlightText(terrain.name, searchController.text, isAddress: false),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.white70, size: 16),
                              const SizedBox(width: 4),
                              Expanded(
                                child: _highlightText(
                                  terrain.address,
                                  searchController.text,
                                  isAddress: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${terrain.pricePerHour}/h',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Reservation Icon
              Positioned(
                bottom: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => _reserveTerrain(terrain),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.greenAccent,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.event_available, color: Colors.white, size: 20),
                  ),
                ),
              ),

              if (showActions)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _editTerrain(terrain),
                        child: const Icon(Icons.edit, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _deleteTerrain(terrain),
                        child: const Icon(Icons.delete, color: Colors.redAccent),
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
