import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:ecosmart/services/firestore_service.dart';
import 'package:ecosmart/theme/app_theme.dart';
import 'package:ecosmart/widgets/bin_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointAnnotationManager;

  // Custom storage for annotation data
  final Map<String, Map<String, dynamic>> _annotationBinData = {};

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    await Permission.locationWhenInUse.request();
    _mapboxMap = mapboxMap;
    // Create annotation manager
    _pointAnnotationManager = await mapboxMap.annotations
        .createPointAnnotationManager();

    if (mounted) {
      setState(() {});
    }

    debugPrint("Mapbox map created.");
    // Force style load
    await mapboxMap.loadStyleURI(
      "mapbox://styles/jash1809/cmkmvzq52000z01qoa7ol8ugb",
    );

    // Enable gestures
    try {
      await mapboxMap.gestures.updateSettings(
        GesturesSettings(
          pitchEnabled: true,
          rotateEnabled: true,
          scrollEnabled: true,
          pinchToZoomEnabled: true,
          doubleTapToZoomInEnabled: true,
        ),
      );
    } catch (e) {
      debugPrint("Error setting gestures: $e");
    }

    // Enable Location Component (Puck)
    try {
      await mapboxMap.location.updateSettings(
        LocationComponentSettings(enabled: true, pulsingEnabled: true),
      );
    } catch (e) {
      debugPrint("Error enabling location component: $e");
    }

    // Move to user location
    try {
      final position = await geo.Geolocator.getCurrentPosition();
      await mapboxMap.setCamera(
        CameraOptions(
          center: Point(
            coordinates: Position(position.longitude, position.latitude),
          ),
          zoom: 15.0,
        ),
      );
    } catch (e) {
      debugPrint("Error getting location: $e");
    }

    // Create and add custom iconss
    try {
      final okBytes = await _createMarkerImage(AppTheme.primaryGreen);
      await mapboxMap.style.addStyleImage(
        "bin-icon-ok",
        1.0,
        MbxImage(width: 32, height: 32, data: okBytes),
        false,
        [],
        [],
        null,
      );

      final warningBytes = await _createMarkerImage(Colors.amber);
      await mapboxMap.style.addStyleImage(
        "bin-icon-warning",
        1.0,
        MbxImage(width: 32, height: 32, data: warningBytes),
        false,
        [],
        [],
        null,
      );

      final fullBytes = await _createMarkerImage(Colors.red);
      await mapboxMap.style.addStyleImage(
        "bin-icon-full",
        1.0,
        MbxImage(width: 32, height: 32, data: fullBytes),
        false,
        [],
        [],
        null,
      );
    } catch (e) {
      debugPrint("Error creating icons: $e");
    }

    // Modern way to handle clicks using the manager's listeners
    // Use the functional (though deprecated) listener to ensure stability
    _pointAnnotationManager?.addOnPointAnnotationClickListener(
      MyAnnotationClickListener((annotation) {
        if (!mounted) return;
        final bin = _annotationBinData[annotation.id];
        if (bin != null) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) =>
                BinDetailsSheet(binId: bin['id'], initialData: bin),
          );
        }
      }),
    );
  }

  Future<Uint8List> _createMarkerImage(Color color) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    // Canvas size 32x32

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Draw circle background (Radius 15 centered at 16,16)
    canvas.drawCircle(const ui.Offset(16, 16), 15, paint);

    // Draw Border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2; // Thinner border
    canvas.drawCircle(const ui.Offset(16, 16), 15, borderPaint);

    // Draw Icon
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(LucideIcons.trash2.codePoint),
      style: TextStyle(
        fontSize: 18, // Smaller font size
        fontFamily: LucideIcons.trash2.fontFamily,
        package: LucideIcons.trash2.fontPackage,
        color: Colors.white,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      ui.Offset((32 - textPainter.width) / 2, (32 - textPainter.height) / 2),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(32, 32);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  void _updateMarkers(List<Map<String, dynamic>> bins) async {
    if (_pointAnnotationManager == null) return;

    // Clear existing
    await _pointAnnotationManager?.deleteAll();
    _annotationBinData.clear();

    final List<PointAnnotationOptions> options = [];

    // Create options for all bins
    for (var bin in bins) {
      final geoPoint = bin['location'] as GeoPoint;
      // Note: Mapbox uses lng, lat order
      final point = Point(
        coordinates: Position(geoPoint.longitude, geoPoint.latitude),
      );

      String iconImage = "bin-icon-ok";
      final status = bin['status'] ?? 'ok';
      if (status == 'warning') {
        iconImage = "bin-icon-warning";
      } else if (status == 'full') {
        iconImage = "bin-icon-full";
      }

      options.add(
        PointAnnotationOptions(
          geometry: point,
          // textField: bin['alias'] ?? 'Bote',
          iconImage: iconImage,
          iconSize: 1.0,
          iconAnchor: IconAnchor.BOTTOM,
        ),
      );
    }

    // Create the annotations in batch
    final createdAnnotations = await _pointAnnotationManager?.createMulti(
      options,
    );

    // Map the created IDs to our bin data
    if (createdAnnotations != null) {
      for (int i = 0; i < createdAnnotations.length; i++) {
        final annotation = createdAnnotations[i];
        if (annotation != null && i < bins.length) {
          _annotationBinData[annotation.id] = bins[i];
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: Colors.teal[900],
          ), // Debug background: Teal means forced style load.
          Positioned.fill(
            child: MapWidget(
              textureView: true,
              styleUri: 'mapbox://styles/jash1809/cmkmvzq52000z01qoa7ol8ugb',
              cameraOptions: CameraOptions(
                center: Point(coordinates: Position(-69.9312, 18.4861)),
                zoom: 15.0,
                pitch: 45.0,
              ),
              onMapCreated: _onMapCreated,
            ),
          ),

          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _firestoreService.getBins(),
            builder: (context, snapshot) {
              if (snapshot.hasData &&
                  _mapboxMap != null &&
                  _pointAnnotationManager != null) {
                // Update markers when data arrives without rebuilding the map widget
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _updateMarkers(snapshot.data!);
                });
              }
              return const SizedBox.shrink();
            },
          ),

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
                      'Buscar dirección...',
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

          Positioned(
            bottom: 20,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'add_bin',
              backgroundColor: AppTheme.primaryGreen,
              child: const Icon(LucideIcons.plus, color: Colors.white),
              onPressed: () => _onAddBinPressed(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onAddBinPressed() async {
    if (_mapboxMap == null || !mounted) return;

    final camera = await _mapboxMap!.getCameraState();
    final center = camera.center;

    // Generate simplified ID
    final randomId = DateTime.now().millisecondsSinceEpoch.toString().substring(
      8,
    );
    final generatedAlias = "Bote #$randomId";

    if (!mounted) return;

    if (context.mounted) {
      _showConfirmationDialog(center, generatedAlias);
    }
  }

  void _showConfirmationDialog(Point center, String generatedAlias) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text('Confirmar Ubicación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Deseas agregar un nuevo bote en esta ubicación?',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'ID Asignado:',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            Text(
              generatedAlias,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Coordenadas:',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            Text(
              '${center.coordinates.lat.toStringAsFixed(5)}, ${center.coordinates.lng.toStringAsFixed(5)}',
              style: Theme.of(context).textTheme.bodyMedium,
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
              Navigator.pop(ctx);
              try {
                final lng = center.coordinates.lng;
                final lat = center.coordinates.lat;

                await _firestoreService.addBin(
                  generatedAlias,
                  GeoPoint(lat as double, lng as double),
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bote agregado exitosamente'),
                      backgroundColor: AppTheme.primaryGreen,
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
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}

class MyAnnotationClickListener extends OnPointAnnotationClickListener {
  final void Function(PointAnnotation) onClick;
  MyAnnotationClickListener(this.onClick);

  @override
  void onPointAnnotationClick(PointAnnotation annotation) {
    onClick(annotation);
  }
}
