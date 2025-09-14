// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:aqua_fill/create_water_refilling_station_page.dart';
import 'package:aqua_fill/dashboard_station_page.dart'; // ✅ Dashboard with stationId
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String? userName;
  String? profileImage;
  bool _isUploading = false;
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> stations = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadStations();
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    final file = File(pickedFile.path);
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (userId == null) return;

    final fileName = "$userId.jpg";

    try {
      setState(() => _isUploading = true);
      EasyLoading.show(status: "Uploading...");

      await supabase.storage
          .from('avatars')
          .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

      final imageUrl = supabase.storage.from('avatars').getPublicUrl(fileName);

      await supabase
          .from('users')
          .update({'profile_image': imageUrl})
          .eq('id', userId);

      await prefs.setString('user_image', imageUrl);

      setState(() {
        profileImage = imageUrl;
      });

      EasyLoading.dismiss();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ Profile updated")));
    } catch (e) {
      EasyLoading.dismiss();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Upload failed: $e")));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('user_name') ?? "Guest User";
      profileImage = prefs.getString('user_image');
    });
  }

  Future<void> _loadStations() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (userId == null) return;

    final data = await supabase
        .from('water_stations')
        .select()
        .eq('owner_id', userId);

    setState(() {
      stations = List<Map<String, dynamic>>.from(data);
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("My Account"),
        elevation: 0,
      ),
      body: userName == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 30),

                // Avatar + Edit
                Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.grey[800],
                      backgroundImage: profileImage != null
                          ? NetworkImage(profileImage!)
                          : null,
                      child: profileImage == null
                          ? const Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.white70,
                            )
                          : null,
                    ),
                    if (_isUploading)
                      const CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.black54,
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickAndUploadImage,
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(
                            Icons.edit,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Username
                Text(
                  userName!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Options + Stations
                Expanded(
                  child: ListView(
                    children: [
                      // Create new station
                      ListTile(
                        leading: const Icon(
                          Icons.store,
                          color: Colors.lightBlueAccent,
                        ),
                        title: const Text(
                          "Create Water Station",
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreateWaterRefillingStationPage(),
                            ),
                          );
                          _loadStations(); // refresh list
                        },
                      ),

                      const Divider(color: Colors.grey),

                      // Stations list
                      ...stations.map((station) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: station['profile_image'] != null
                                ? NetworkImage(station['profile_image'])
                                : null,
                            backgroundColor: Colors.grey[700],
                            child: station['profile_image'] == null
                                ? const Icon(Icons.store, color: Colors.white70)
                                : null,
                          ),
                          title: Text(
                            station['name'],
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            station['address'],
                            style: const TextStyle(color: Colors.grey),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DashboardStationPage(
                                  stationId: station['id'], // ✅ pass only ID
                                ),
                              ),
                            );
                          },
                        );
                      }),

                      if (stations.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            "No stations yet. Create one!",
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      const Divider(color: Colors.grey),

                      // Logout
                      ListTile(
                        leading: const Icon(
                          Icons.logout,
                          color: Colors.redAccent,
                        ),
                        title: const Text(
                          "Logout",
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: _logout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
