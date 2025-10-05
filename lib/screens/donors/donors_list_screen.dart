import 'package:flutter/material.dart';
import '../../services/database_helper.dart';
import '../../widgets/donor_card.dart';

class DonorsListScreen extends StatefulWidget {
  const DonorsListScreen({Key? key}) : super(key: key);

  @override
  State<DonorsListScreen> createState() => _DonorsListScreenState();
}

class _DonorsListScreenState extends State<DonorsListScreen> {
  List<Map<String, dynamic>> _donors = [];
  String? _selectedBloodType;
  final _searchController = TextEditingController();

  final List<String> _bloodTypes = ['All', 'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    _loadDonors();
  }

  Future<void> _loadDonors() async {
    final donors = await DatabaseHelper.instance.getActiveDonors();

    for (var donor in donors) {
      final lastDate = await DatabaseHelper.instance.getLastDonationDate(donor['id']);
      final count = await DatabaseHelper.instance.getBloodDonationCount(donor['id']);
      donor['lastDonationDate'] = lastDate;
      donor['donationCount'] = count;
    }

    setState(() {
      _donors = donors;
    });
  }

  List<Map<String, dynamic>> get _filteredDonors {
    var filtered = _donors;

    if (_selectedBloodType != null && _selectedBloodType != 'All') {
      filtered = filtered.where((d) => d['bloodType'] == _selectedBloodType).toList();
    }

    if (_searchController.text.isNotEmpty) {
      filtered = filtered.where((d) {
        final name = d['name'].toString().toLowerCase();
        final location = d['location'].toString().toLowerCase();
        final query = _searchController.text.toLowerCase();
        return name.contains(query) || location.contains(query);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Donors'),
        backgroundColor: const Color(0xFFEF5350),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEF5350), Color(0xFFEC407A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search by name or location...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _bloodTypes.length,
                    itemBuilder: (context, index) {
                      final type = _bloodTypes[index];
                      final isSelected = _selectedBloodType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(type),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedBloodType = selected ? type : null;
                            });
                          },
                          selectedColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          labelStyle: TextStyle(
                            color: isSelected ? const Color(0xFFEF5350) : Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredDonors.isEmpty
                ? const Center(
              child: Text('No donors found', style: TextStyle(fontSize: 18, color: Colors.grey)),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredDonors.length,
              itemBuilder: (context, index) {
                final donor = _filteredDonors[index];
                return DonorCard(donor: donor);
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}