import 'package:flutter/material.dart';
import '../../config/routes.dart';
import '../../services/database_helper.dart';
import '../../services/session_manager.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/action_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _currentUser;
  int _activeDonorsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await SessionManager.getSession();
    final donors = await DatabaseHelper.instance.getActiveDonors();

    setState(() {
      _currentUser = user;
      _activeDonorsCount = donors.length;
    });
  }

  Future<void> _logout() async {
    await SessionManager.clearSession();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFEBEE), Color(0xFFFCE4EC)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEF5350), Color(0xFFEC407A)],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Welcome Back!', style: TextStyle(color: Colors.white70, fontSize: 16)),
                              const SizedBox(height: 5),
                              Text(
                                _currentUser?['name'] ?? 'User',
                                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Your Blood Type', style: TextStyle(color: Colors.white70, fontSize: 14)),
                                const SizedBox(height: 5),
                                Text(
                                  _currentUser?['bloodType'] ?? 'N/A',
                                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const Icon(Icons.bloodtype, size: 60, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Stats Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.people,
                          label: 'Active Donors',
                          value: '$_activeDonorsCount',
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: StatCard(
                          icon: Icons.favorite,
                          label: 'Lives Saved',
                          value: '127',
                          color: Colors.pink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Action Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      ActionCard(
                        icon: Icons.search,
                        title: 'Find Donors',
                        subtitle: 'Search by location & blood type',
                        color: const Color(0xFFEF5350),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.donorsList),
                      ),
                      const SizedBox(height: 16),
                      ActionCard(
                        icon: Icons.volunteer_activism,
                        title: 'Record Blood Donation',
                        subtitle: 'Update your donation history',
                        color: const Color(0xFFE91E63),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.recordDonation),
                      ),
                      const SizedBox(height: 16),
                      ActionCard(
                        icon: Icons.attach_money,
                        title: 'Monetary Donation',
                        subtitle: 'Help poor people in need',
                        color: const Color(0xFF9C27B0),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.moneyDonation),
                      ),
                      const SizedBox(height: 16),
                      ActionCard(
                        icon: Icons.person,
                        title: 'My Profile',
                        subtitle: 'View donation history & stats',
                        color: const Color(0xFF2196F3),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}