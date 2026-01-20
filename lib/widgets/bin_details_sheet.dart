import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecosmart/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ecosmart/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class BinDetailsSheet extends StatelessWidget {
  final String binId;
  final Map<String, dynamic> initialData;

  const BinDetailsSheet({
    super.key,
    required this.binId,
    required this.initialData,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bins')
          .doc(binId)
          .snapshots(),
      initialData:
          null, // Can't easily use initialData doc without object, so we handle loading
      builder: (context, snapshot) {
        final data = snapshot.hasData && snapshot.data!.exists
            ? snapshot.data!.data() as Map<String, dynamic>
            : initialData;

        final status = data['status'] as String? ?? 'ok';
        final alias = data['alias'] as String? ?? 'Bote';
        final address = data['address'] as String? ?? 'Sin dirección';

        DateTime? lastReportDate;
        final rawLastReport = data['lastReport'];
        if (rawLastReport is Timestamp) {
          lastReportDate = rawLastReport.toDate();
        } else if (rawLastReport is DateTime) {
          lastReportDate = rawLastReport;
        }

        // Status Logic
        Color color = AppTheme.primaryGreen;
        String statusText = 'Vacío';
        int percentage = 0;

        if (status == 'warning') {
          color = AppTheme.warningOrange;
          statusText = 'Medio Lleno';
          percentage = 50;
        } else if (status == 'full') {
          color = AppTheme.errorRed;
          statusText = 'Lleno';
          percentage = 95;
        }

        String timeAgo = 'Hace un momento';
        if (lastReportDate != null) {
          final diff = DateTime.now().difference(lastReportDate);
          if (diff.inHours > 0) {
            timeAgo = 'Hace ${diff.inHours} horas';
          } else if (diff.inMinutes > 0) {
            timeAgo = 'Hace ${diff.inMinutes} minutos';
          }
        }

        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.darkBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Detalles del Bote',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.grey),

              // Content
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Status Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () =>
                                    _showStatusUpdateDialog(context, binId),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    LucideIcons.trash2,
                                    color: color,
                                    size: 30,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          '$statusText ($percentage%)',
                                          style: TextStyle(
                                            color: color,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          width: 40,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: Colors.grey,
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      alias,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      address,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Último reporte: $timeAgo',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showStatusUpdateDialog(context, binId),
                              icon: const Icon(LucideIcons.edit3),
                              label: const Text('Actualizar Estado'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    // History would ideally also be a stream of subcollection
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showStatusUpdateDialog(BuildContext context, String binId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text('Actualizar Estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusOption(
              context,
              binId,
              'ok',
              'Vacío',
              AppTheme.primaryGreen,
            ),
            _buildStatusOption(
              context,
              binId,
              'warning',
              'Medio Lleno',
              AppTheme.warningOrange,
            ),
            _buildStatusOption(
              context,
              binId,
              'full',
              'Lleno',
              AppTheme.errorRed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusOption(
    BuildContext context,
    String binId,
    String status,
    String label,
    Color color,
  ) {
    return ListTile(
      leading: Icon(LucideIcons.trash2, color: color),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: () async {
        Navigator.pop(context);
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirestoreService().addReport(binId, status, user.uid);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Estado actualizado a: $label'),
                backgroundColor: color,
              ),
            );
          }
        }
      },
    );
  }
}
