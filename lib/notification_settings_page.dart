import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_colors.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Notifikasi', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: user == null
          ? const Center(
              child: Text(
                'Silakan masuk terlebih dahulu',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                final data = snapshot.data?.data() ?? {};
                final settings =
                    (data['notification_settings'] as Map<String, dynamic>?) ??
                    {};

                final transaksi = settings['transaksi'] as bool? ?? true;
                final promo = settings['promo'] as bool? ?? true;
                final keamanan = settings['keamanan'] as bool? ?? true;

                Future<void> updateSetting(String key, bool value) {
                  return FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .update({'notification_settings.$key': value});
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildToggleCard(
                      icon: Icons.swap_horiz,
                      title: 'Notifikasi Transaksi',
                      subtitle:
                          'Dapat pemberitahuan setiap ada uang masuk atau keluar',
                      value: transaksi,
                      onChanged: (v) => updateSetting('transaksi', v),
                    ),
                    const SizedBox(height: 14),
                    _buildToggleCard(
                      icon: Icons.local_offer_outlined,
                      title: 'Promo & Penawaran',
                      subtitle:
                          'Info promo, cashback, dan penawaran menarik lainnya',
                      value: promo,
                      onChanged: (v) => updateSetting('promo', v),
                    ),
                    const SizedBox(height: 14),
                    _buildToggleCard(
                      icon: Icons.shield_outlined,
                      title: 'Keamanan Akun',
                      subtitle:
                          'Peringatan login baru atau aktivitas mencurigakan',
                      value: keamanan,
                      onChanged: (v) => updateSetting('keamanan', v),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildToggleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        activeColor: AppColors.primary,
        secondary: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
