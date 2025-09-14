// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateWaterRefillingStationPage extends StatefulWidget {
  const CreateWaterRefillingStationPage({super.key});

  @override
  State<CreateWaterRefillingStationPage> createState() =>
      _CreateWaterRefillingStationPageState();
}

class _CreateWaterRefillingStationPageState
    extends State<CreateWaterRefillingStationPage> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  // form fields
  String? name, address, ownerName, ownerContact, theme;
  File? stationImage;

  Future<void> _pickStationImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => stationImage = File(pickedFile.path));
    }
  }

  Future<void> _createStation() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    EasyLoading.show(status: "Creating station...");
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    // 1. Upload station profile image
    String? stationImageUrl;
    if (stationImage != null) {
      final fileName = "station_${DateTime.now().millisecondsSinceEpoch}.jpg";
      await supabase.storage
          .from('station_profiles')
          .upload(
            fileName,
            stationImage!,
            fileOptions: const FileOptions(upsert: true),
          );
      stationImageUrl = supabase.storage
          .from('station_profiles')
          .getPublicUrl(fileName);
    }

    // 2. Insert station
    await supabase.from('water_stations').insert({
      'owner_id': userId,
      'name': name,
      'address': address,
      'owner_name': ownerName,
      'owner_contact': ownerContact,
      'profile_image': stationImageUrl,
      'theme': theme,
    });

    EasyLoading.dismiss();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Station created successfully")),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(title: const Text("Create Water Station")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Station Image
              GestureDetector(
                onTap: _pickStationImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[800],
                  backgroundImage: stationImage != null
                      ? FileImage(stationImage!)
                      : null,
                  child: stationImage == null
                      ? const Icon(
                          Icons.camera_alt,
                          color: Colors.white70,
                          size: 40,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildField("Station Name", (val) => name = val),
              _buildField("Station Address", (val) => address = val),
              _buildField("Owner Name", (val) => ownerName = val),
              _buildField(
                "Owner Contact",
                (val) => ownerContact = val,
                keyboardType: TextInputType.phone,
              ),
              _buildField("Theme (e.g. Blue/Green)", (val) => theme = val),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _createStation,
                child: const Text("Create"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    Function(String) onSaved, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
        ),
        keyboardType: keyboardType,
        validator: (val) =>
            (val == null || val.isEmpty) ? "Required field" : null,
        onSaved: (val) => onSaved(val!),
      ),
    );
  }
}
