import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ecosmart/services/firestore_service.dart';
import 'package:ecosmart/theme/app_theme.dart';
import 'package:ecosmart/widgets/bin_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _firestoreService.getBins(),
            builder: (context, snapshot) {
              final bins = snapshot.data ?? [];

              return FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: LatLng(18.4861, -69.9312), // Santo Domingo
                  initialZoom: 15.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName:
                        'com.ecosmart.app', // Consider changing this if user changes pkg name
                  ),
                  MarkerLayer(
                    markers: bins.map((bin) {
                      final status = bin['status'] as String;
                      final geoPoint = bin['location'] as GeoPoint;
                      final latLng = LatLng(
                        geoPoint.latitude,
                        geoPoint.longitude,
                      );

                      Color color = AppTheme.primaryGreen;
                      if (status == 'warning') color = AppTheme.warningOrange;
                      if (status == 'full') color = AppTheme.errorRed;

                      return Marker(
                        point: latLng,
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => BinDetailsSheet(
                                binId: bin['id'],
                                initialData: bin,
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 4),
                              ],
                            ),
                            child: const Icon(
                              LucideIcons.trash2,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
          // Search Bar
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 50,
              decoration: BoxDecoration(
                color: AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(25),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.search, color: AppTheme.textGrey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Buscar dirección o punto de referencia',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textGrey,
                      ),
                    ),
                  ),
                  const Icon(LucideIcons.mic, color: AppTheme.textGrey),
                ],
              ),
            ),
          ),
          // FABs
          Positioned(
            bottom: 20,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'add_bin',
                  backgroundColor: AppTheme.primaryGreen,
                  child: const Icon(LucideIcons.plus, color: Colors.white),
                  onPressed: () {
                    _showAddBinDialog(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddBinDialog(BuildContext context) {
    // Add bin at the current center of the map
    final center = _mapController.camera.center;
    final aliasCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text('Agregar Nuevo Bote'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Se agregará un bote en la ubicación central del mapa.'),
            const SizedBox(height: 16),
            TextField(
              controller: aliasCtrl,
              decoration: const InputDecoration(labelText: 'Nombre / Alias'),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (aliasCtrl.text.isNotEmpty) {
                Navigator.pop(ctx);
                try {
                  await _firestoreService.addBin(
                    aliasCtrl.text.trim(),
                    GeoPoint(center.latitude, center.longitude),
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Bote agregado exitosamente'),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
