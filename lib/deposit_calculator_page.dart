import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_colors.dart';

class DepositCalculatorPage extends StatefulWidget {
  const DepositCalculatorPage({super.key});

  @override
  State<DepositCalculatorPage> createState() => _DepositCalculatorPageState();
}

class _DepositCalculatorPageState extends State<DepositCalculatorPage> {
  final _amountController = TextEditingController();
  final _tenorController = TextEditingController();
  final _rateController = TextEditingController(text: '5');

  double? _grossInterest;
  double? _tax;
  double? _netInterest;
  double? _maturityValue;

  final _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    _amountController.dispose();
    _tenorController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _calculate() {
    final principal = double.tryParse(_amountController.text);
    final tenorMonths = int.tryParse(_tenorController.text);
    final ratePercentPerYear = double.tryParse(_rateController.text);

    if (principal == null ||
        principal <= 0 ||
        tenorMonths == null ||
        tenorMonths <= 0 ||
        ratePercentPerYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi semua kolom dengan angka yang valid'),
        ),
      );
      return;
    }

    final grossInterest =
        principal * (ratePercentPerYear / 100) * (tenorMonths / 12);
    // Bunga deposito kena pajak (PPh) 20% di Indonesia untuk simpanan di atas
    // batas tertentu — dipakai di sini sebagai gambaran umum.
    final tax = grossInterest * 0.20;
    final netInterest = grossInterest - tax;
    final maturityValue = principal + netInterest;

    setState(() {
      _grossInterest = grossInterest;
      _tax = tax;
      _netInterest = netInterest;
      _maturityValue = maturityValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Simulasi Deposito',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildField(
              controller: _amountController,
              label: 'Nominal Setoran (Rp)',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: false,
              ),
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: _tenorController,
              label: 'Tenor (bulan)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: _rateController,
              label: 'Bunga per Tahun (%)',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Hitung',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (_maturityValue != null) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nilai Saat Jatuh Tempo',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatter.format(_maturityValue),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const Divider(height: 28, color: AppColors.background),
                    _buildResultRow(
                      'Bunga Kotor',
                      _formatter.format(_grossInterest),
                    ),
                    const SizedBox(height: 10),
                    _buildResultRow(
                      'Pajak (20%)',
                      '- ${_formatter.format(_tax)}',
                    ),
                    const SizedBox(height: 10),
                    _buildResultRow(
                      'Bunga Bersih',
                      _formatter.format(_netInterest),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Ini simulasi kasar termasuk potongan pajak bunga 20%. Suku bunga '
                'dan aturan pajak sebenarnya bisa beda tergantung kebijakan yang berlaku.',
                style: TextStyle(fontSize: 11.5, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required TextInputType keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
