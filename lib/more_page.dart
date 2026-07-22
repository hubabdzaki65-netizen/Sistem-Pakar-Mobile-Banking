import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_colors.dart';
import 'transaction_page.dart';
import 'loan_calculator_page.dart';
import 'deposit_calculator_page.dart';
import 'referral_page.dart';

class _MenuEntry {
  final IconData icon;
  final String label;
  final void Function(BuildContext) onTap;

  const _MenuEntry({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

// Tab version: shown as bottom-nav "More" content, so it brings its
// own teal header instead of a Scaffold/AppBar (the parent Scaffold
// already provides those).
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Lainnya',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const Expanded(child: MoreMenuList()),
      ],
    );
  }
}

// The actual menu content, shared by MorePage (bottom-nav tab, no
// back button needed) and OthersPage (pushed route, wrapped in its
// own Scaffold + back button in others_page.dart). Keeping this in
// one place means the menu never has to be kept in sync in two files.
class MoreMenuList extends StatelessWidget {
  const MoreMenuList({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionLabel('Aktivitas'),
        const SizedBox(height: 10),
        _buildMenuCard(context, [
          _MenuEntry(
            icon: Icons.receipt_long_outlined,
            label: 'Riwayat Transaksi',
            onTap: (ctx) => Navigator.push(
              ctx,
              MaterialPageRoute(builder: (context) => const TransactionPage()),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        _buildSectionLabel('Kalkulator Keuangan'),
        const SizedBox(height: 10),
        _buildMenuCard(context, [
          _MenuEntry(
            icon: Icons.calculate_outlined,
            label: 'Simulasi Kredit / Cicilan',
            onTap: (ctx) => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (context) => const LoanCalculatorPage(),
              ),
            ),
          ),
          _MenuEntry(
            icon: Icons.savings_outlined,
            label: 'Simulasi Deposito',
            onTap: (ctx) => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (context) => const DepositCalculatorPage(),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        _buildSectionLabel('Kartu'),
        const SizedBox(height: 10),
        if (user != null) _buildCardFreezeToggle(context, user.uid),
        const SizedBox(height: 20),
        _buildSectionLabel('Lainnya'),
        const SizedBox(height: 10),
        _buildMenuCard(context, [
          _MenuEntry(
            icon: Icons.card_giftcard_outlined,
            label: 'Kode Referral',
            onTap: (ctx) => Navigator.push(
              ctx,
              MaterialPageRoute(builder: (context) => const ReferralPage()),
            ),
          ),
          _MenuEntry(
            icon: Icons.info_outline,
            label: 'Tentang Aplikasi',
            onTap: (ctx) => _showAboutDialog(ctx),
          ),
        ]),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildCardFreezeToggle(BuildContext context, String uid) {
    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userRef.snapshots(),
      builder: (context, snapshot) {
        final isFrozen =
            snapshot.data?.data()?['card_frozen'] as bool? ?? false;

        return Container(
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            activeColor: const Color(0xFFD64545),
            value: isFrozen,
            onChanged: (value) async {
              await userRef.update({'card_frozen': value});
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value
                        ? 'Kartu diblokir sementara'
                        : 'Kartu diaktifkan kembali',
                  ),
                ),
              );
            },
            secondary: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (isFrozen ? const Color(0xFFD64545) : AppColors.primary)
                    .withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isFrozen ? Icons.lock_outline : Icons.credit_card,
                color: isFrozen ? const Color(0xFFD64545) : AppColors.primary,
                size: 18,
              ),
            ),
            title: const Text(
              'Blokir Kartu Sementara',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              isFrozen ? 'Kartu sedang tidak aktif' : 'Kartu aktif normal',
              style: TextStyle(
                fontSize: 12,
                color: isFrozen
                    ? const Color(0xFFD64545)
                    : AppColors.textSecondary,
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'My Bank',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.payments, color: AppColors.primary),
      ),
      children: const [
        SizedBox(height: 12),
        Text(
          'Aplikasi contoh untuk keperluan belajar/demo, dibuat dengan Flutter & Firebase.',
          style: TextStyle(fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, List<_MenuEntry> entries) {
    return Container(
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
        children: List.generate(entries.length, (index) {
          final entry = entries[index];
          final isLast = index == entries.length - 1;
          return Column(
            children: [
              InkWell(
                onTap: () => entry.onTap(context),
                borderRadius: BorderRadius.vertical(
                  top: index == 0 ? const Radius.circular(14) : Radius.zero,
                  bottom: isLast ? const Radius.circular(14) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          entry.icon,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          entry.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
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
    );
  }
}
