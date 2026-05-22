import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'add_pet_screen.dart';
import 'my_applications_screen.dart';
import 'pet_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();
  String selectedCategory = "Tümü";

  final List<Map<String, String>> categories = [
    {"name": "Tümü", "image": "https://images.unsplash.com/photo-1450778869180-41d0601e046e"},
    {"name": "Kedi", "image": "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba"},
    {"name": "Köpek", "image": "https://images.unsplash.com/photo-1552053831-71594a27632d"},
    {"name": "Kuş", "image": "https://images.unsplash.com/photo-1522926193341-e9ffd686c60f"},
    {"name": "Tavşan", "image": "https://images.unsplash.com/photo-1585110396000-c9ffd4e4b308"},
    {"name": "Hamster", "image": "https://images.unsplash.com/photo-1425082661705-1834bfd09dca"},
    {"name": "Diğer", "image": "https://images.unsplash.com/photo-1517849845537-4d257902454a"},
  ];

  bool matchesFilter(Map<String, dynamic> pet) {
    final search = searchController.text.toLowerCase();
    final category = (pet["category"] ?? "").toString();
    final name = (pet["name"] ?? "").toString().toLowerCase();
    final breed = (pet["breed"] ?? "").toString().toLowerCase();
    final city = (pet["city"] ?? "").toString().toLowerCase();
    final age = (pet["age"] ?? "").toString().toLowerCase();

    return (selectedCategory == "Tümü" || category == selectedCategory) &&
        (search.isEmpty ||
            name.contains(search) ||
            breed.contains(search) ||
            city.contains(search) ||
            age.contains(search));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEEF5),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPetScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      "YuvamOl",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.assignment_rounded, color: Colors.pinkAccent),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MyApplicationsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Irk, şehir, yaş veya isim ara",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 112,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final item = categories[index];
                  final selected = selectedCategory == item["name"];

                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = item["name"]!),
                    child: Container(
                      width: 105,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: selected ? Colors.pinkAccent : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(item["image"]!, fit: BoxFit.cover),
                            Container(color: Colors.black.withOpacity(0.28)),
                            Center(
                              child: Text(
                                item["name"]!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("pets")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final pets = snapshot.data!.docs.where((doc) {
                    final pet = doc.data() as Map<String, dynamic>;
                    return matchesFilter(pet);
                  }).toList();

                  if (pets.isEmpty) {
                    return const Center(child: Text("Uygun ilan bulunamadı"));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: pets.length,
                    itemBuilder: (context, index) {
                      final pet = pets[index].data() as Map<String, dynamic>;
                      final status = pet["status"] ?? "Aktif";
                      final adopted = status == "Sahiplendirildi";

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PetDetailScreen(
                                pet: pet,
                                petId: pets[index].id,
                              ),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 18),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((pet["imageUrl"] ?? "").toString().isNotEmpty)
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                  child: Image.network(
                                    pet["imageUrl"],
                                    height: 190,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            pet["name"] ?? "İsimsiz",
                                            style: const TextStyle(
                                              fontSize: 23,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: adopted ? Colors.green : Colors.pinkAccent,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            status,
                                            style: const TextStyle(color: Colors.white, fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text("${pet["category"] ?? ""} • ${pet["breed"] ?? ""}"),
                                    Text("Yaş: ${pet["age"] ?? ""}"),
                                    Text("Konum: ${pet["city"] ?? ""} / ${pet["district"] ?? ""}"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}