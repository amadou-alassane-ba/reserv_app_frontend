import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:reserv_app/l10n/app_localizations.dart';


class MapPicker extends StatefulWidget {
  final Function(LatLng, String) onLocationPicked;

  const MapPicker({super.key, required this.onLocationPicked});

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker>
    with SingleTickerProviderStateMixin {
  LatLng selected = LatLng(36.8065, 10.1815); // Default: Tunis
  LatLng? currentLocation;
  String address = "";
  final searchController = TextEditingController();
  final MapController _mapController = MapController();
  double _currentZoom = 13.0;

  List<Map<String, dynamic>> _searchResults = [];
  int _highlightedIndex = -1;
  final ScrollController _scrollController = ScrollController();

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _updateAddress(selected);
    _goToCurrentLocation(auto: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation =
        Tween<double>(begin: 0.7, end: 1.3).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _updateAddress(LatLng point) async {
    try {
      final placemarks =
          await placemarkFromCoordinates(point.latitude, point.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          address = "${place.street}, ${place.locality}, ${place.country}";
        });
      }
    } catch (e) {
      setState(() {
        address = "${point.latitude}, ${point.longitude}";
      });
    }
  }

  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    final url = Uri.parse(
        "https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=5");
    final response = await http.get(url, headers: {'User-Agent': 'reserv_app'});

    if (response.statusCode == 200) {
      final results = jsonDecode(response.body) as List;
      setState(() {
        _searchResults =
            results.map((e) => e as Map<String, dynamic>).toList();
        _highlightedIndex = 0;
      });
      if (_searchResults.isNotEmpty) _updateMarkerFromIndex(0);
    }
  }

  void _updateMarkerFromIndex(int index) {
    if (index < 0 || index >= _searchResults.length) return;
    final result = _searchResults[index];
    final lat = double.parse(result['lat']);
    final lon = double.parse(result['lon']);
    final point = LatLng(lat, lon);
    setState(() {
      selected = point;
    });
    _mapController.move(selected, _currentZoom);
    _updateAddress(point);

    _scrollController.animateTo(
      index * 48.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  String _getReadableAddress(Map<String, dynamic> result) {
    final address = result['address'] ?? {};
    final street = address['road'] ?? '';
    final city = address['city'] ?? address['town'] ?? address['village'] ?? '';
    final country = address['country'] ?? '';
    return [street, city, country].where((e) => e.isNotEmpty).join(', ');
  }

  void _selectSuggestion(Map<String, dynamic> result) {
    final lat = double.parse(result['lat']);
    final lon = double.parse(result['lon']);
    final point = LatLng(lat, lon);
    final readableAddress = _getReadableAddress(result);
    setState(() {
      selected = point;
      address = readableAddress;
      searchController.text = readableAddress;
      _searchResults = [];
      _highlightedIndex = -1;
    });
    _mapController.move(selected, _currentZoom);
    _updateAddress(point);
  }

  void _onKey(RawKeyEvent event) {
    if (_searchResults.isEmpty) return;
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        setState(() {
          _highlightedIndex = (_highlightedIndex + 1) % _searchResults.length;
        });
        _updateMarkerFromIndex(_highlightedIndex);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        setState(() {
          _highlightedIndex =
              (_highlightedIndex - 1 + _searchResults.length) % _searchResults.length;
        });
        _updateMarkerFromIndex(_highlightedIndex);
      } else if (event.logicalKey == LogicalKeyboardKey.enter &&
          _highlightedIndex >= 0) {
        _selectSuggestion(_searchResults[_highlightedIndex]);
      }
    }
  }

  RichText _highlightMatch(String text, String query, bool isHighlighted) {
    if (query.isEmpty) {
      return RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(color: isHighlighted ? Colors.white : Colors.black),
        ),
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;
    int index;

    while ((index = lowerText.indexOf(lowerQuery, start)) != -1) {
      if (index > start) {
        spans.add(TextSpan(
            text: text.substring(start, index),
            style: TextStyle(color: isHighlighted ? Colors.white : Colors.black)));
      }
      spans.add(TextSpan(
          text: text.substring(index, index + query.length),
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isHighlighted ? Colors.yellow : Colors.blue)));
      start = index + query.length;
    }
    if (start < text.length) {
      spans.add(TextSpan(
          text: text.substring(start),
          style: TextStyle(color: isHighlighted ? Colors.white : Colors.black)));
    }

    return RichText(text: TextSpan(children: spans));
  }

  Future<void> _goToCurrentLocation({bool auto = false}) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!auto) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.locationServicesDisabled)),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!auto) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context)!.locationPermissionDenied)),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!auto) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.locationPermissionDeniedForever)),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final point = LatLng(position.latitude, position.longitude);
      setState(() {
        selected = point;
        currentLocation = point;
      });
      _mapController.move(point, _currentZoom);
      _updateAddress(point);
    } catch (e) {
      if (!auto) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${AppLocalizations.of(context)!.locationError} $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!; // ✅ raccourci
    return Scaffold(
      appBar: AppBar(title: Text(loc.pickLocation)), // ✅ traduit
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: RawKeyboardListener(
              focusNode: FocusNode(),
              onKey: _onKey,
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      labelText: loc.searchAddress, // ✅ traduit
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: _searchAddress,
                  ),
                  if (_searchResults.isNotEmpty)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.3,
                      ),
                      child: Scrollbar(
                        child: ListView.builder(
                          controller: _scrollController,
                          shrinkWrap: true,
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final result = _searchResults[index];
                            final isHighlighted = index == _highlightedIndex;
                            final readableAddress = _getReadableAddress(result);
                            return GestureDetector(
                              onTap: () => _selectSuggestion(result),
                              child: Container(
                                color: isHighlighted ? Colors.blueAccent : null,
                                padding: const EdgeInsets.all(8.0),
                                child: _highlightMatch(
                                    readableAddress,
                                    searchController.text,
                                    isHighlighted),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: selected,
                initialZoom: _currentZoom,
                onTap: (tapPosition, point) {
                  setState(() {
                    selected = point;
                  });
                  _updateAddress(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'com.example.reserv_app',
                ),
                if (currentLocation != null) ...[
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: currentLocation!,
                        color: Colors.blue.withOpacity(0.3),
                        borderStrokeWidth: 2,
                        borderColor: Colors.blue,
                        radius: 100,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: currentLocation!,
                        width: 40,
                        height: 40,
                        child: AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pulseAnimation.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                MarkerLayer(
                  markers: [
                    Marker(
                      point: selected,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.location_pin,
                          color: Colors.red, size: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("${loc.selectedAddress}: $address"), // ✅ traduit
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "currentLocation",
            child: const Icon(Icons.my_location),
            onPressed: () => _goToCurrentLocation(auto: false),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: "confirm",
            child: const Icon(Icons.check),
            onPressed: () {
              widget.onLocationPicked(selected, address);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
