import 'package:flutter/material.dart';
import '../../data/doctor_model.dart';
import 'package:onboarding/features/doctors/data/doctor_api_service.dart'; 
import 'doctor_details_screen.dart';

class DoctorListScreen extends StatefulWidget {
  final String? category;
  const DoctorListScreen({super.key, this.category});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final DoctorApiService _apiService = DoctorApiService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.category ?? "Select a Doctor", 
          style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        // SEARCH BAR IN APPBAR BOTTOM
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: "Search doctor by name...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<DoctorModel>>(
        future: _apiService.fetchDoctors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No doctors found."));

          // --- MASTER FILTER LOGIC ---
          final filteredDoctors = snapshot.data!.where((doc) {
            // 1. Filter by category (if provided)
            bool matchesCategory = widget.category == null || doc.specialty == widget.category;
            // 2. Filter by search query (name)
            bool matchesSearch = doc.name.toLowerCase().contains(_searchQuery);
            
            return matchesCategory && matchesSearch;
          }).toList();

          if (filteredDoctors.isEmpty) {
            return const Center(child: Text("No matches found. Try a different name."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredDoctors.length,
            itemBuilder: (context, index) {
              final doctor = filteredDoctors[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(doctor.imageUrl),
                    onBackgroundImageError: (_, __) => const Icon(Icons.person),
                  ),
                  title: Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(doctor.specialty),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DoctorDetailsScreen(doctor: doctor)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}