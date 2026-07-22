import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'qr_payment.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bottom_nav_bar.dart';
import 'firebase_options.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'app_colors.dart';
import 'transaction_page.dart';
import 'transaction_receipt.dart';
import 'account_page.dart';
import 'transfer_page.dart';
import 'payment_page.dart';
import 'shop_page.dart';
import 'others_page.dart';
import 'apply_page.dart';
import 'more_page.dart';

// 1. APP ENTRY POINT
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Bank',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
        ),
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
      ),
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),

      //Add named routes here
      routes: {
        '/home': (context) => const MyHomePage(),
        '/qr_payment': (context) => const QrPaymentPage(),
      },
    );
  }
}

// Wrapper to handle authentication state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        //Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        //if user is logged in, show Main.Dart
        if (snapshot.hasData && snapshot.data != null) {
          return const MyHomePage();
        }

        //if user is not logged in, show auth screen
        return const AuthScreen();
      },
    );
  }
}

// 2. DESIGN CONSTANTS
// Shared colors now live in app_colors.dart (AppColors) to avoid
// clashing with the same constants declared in auth_screen.dart.

// Data Model for action grid buttons
class ActionItem {
  final IconData icon;
  final String label;
  final Color iconColor;

  const ActionItem({
    required this.icon,
    required this.label,
    required this.iconColor,
  });
}

// List of action items displayed in the grid
const List<ActionItem> actionItems = [
  ActionItem(
    icon: Icons.sync_alt,
    label: 'Transfer',
    iconColor: AppColors.primary,
  ),
  ActionItem(
    icon: Icons.wallet_outlined,
    label: 'Payment',
    iconColor: AppColors.primary,
  ),
  ActionItem(
    icon: Icons.shopping_cart_outlined,
    label: 'Shop',
    iconColor: AppColors.primary,
  ),
  ActionItem(icon: Icons.apps, label: 'Others', iconColor: AppColors.primary),
];

// 3. MAIN PAGE STRUCTURE
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    //Handle navigation to different pages
    switch (index) {
      case 0: //Already on Home, just update selected index
        setState(() {
          _selectedIndex = index;
        });
        break;
      case 1: // Navigate to account page (not create it yet)
        setState(() {
          _selectedIndex = index;
        });
        break;
      case 2: // Navigate to qr page (qr_payment.dart)
        Navigator.pushNamed(context, '/qr_payment');
        break;
      case 3: // Navigate to apply page (not create it yet)
        setState(() {
          _selectedIndex = index;
        });
        break;
      case 4: // Navigate to more page (not create it yet)
        setState(() {
          _selectedIndex = index;
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 0,
        elevation: 0,
        backgroundColor: AppColors.primary,
      ),

      body: _buildBody(),

      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),

      floatingActionButton: CustomFloatingActionButton(
        onPressed: () => _onItemTapped(2),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  //Pick which tab's content to show. Index 2 (QR) never lands here
  //since it navigates to a separate route instead.
  Widget _buildBody() {
    switch (_selectedIndex) {
      case 1:
        return const AccountPage();
      case 3:
        return const ApplyPage();
      case 4:
        return const MorePage();
      case 0:
      default:
        return const _HomePageContent();
    }
  }
}

// 4. PAGE CONTENT LAYOUT (modified for data fetching)
class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  //Live stream of the current user's document, so balance/name
  //update in real time (e.g. right after receiving a payment)
  //instead of only refreshing when this page is rebuilt from scratch.
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _userDocStream() {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final stream = _userDocStream();

    //If there's no logged-in user, fall back straight away
    if (stream == null) {
      return _buildContent(
        name: 'Guest',
        balance: '0.00',
        cardExpiry: '--/--',
        accountNumber: '-',
      );
    }

    //Use StreamBuilder so the card updates live whenever the
    //user's Firestore document changes (e.g. after a payment)
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        //Handle loading state (only shown once, on first connection)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 100),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        //Handle error/no data state
        if (!snapshot.hasData ||
            snapshot.hasError ||
            !(snapshot.data?.exists ?? false)) {
          //Fallback data if no Firestore data is found (e.g., deleted user document)
          const fallbackName = 'Guest';
          const fallbackBalance = '0.00';
          const fallbackCardExpiry = '--/--';
          const fallbackAccountNumber = '-';

          if (snapshot.hasError) {
            print('Error fetching user data ${snapshot.error}');
          }

          //render the UI with fallback data
          return _buildContent(
            name: fallbackName,
            balance: fallbackBalance,
            cardExpiry: fallbackCardExpiry,
            accountNumber: fallbackAccountNumber,
          );
        }

        //Extract data safely when available
        final userData = snapshot.data!.data() ?? {};
        //Default to a safe value if the field is missing
        final name = userData['name'] ?? 'User';
        //Format balance to 2 decimal places, default is '0.00
        final balance = (userData['account_balance'] is num)
            ? userData['account_balance'].toStringAsFixed(2)
            : '0.00';
        //Older accounts created before this field existed won't have it yet
        final cardExpiry = userData['card_expiry'] ?? '--/--';
        final accountNumber = userData['account_number'] ?? '-';

        //Build content, passing dynamic data
        return _buildContent(
          name: name,
          balance: balance,
          cardExpiry: cardExpiry,
          accountNumber: accountNumber,
        );
      },
    );
  }

  //Helper method to build the main scrollable content
  Widget _buildContent({
    required String name,
    required String balance,
    required String cardExpiry,
    required String accountNumber,
  }) {
    return SingleChildScrollView(
      child: Column(
        children: [
          //pass dynamic data to children
          HeaderSection(name: name),
          BankCardWidget(
            name: name,
            balance: balance,
            cardExpiry: cardExpiry,
            accountNumber: accountNumber,
          ),
          ActionGridSection(),
          TransactionHistorySection(),
        ],
      ),
    );
  }
}

