// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddDriverPage extends StatefulWidget {
  final String stationId;
  const AddDriverPage({super.key, required this.stationId});

  @override
  State<AddDriverPage> createState() => _AddDriverPageState();
}

class _AddDriverPageState extends State<AddDriverPage> {
  final supabase = Supabase.instance.client;
  final nameCtrl = TextEditingController();
  final contactCtrl = TextEditingController();

  File? pickedImage;
  bool loading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => pickedImage = File(pickedFile.path));
    }
  }

  Future<void> _saveDriver() async {
    if (nameCtrl.text.isEmpty || contactCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill all fields")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      String? imageUrl;

      // 🔹 Upload profile image if selected
      if (pickedImage != null) {
        final fileName = "driver_${DateTime.now().millisecondsSinceEpoch}.jpg";

        await supabase.storage
            .from('rider-avatars')
            .upload(
              fileName,
              pickedImage!,
              fileOptions: const FileOptions(upsert: true),
            );

        imageUrl = supabase.storage
            .from('rider-avatars')
            .getPublicUrl(fileName);
      }

      // 🔹 Insert into DB
      await supabase.from('station_riders').insert({
        'station_id': widget.stationId,
        'name': nameCtrl.text,
        'contact': contactCtrl.text,
        'profile_image': imageUrl,
      });

      Navigator.pop(context, true); // ✅ Return true so dashboard refreshes
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to add driver: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Driver")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔹 Profile Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Colors.grey[300],
                backgroundImage: pickedImage != null
                    ? FileImage(pickedImage!)
                    : null,
                child: pickedImage == null
                    ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey)
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Driver Name"),
            ),
            TextField(
              controller: contactCtrl,
              decoration: const InputDecoration(labelText: "Contact Number"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),

            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _saveDriver,
                    child: const Text("Save Driver"),
                  ),
          ],
        ),
      ),
    );
  }
}
