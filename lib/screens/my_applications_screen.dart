import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  Future<void> updateStatus(String docId, String status) async {
    await FirebaseFirestore.instance
        .collection("applications")
        .doc(docId)
        .update({"status": status});

    await FirebaseFirestore.instance.collection("logs").add({
      "action": "Başvuru durumu güncellendi",
      "description": "Başvuru durumu $status olarak güncellendi.",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFEEF5),
        appBar: AppBar(
          title: const Text("Başvurular"),
          backgroundColor: Colors.pinkAccent,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Yaptıklarım"),
              Tab(text: "Gelenler"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("applications")
                  .where("applicantId", isEqualTo: user?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final apps = snapshot.data!.docs;

                if (apps.isEmpty) {
                  return const Center(child: Text("Henüz başvurunuz yok"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: apps.length,
                  itemBuilder: (context, index) {
                    final app = apps[index].data() as Map<String, dynamic>;

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.pets, color: Colors.pinkAccent),
                        title: Text(app["petName"] ?? "İlan"),
                        subtitle: Text(app["message"] ?? ""),
                        trailing: Text(
                          app["status"] ?? "Beklemede",
                          style: const TextStyle(
                            color: Colors.pinkAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("applications")
                  .where("petOwnerId", isEqualTo: user?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final apps = snapshot.data!.docs;

                if (apps.isEmpty) {
                  return const Center(
                    child: Text("İlanlarınıza gelen başvuru yok"),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: apps.length,
                  itemBuilder: (context, index) {
                    final app = apps[index].data() as Map<String, dynamic>;
                    final docId = apps[index].id;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              app["petName"] ?? "İlan",
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text("Başvuran: ${app["applicantEmail"] ?? ""}"),
                            Text("Mesaj: ${app["message"] ?? ""}"),
                            Text("Durum: ${app["status"] ?? "Beklemede"}"),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        updateStatus(docId, "Onaylandı"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text("Onayla"),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        updateStatus(docId, "Reddedildi"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text("Reddet"),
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
          ],
        ),
      ),
    );
  }
}