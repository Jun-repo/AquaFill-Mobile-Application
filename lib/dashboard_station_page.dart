// ignore_for_file: use_build_context_synchronously

import 'package:aqua_fill/add_driver_page.dart';
import 'package:aqua_fill/add_product_page.dart'; // ✅ create this page
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardStationPage extends StatefulWidget {
  final String stationId; // pass the station ID

  const DashboardStationPage({super.key, required this.stationId});

  @override
  State<DashboardStationPage> createState() => _DashboardStationPageState();
}

class _DashboardStationPageState extends State<DashboardStationPage> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? station;
  List<Map<String, dynamic>> riders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchStationData();
  }

  Future<void> _fetchStationData() async {
    try {
      // 1. Get station profile
      final stationRes = await supabase
          .from('water_stations')
          .select()
          .eq('id', widget.stationId)
          .single();

      // 2. Get riders (drivers)
      final ridersRes = await supabase
          .from('station_riders')
          .select()
          .eq('station_id', widget.stationId);

      setState(() {
        station = stationRes;
        riders = List<Map<String, dynamic>>.from(ridersRes);
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to load station: $e")));
    }
  }

  void _showRiderProfile(Map<String, dynamic> rider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🔹 Profile Image
              CircleAvatar(
                radius: 35,
                backgroundImage: rider['profile_image'] != null
                    ? NetworkImage(rider['profile_image'])
                    : null,
                backgroundColor: Colors.blue[300],
                child: rider['profile_image'] == null
                    ? const Icon(Icons.person, size: 35, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 16),

              // 🔹 Rider Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rider['name'] ?? "Unknown Rider",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rider['contact'] ?? "No contact",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔹 SMS Button
                  IconButton(
                    icon: const Icon(
                      Icons.message,
                      color: Colors.blue,
                      size: 28,
                    ),
                    onPressed: () async {
                      final contact = rider['contact']?.toString().trim();
                      if (contact != null && contact.isNotEmpty) {
                        final uri = Uri(scheme: 'sms', path: contact);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode
                                .externalApplication, // 👈 opens SMS app
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("✉️ Cannot send a message"),
                            ),
                          );
                        }
                      }
                    },
                  ),

                  // 🔹 Call Button
                  IconButton(
                    icon: const Icon(
                      Icons.phone,
                      color: Colors.green,
                      size: 28,
                    ),
                    onPressed: () async {
                      final contact = rider['contact']?.toString().trim();
                      if (contact != null && contact.isNotEmpty) {
                        final uri = Uri(scheme: 'tel', path: contact);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("📞 Cannot make a call"),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (station == null) {
      return const Scaffold(body: Center(child: Text("Station not found")));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(station!['name'] ?? "Station Dashboard"),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // 🔹 Station Profile
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.blue[200],
                  backgroundImage: station!['profile_image'] != null
                      ? NetworkImage(station!['profile_image'])
                      : null,
                  child: station!['profile_image'] == null
                      ? const Icon(Icons.store, size: 30, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station!['name'] ?? "Unnamed Station",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "📞 ${station!['owner_contact'] ?? 'No contact'}",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 🔹 Riders List
          const Divider(),
          SizedBox(
            height: 120,
            child: riders.isEmpty
                ? const Center(
                    child: Text(
                      "No drivers assigned yet.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: riders.length + 1, // +1 for add button
                    itemBuilder: (context, index) {
                      if (index == riders.length) {
                        // 🔹 Last item = Add Driver button
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddDriverPage(
                                        stationId: widget.stationId,
                                      ),
                                    ),
                                  );

                                  if (result == true) {
                                    _fetchStationData();
                                  }
                                },
                                child: const CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.blue,
                                  child: Icon(Icons.add, color: Colors.white),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Add Driver",
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        );
                      }

                      final rider = riders[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: GestureDetector(
                          onTap: () => _showRiderProfile(rider),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundImage: rider['profile_image'] != null
                                    ? NetworkImage(rider['profile_image'])
                                    : null,
                                backgroundColor: Colors.blue[300],
                                child: rider['profile_image'] == null
                                    ? const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                rider['name'],
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(),

          // 🔹 Bottom Buttons
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddProductPage(stationId: widget.stationId),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_box),
                    label: const Text("Add Products"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
