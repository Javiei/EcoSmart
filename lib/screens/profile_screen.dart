import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecosmart/services/auth_service.dart';
import 'package:ecosmart/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final user = authService.currentUser;

    if (user == null) {
      return const Center(child: Text("No user logged in"));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final exists = snapshot.data!.exists;
          final userData = exists
              ? snapshot.data!.data() as Map<String, dynamic>
              : <String, dynamic>{};

          final displayName =
              userData['displayName'] ?? user.displayName ?? 'Usuario Nuevo';
          final email = userData['email'] ?? user.email ?? '';
          final reportsCount = userData['reportsSubmitted'] ?? 0;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (!exists)
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.warningOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.warningOrange),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Perfil no inicializado",
                            style: TextStyle(
                              color: AppTheme.warningOrange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () async {
                              // Initialize profile
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .set({
                                    'uid': user.uid,
                                    'email': user.email,
                                    'displayName':
                                        user.displayName ?? 'Usuario',
                                    'reportsSubmitted': 0,
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.warningOrange,
                            ),
                            child: const Text("Crear Perfil"),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),
                  // Avatar
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppTheme.cardBackground,
                        child: Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 40,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.edit2,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(email, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.cardBackground,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.grey),
                    ),
                    child: const Text('Editar Perfil'),
                  ),
                  const SizedBox(height: 30),

                  // Stats Section
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ACTIVIDAD',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            LucideIcons.fileText,
                            color: AppTheme.primaryGreen,
                          ),
                          title: const Text('Mis Reportes'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                reportsCount.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          onTap: () {},
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ListTile(
                          leading: const Icon(
                            LucideIcons.barChart2,
                            color: AppTheme.warningOrange,
                          ),
                          title: const Text('Estadísticas'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                          ),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Settings Section
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'AJUSTES DE LA APLICACIÓN',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(
                            LucideIcons.bell,
                            color: Colors.blue,
                          ),
                          title: const Text('Notificaciones'),
                          value: true,
                          onChanged: (val) {},
                          activeColor: AppTheme.primaryGreen,
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ListTile(
                          leading: const Icon(
                            LucideIcons.globe,
                            color: Colors.purple,
                          ),
                          title: const Text('Idioma'),
                          trailing: const Text(
                            'Español',
                            style: TextStyle(color: Colors.grey),
                          ),
                          onTap: () {},
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ListTile(
                          leading: const Icon(
                            LucideIcons.map,
                            color: Colors.orange,
                          ),
                          title: const Text('Tipo de Mapa'),
                          trailing: const Text(
                            'OSM',
                            style: TextStyle(color: Colors.grey),
                          ),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () async {
                        await authService.signOut();
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.errorRed,
                      ),
                      child: const Text('Cerrar Sesión'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
