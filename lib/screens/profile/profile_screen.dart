// ========================================
// FILE: lib/screens/profile/profile_screen.dart
// ========================================
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/database_helper.dart';
import '../../services/session_manager.dart';
import '../../widgets/stat_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _currentUser;
  List<Map<String, dynamic>> _bloodDonations = [];
  int _donationCount = 0;
  String? _lastDonationDate;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final user = await SessionManager.getSession();
    final donations = await DatabaseHelper.instance.getUserBloodDonations(user?['id']);
    final count = await DatabaseHelper.instance.getBloodDonationCount(user?['id']);
    final lastDate = await DatabaseHelper.instance.getLastDonationDate(user?['id']);

    setState(() {
      _currentUser = user;
      _bloodDonations = donations;
      _donationCount = count;
      _lastDonationDate = lastDate;
    });
  }

  String _getDaysSinceLastDonation() {
    if (_lastDonationDate == null) return 'No donations yet';

    final lastDate = DateTime.parse(_lastDonationDate!);
    final difference = DateTime.now().difference(lastDate).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return '1 day ago';
    return '$difference days ago';
  }

  bool _canDonateAgain() {
    if (_lastDonationDate == null) return true;

    final lastDate = DateTime.parse(_lastDonationDate!);
    final difference = DateTime.now().difference(lastDate).inDays;

    return difference >= 90; // Can donate every 90 days
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.person, size: 60, color: Color(0xFF2196F3)),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _currentUser?['name'] ?? 'User',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _currentUser?['email'] ?? '',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Blood Type: ${_currentUser?['bloodType'] ?? 'N/A'}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2196F3)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.bloodtype,
                          label: 'Total Donations',
                          value: '$_donationCount',
                          color: const Color(0xFFEF5350),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatCard(
                          icon: Icons.calendar_today,
                          label: 'Last Donation',
                          value: _getDaysSinceLastDonation(),
                          color: const Color(0xFF9C27B0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Donation Eligibility
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _canDonateAgain() ? Colors.green[50] : Colors.orange[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _canDonateAgain() ? Colors.green : Colors.orange,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _canDonateAgain() ? Icons.check_circle : Icons.schedule,
                          color: _canDonateAgain() ? Colors.green : Colors.orange,
                          size: 40,
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _canDonateAgain() ? 'Eligible to Donate' : 'Not Eligible Yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _canDonateAgain() ? Colors.green : Colors.orange,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _canDonateAgain()
                                    ? 'You can donate blood now!'
                                    : 'Wait 90 days between donations',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _canDonateAgain() ? Colors.green[700] : Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Donation History
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Donation History',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 15),

                  _bloodDonations.isEmpty
                      ? Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.assignment_outlined, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 15),
                        Text(
                          'No donation history yet',
                          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Start saving lives by donating blood!',
                          style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _bloodDonations.length,
                    itemBuilder: (context, index) {
                      final donation = _bloodDonations[index];
                      return _buildDonationHistoryCard(donation);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationHistoryCard(Map<String, dynamic> donation) {
    final date = DateTime.parse(donation['donationDate']);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEF5350).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.bloodtype, color: Color(0xFFEF5350), size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donation['hospitalName'],
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        donation['location'],
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text(
                      DateFormat('dd MMM yyyy').format(date),
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}