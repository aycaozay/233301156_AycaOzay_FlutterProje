import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'message_screen.dart';

class PetDetailScreen extends StatelessWidget {
  final Map<String, dynamic> pet;
  final String petId;

  const PetDetailScreen({
    super.key,
    required this.pet,
    required this.petId,
  });

  Future<void> applyForPet(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (pet["ownerId"] == user.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Kendi ilanınıza başvuru yapamazsınız"),
        ),
      );
      return;
    }

    if (pet["status"] == "Sahiplendirildi") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Bu ilan sahiplendirilmiştir"),
        ),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("applications").add({
      "petId": petId,
      "petName": pet["name"] ?? "",
      "petOwnerId": pet["ownerId"] ?? "",
      "applicantId": user.uid,
      "applicantEmail": user.email,
      "status": "Beklemede",
      "message": "Bu hayvanı sahiplenmek istiyorum.",
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Başvuru oluşturuldu")),
    );
  }

  Future<void> addFavorite(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("favorites")
        .doc(petId)
        .set({
      "petId": petId,
      "name": pet["name"],
      "imageUrl": pet["imageUrl"],
      "category": pet["category"],
      "city": pet["city"],
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Favorilere eklendi ❤️"),
      ),
    );
  }

  void openMessages(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MessageScreen(
          petId: petId,
          petName: pet["name"] ?? "İlan",
          ownerId: pet["ownerId"] ?? "",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isOwner = pet["ownerId"] == user?.uid;
    final isAdopted = pet["status"] == "Sahiplendirildi";

    return Scaffold(
      backgroundColor: const Color(0xFFFFEEF5),
      appBar: AppBar(
        title: Text(pet["name"] ?? "İlan Detayı"),
        backgroundColor: Colors.pinkAccent,
        actions: [
          IconButton(
            onPressed: () => addFavorite(context),
            icon: const Icon(Icons.favorite),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if ((pet["imageUrl"] ?? "").toString().isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                pet["imageUrl"],
                height: 260,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  pet["name"] ?? "İsimsiz",
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isAdopted
                      ? Colors.green
                      : Colors.pinkAccent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  pet["status"] ?? "Aktif",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text("Kategori: ${pet["category"] ?? ""}"),
          Text("Irk: ${pet["breed"] ?? ""}"),
          Text("Yaş: ${pet["age"] ?? ""}"),
          Text("Cinsiyet: ${pet["gender"] ?? ""}"),
          Text(
            "Konum: ${pet["city"] ?? ""} / ${pet["district"] ?? ""}",
          ),
          const SizedBox(height: 18),
          Text(
            pet["description"] ?? "",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person,
                  color: Colors.pinkAccent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "İlan Sahibi: ${pet["ownerEmail"] ?? "Bilinmiyor"}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (isOwner)
            const Text(
              "Bu ilan size ait olduğu için başvuru yapamazsınız.",
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            )
          else if (isAdopted)
            const Text(
              "Bu ilan sahiplendirilmiştir.",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            )
          else ...[
            ElevatedButton.icon(
              onPressed: () => applyForPet(context),
              icon: const Icon(Icons.favorite),
              label: const Text("Sahiplenmek İçin Başvur"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => openMessages(context),
              icon: const Icon(Icons.message),
              label: const Text("İlan Sahibiyle Mesajlaş"),
            ),
          ],
        ],
      ),
    );
  }
}