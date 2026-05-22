import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyPetsScreen extends StatelessWidget {
  const MyPetsScreen({super.key});

  Future<void> deletePet(String docId) async {
    await FirebaseFirestore.instance.collection("pets").doc(docId).delete();

    await FirebaseFirestore.instance.collection("logs").add({
      "action": "İlan silindi",
      "description": "Kullanıcı kendi ilanını sildi.",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePetStatus(String docId, String status) async {
    await FirebaseFirestore.instance.collection("pets").doc(docId).update({
      "status": status,
    });

    await FirebaseFirestore.instance.collection("logs").add({
      "action": "İlan durumu güncellendi",
      "description": "İlan durumu $status olarak güncellendi.",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  void showEditDialog(
    BuildContext context,
    String docId,
    Map<String, dynamic> pet,
  ) {
    final nameController = TextEditingController(text: pet["name"]);
    final breedController = TextEditingController(text: pet["breed"]);
    final ageController = TextEditingController(text: pet["age"]);
    final cityController = TextEditingController(text: pet["city"]);
    final districtController = TextEditingController(text: pet["district"]);
    final descriptionController =
        TextEditingController(text: pet["description"]);
    final imageController = TextEditingController(text: pet["imageUrl"]);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("İlanı Düzenle"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Ad")),
                TextField(controller: breedController, decoration: const InputDecoration(labelText: "Irk")),
                TextField(controller: ageController, decoration: const InputDecoration(labelText: "Yaş")),
                TextField(controller: cityController, decoration: const InputDecoration(labelText: "Şehir")),
                TextField(controller: districtController, decoration: const InputDecoration(labelText: "İlçe")),
                TextField(controller: descriptionController, decoration: const InputDecoration(labelText: "Açıklama")),
                TextField(controller: imageController, decoration: const InputDecoration(labelText: "Fotoğraf URL")),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection("pets").doc(docId).update({
                  "name": nameController.text.trim(),
                  "breed": breedController.text.trim(),
                  "age": ageController.text.trim(),
                  "city": cityController.text.trim(),
                  "district": districtController.text.trim(),
                  "description": descriptionController.text.trim(),
                  "imageUrl": imageController.text.trim(),
                });

                await FirebaseFirestore.instance.collection("logs").add({
                  "action": "İlan düzenlendi",
                  "description": "Kullanıcı ilan bilgilerini güncelledi.",
                  "createdAt": FieldValue.serverTimestamp(),
                });

                if (!context.mounted) return;
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text("Kaydet"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFEEF5),
      appBar: AppBar(
        title: const Text("İlanlarım"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pets")
            .where("ownerId", isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pets = snapshot.data!.docs;

          if (pets.isEmpty) {
            return const Center(child: Text("Henüz ilanınız yok"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index].data() as Map<String, dynamic>;
              final docId = pets[index].id;
              final status = pet["status"] ?? "Aktif";

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.pets, color: Colors.pinkAccent),
                        title: Text(pet["name"] ?? "İlan"),
                        subtitle: Text(
                          "${pet["category"] ?? ""} • ${pet["city"] ?? ""} / ${pet["district"] ?? ""}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => showEditDialog(context, docId, pet),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => deletePet(docId),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Durum: $status",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => updatePetStatus(docId, "Aktif"),
                              child: const Text("Aktif"),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => updatePetStatus(docId, "Sahiplendirildi"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pinkAccent,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text("Sahiplendirildi"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}