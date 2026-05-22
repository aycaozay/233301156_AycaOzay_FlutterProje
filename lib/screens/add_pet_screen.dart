import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final nameController = TextEditingController();
  final breedController = TextEditingController();
  final ageController = TextEditingController();
  final cityController = TextEditingController();
  final districtController = TextEditingController();
  final descriptionController = TextEditingController();

  String category = "Kedi";
  String gender = "Dişi";

  File? selectedImage;
  Uint8List? webImage;

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    if (kIsWeb) {
      webImage = await picked.readAsBytes();
    } else {
      selectedImage = File(picked.path);
    }

    setState(() {});
  }

  Future<String> uploadImage() async {
    final fileName =
        DateTime.now().millisecondsSinceEpoch.toString();

    final ref = FirebaseStorage.instance
        .ref()
        .child("pet_images")
        .child(fileName);

    if (kIsWeb && webImage != null) {
      await ref.putData(webImage!);
    } else if (selectedImage != null) {
      await ref.putFile(selectedImage!);
    }

    return await ref.getDownloadURL();
  }

  Future<void> addPet() async {
    final user = FirebaseAuth.instance.currentUser;

    String imageUrl = "";

    if (selectedImage != null || webImage != null) {
      imageUrl = await uploadImage();
    }

    await FirebaseFirestore.instance.collection("pets").add({
      "name": nameController.text.trim(),
      "category": category,
      "breed": breedController.text.trim(),
      "age": ageController.text.trim(),
      "city": cityController.text.trim(),
      "district": districtController.text.trim(),
      "gender": gender,
      "description": descriptionController.text.trim(),
      "imageUrl": imageUrl,
      "ownerId": user?.uid,
      "ownerEmail": user?.email,
      "status": "Aktif",
      "createdAt": FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance.collection("logs").add({
      "userId": user?.uid,
      "userEmail": user?.email,
      "action": "İlan eklendi",
      "description":
          "${nameController.text.trim()} isimli ilan oluşturuldu.",
      "createdAt": FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("İlan başarıyla eklendi"),
      ),
    );

    Navigator.pop(context);
  }

  Widget inputField(
    String label,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEEF5),
      appBar: AppBar(
        title: const Text("İlan Ekle"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          GestureDetector(
            onTap: pickImage,
            child: Container(
              height: 190,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: (selectedImage != null || webImage != null)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: kIsWeb
                          ? Image.memory(
                              webImage!,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              selectedImage!,
                              fit: BoxFit.cover,
                            ),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          size: 50,
                          color: Colors.pinkAccent,
                        ),
                        SizedBox(height: 10),
                        Text("Fotoğraf Seç"),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 18),

          inputField("Hayvan Adı", nameController),

          DropdownButtonFormField<String>(
            value: category,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            items: [
              "Kedi",
              "Köpek",
              "Kuş",
              "Tavşan",
              "Hamster",
              "Diğer",
            ]
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                category = value!;
              });
            },
          ),

          const SizedBox(height: 14),

          inputField("Irk", breedController),
          inputField("Yaş", ageController),

          DropdownButtonFormField<String>(
            value: gender,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            items: ["Dişi", "Erkek"]
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                gender = value!;
              });
            },
          ),

          const SizedBox(height: 14),

          inputField("Şehir", cityController),
          inputField("İlçe", districtController),
          inputField("Açıklama", descriptionController),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: addPet,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text("İlanı Paylaş"),
            ),
          ),
        ],
      ),
    );
  }
}