// 5. HEADER SECTION
// Top Section with gradient background and greeting
class HeaderSection extends StatelessWidget {
  final String name; //new parameter for dynamic data
  const HeaderSection({super.key, required this.name}); //update constructor

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        //Gradient Background
        Container(
          height: 140,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        //Content Overlay
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 20),
              _buildGreeting(),
            ],
          ),
        ),
      ],
    );
  }

  //App bar with title and action icons
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'My Bank',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: [
            _buildCircleIcon(Icons.chat_bubble_outline),
            const SizedBox(width: 8),
            _buildCircleIcon(Icons.notifications_none),
            const SizedBox(width: 8),
            _buildCircleIconWithAction(Icons.logout, () async {
              await FirebaseAuth.instance.signOut();
            }),
          ],
        ),
      ],
    );
  }

  //Circular icon button
  Widget _buildCircleIcon(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.3),
      ),
      padding: const EdgeInsets.all(8),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  //Circular icon button with action
  Widget _buildCircleIconWithAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.3),
        ),
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  // User greeting section
  Widget _buildGreeting() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: const Icon(Icons.lock_outline, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selamat Datang,',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// 6. BANK CARD WIDGET
class BankCardWidget extends StatelessWidget {
  final String name;
  final String balance;
  final String cardExpiry;
  final String accountNumber;

  const BankCardWidget({
    super.key,
    required this.name,
    required this.balance,
    required this.cardExpiry,
    required this.accountNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      padding: const EdgeInsets.all(20),
      height: 214,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildCardTop(),
          _buildBalanceDisplay(),
          _buildCardNumber(),
          _buildCardDetails(),
        ],
      ),
    );
  }

  Widget _buildCardTop() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Text(
          'My Bank',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'VISA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                blurRadius: 5,
                color: Colors.black54,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceDisplay() {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp. ',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saldo Anda',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Container(width: 28, height: 2, color: Colors.white),
        const SizedBox(height: 6),
        Text(
          formatter.format(double.parse(balance.toString())),
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  //Groups the account number into 4-digit chunks for readability,
  //e.g. "1234567890" -> "1234 5678 90"
  String _formatAccountNumber(String number) {
    if (number == '-' || number.isEmpty) return number;
    final buffer = StringBuffer();
    for (int i = 0; i < number.length; i += 4) {
      final end = (i + 4 < number.length) ? i + 4 : number.length;
      buffer.write(number.substring(i, end));
      if (end != number.length) buffer.write(' ');
    }
    return buffer.toString();
  }

  Widget _buildCardNumber() {
    return Text(
      _formatAccountNumber(accountNumber),
      style: TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.bold,
        letterSpacing: 3,
      ),
    );
  }

  Widget _buildCardDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pemilik Kartu',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            Text(
              name.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Expires',
              style: TextStyle(color: Colors.white, fontSize: 15),
            ),
            Text(
              cardExpiry,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// 7. ACTION GRID SECTION
class ActionGridSection extends StatelessWidget {
  const ActionGridSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apa yang ingin kamu lakukan hari ini?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 15),
            GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.8,
              children: actionItems
                  .map((item) => ActionButton(item: item))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

//individual actionbutton in the grid
class ActionButton extends StatelessWidget {
  final ActionItem item;

  const ActionButton({super.key, required this.item});

  void _handleTap(BuildContext context) {
    Widget? destination;
    switch (item.label) {
      case 'Transfer':
        destination = const TransferPage();
        break;
      case 'Payment':
        destination = const PaymentPage();
        break;
      case 'Shop':
        destination = const ShopPage();
        break;
      case 'Others':
        destination = const OthersPage();
        break;
    }

    if (destination != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => destination!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _handleTap(context),
      borderRadius: BorderRadius.circular(15),

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.iconColor, size: 30),
            const SizedBox(height: 8),
            Text(
              item.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 8. TRANSACTION HISTORY SECTION
class TransactionHistorySection extends StatelessWidget {
  const TransactionHistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            _buildSectionHeader(context),
            const SizedBox(height: 10),
            if (user == null)
              _buildEmptyMessage('Silakan masuk untuk melihat transaksi')
            else
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('transactions')
                    .where('userId', isEqualTo: user.uid)
                    .orderBy('timestamp', descending: true)
                    .limit(5)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Column(
                      children: List.generate(
                        3,
                        (index) => const TransactionRowSkeleton(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildEmptyMessage('Gagal memuat transaksi.');
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return _buildEmptyMessage('Belum ada transaksi.');
                  }

                  return Column(
                    children: docs
                        .map(
                          (doc) =>
                              TransactionRow(data: doc.data(), docId: doc.id),
                        )
                        .toList(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMessage(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
    );
  }
}

// Section header with See All button
Widget _buildSectionHeader(BuildContext context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text(
        'Riwayat Transaksi',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TransactionPage()),
          );
        },
        child: const Text(
          'Lihat Semuanya',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

//Single transaction row backed by real Firestore data
class TransactionRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final String? docId;

  const TransactionRow({super.key, required this.data, this.docId});

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final type = data['type'] as String? ?? 'debit';
    final isCredit = type == 'credit';
    final amount = (data['amount'] ?? 0) as num;
    final description = data['description'] as String? ?? 'Transaksi';
    final category = data['category'] as String? ?? '';
    final timestamp = data['timestamp'] as Timestamp?;
    final date = timestamp?.toDate();

    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final amountColor = isCredit
        ? const Color(0xFF1D9E75)
        : AppColors.textPrimary;
    final sign = isCredit ? '+ ' : '- ';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TransactionReceiptScreen(data: data, transactionId: docId),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCredit
                    ? const Color(0xFF1D9E75).withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCredit ? Icons.south_west : Icons.north_east,
                color: isCredit ? const Color(0xFF1D9E75) : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.isNotEmpty
                        ? category
                        : (date != null ? _formatTime(date) : ''),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$sign${formatter.format(amount)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//Skeleton version shown only while the stream is first connecting
class TransactionRowSkeleton extends StatelessWidget {
  const TransactionRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          _buildIconPlaceHolder(),
          const SizedBox(width: 15),
          _buildDetailsPlaceHolder(),
          const SkeletonContainer(width: 70, height: 16, radius: 4),
        ],
      ),
    );
  }
}

// Transaction icon placeholder
Widget _buildIconPlaceHolder() {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.2),
          spreadRadius: 1,
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ],
    ),

    child: const SkeletonContainer(width: 24, height: 24, radius: 4),
  );
}

//Transaction details placeholder
Widget _buildDetailsPlaceHolder() {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        SkeletonContainer(width: 120, height: 16, radius: 4),
        SizedBox(height: 5),
        SkeletonContainer(width: 80, height: 14, radius: 4),
      ],
    ),
  );
}

// 9. Utility Widget
class SkeletonContainer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonContainer({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
