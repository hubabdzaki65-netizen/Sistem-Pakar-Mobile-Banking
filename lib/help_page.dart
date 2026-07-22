import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const List<Map<String, String>> _faqs = [
    {
      'question': 'Bagaimana cara transfer ke sesama pengguna My Bank?',
      'answer':
          'Ketuk tombol QR di bagian bawah, pilih tab "Scan QR", lalu arahkan kamera ke kode QR '
          'milik penerima. Masukkan nominal dan konfirmasi pembayaran.',
    },
    {
      'question': 'Kenapa saldo saya belum berubah setelah transfer?',
      'answer':
          'Coba tutup dan buka lagi aplikasinya. Kalau masih belum berubah setelah beberapa menit, '
          'periksa halaman Riwayat Transaksi untuk memastikan transaksinya benar-benar tercatat.',
    },
    {
      'question': 'Bagaimana cara mengganti kata sandi?',
      'answer':
          'Buka Akun > Keamanan & PIN > Ubah Kata Sandi, lalu ikuti langkah yang diminta.',
    },
    {
      'question': 'Apakah PIN transaksi wajib diaktifkan?',
      'answer':
          'Tidak wajib, tapi disarankan untuk keamanan tambahan saat melakukan pembayaran. '
          'Kamu bisa mengaktifkannya di Akun > Keamanan & PIN.',
    },
  ];

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$label disalin')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Bantuan', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Pertanyaan Umum',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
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
            child: Column(
              children: List.generate(_faqs.length, (index) {
                final faq = _faqs[index];
                final isLast = index == _faqs.length - 1;
                return Column(
                  children: [
                    Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        title: Text(
                          faq['question']!,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        iconColor: AppColors.primary,
                        collapsedIconColor: AppColors.textSecondary,
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            faq['answer']!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      const Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.background,
                      ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Hubungi Kami',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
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
            child: Column(
              children: [
                _buildContactRow(
                  context: context,
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: 'support@mybank.example.com',
                ),
                const Divider(height: 24, color: AppColors.background),
                _buildContactRow(
                  context: context,
                  icon: Icons.phone_outlined,
                  label: 'Telepon',
                  value: '0800-1-234-567',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Jam layanan: Senin - Jumat, 08.00 - 20.00 WIB',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => _copyToClipboard(context, value, label),
          child: const Text(
            'Salin',
            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
