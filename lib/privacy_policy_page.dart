import 'package:flutter/material.dart';
import 'app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Kebijakan Privasi',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: ListView( 
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accent.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.accent, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ini adalah teks contoh untuk keperluan demo aplikasi, bukan dokumen hukum resmi. '
                    'Ganti dengan kebijakan privasi asli sebelum aplikasi dipakai secara nyata.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _PolicySection(
            title: '1. Informasi yang Kami Kumpulkan',
            body:
                'Kami mengumpulkan informasi yang kamu berikan saat mendaftar, seperti nama dan alamat '
                'email, serta data transaksi yang tercipta saat kamu menggunakan layanan transfer dan '
                'pembayaran di dalam aplikasi.',
          ),
          _PolicySection(
            title: '2. Bagaimana Kami Menggunakan Informasi',
            body:
                'Data yang dikumpulkan digunakan untuk menjalankan fitur aplikasi (seperti menampilkan '
                'saldo dan riwayat transaksi), menjaga keamanan akun, dan meningkatkan kualitas layanan.',
          ),
          const _PolicySection(
            title: '3. Berbagi Informasi',
            body:
                'Kami tidak menjual data pribadimu ke pihak ketiga. Data hanya dibagikan dengan pihak '
                'lain (misalnya penyedia infrastruktur seperti Firebase) sejauh diperlukan untuk '
                'menjalankan aplikasi ini.',
          ),
          const _PolicySection(
            title: '4. Keamanan Data',
            body:
                'Kami menerapkan langkah-langkah keamanan wajar untuk melindungi datamu, seperti aturan '
                'akses berbasis autentikasi. Namun, tidak ada sistem yang sepenuhnya bebas risiko, '
                'sehingga kami tidak dapat menjamin keamanan mutlak.',
          ),
          const _PolicySection(
            title: '5. Hak Pengguna',
            body:
                'Kamu berhak meminta akses, koreksi, atau penghapusan data pribadimu kapan saja dengan '
                'menghubungi tim dukungan kami melalui halaman Bantuan.',
          ),
          const _PolicySection(
            title: '6. Perubahan Kebijakan',
            body:
                'Kebijakan ini dapat diperbarui dari waktu ke waktu. Perubahan signifikan akan '
                'diinformasikan melalui aplikasi.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Terakhir diperbarui: Juli 2026',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
