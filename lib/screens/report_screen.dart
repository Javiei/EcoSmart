import 'package:ecosmart/services/firestore_service.dart';
import 'package:ecosmart/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Added
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String? _selectedBinId;
  int _selectedBinIndex =
      -1; // Keep index logic for UI highlight if needed, or rely on ID

  // Simulated center for getting nearby bins
  final LatLng _center = const LatLng(18.4861, -69.9312);

  Color _getStatusColor(String status) {
    switch (status) {
      case 'full':
        return AppTheme.errorRed;
      case 'warning':
        return AppTheme.warningOrange;
      default:
        return AppTheme.primaryGreen;
    }
  }

  Future<void> _submitReport() async {
    if (_selectedBinId == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Usuario no identificado')),
      );
      return;
    }

    // Demo: Always report as "full" for this screen logic, or add a selector.
    // The previous flow implied "Reportar Bote Lleno", so we assume "full".
    await _firestoreService.addReport(_selectedBinId!, 'full', user.uid);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte enviado correctamente')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Bote Lleno'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _firestoreService.getNearbyBins(_center),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final bins = snapshot.data ?? [];

          return Column(
            children: [
              // Image Placeholder
              Container(
                width: double.infinity,
                height: 250,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    '300 x 300',
                    style: TextStyle(color: Colors.black54, fontSize: 24),
                  ),
                ),
              ),

              // Toggle Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.cardBackground,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Mapa'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.cardBackground,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Lista'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Botes de Basura Cercanos',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: bins.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final bin = bins[index];
                    final isSelected = index == _selectedBinIndex;
                    final color = _getStatusColor(bin['status']);

                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedBinIndex = index;
                        _selectedBinId = bin['id'];
                      }),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(
                                  color: AppTheme.primaryGreen,
                                  width: 2,
                                )
                              : null,
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: color.withAlpha(51),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(LucideIcons.trash2, color: color),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bin['alias'] as String? ??
                                        'Bote #${bin['id']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    bin['address'] as String? ?? '',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Text(
                              'cerca', // dynamic distance would go here
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Confirm Button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedBinId != null ? _submitReport : null,
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: Colors.grey[800],
                      disabledForegroundColor: Colors.grey,
                    ),
                    child: const Text('Confirmar y Enviar Reporte'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
