import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'services.dart';
import 'models.dart';
import 'widgets.dart';
import 'detail.dart';
import 'auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  final ApiService api = ApiService();
  final AuthService auth = AuthService();
  final FirestoreService firestore = FirestoreService();

  List<ArticleModel> articles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadArticles();
  }

  void loadArticles() async {
    articles = await api.getArticles();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          buildHome(),
          buildFavorite(),
          buildNotification(),
          buildProfile(),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorite",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Notification",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  // ================= HOME =================

  Widget buildHome() {
    if (loading) return const LoadingWidget();

    return ListView(
      children: [
        const SizedBox(height: 10),

        if (articles.isNotEmpty)
          HeadlineBanner(
            article: articles[0],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DetailScreen(article: articles[0]),
                ),
              );
            },
          ),

        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            "Latest News",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        ...articles.map(
          (e) => NewsCard(
            article: e,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DetailScreen(article: e),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= FAVORITE =================

  Widget buildFavorite() {
    final user = auth.currentUser;

    if (user == null) {
      return const Center(
        child: Text("User tidak ditemukan"),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: firestore.getFavorites(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading favorites'));
        }
        if (!snapshot.hasData) {
          return const LoadingWidget();
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(
            child: Text("Belum ada favorite"),
          );
        }

        return ListView(
          children: docs.map((doc) {
            final data =
                doc.data() as Map<String, dynamic>;

            return FavoriteCard(
              title: data['title'],
              imageUrl: data['imageUrl'],
              publisher: data['publisher'],
            );
          }).toList(),
        );
      },
    );
  }

  // ================= NOTIFICATION =================

  Widget buildNotification() {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore.getNotifications(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LoadingWidget();
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(
            child: Text("Tidak ada notifikasi"),
          );
        }

        return ListView(
          children: docs.map((doc) {
            final data =
                doc.data() as Map<String, dynamic>;

            return NotificationTile(
              title: data['title'],
              message: data['message'],
              date: data['createdAt']
                  .toString()
                  .substring(0, 10),
            );
          }).toList(),
        );
      },
    );
  }

  // ================= PROFILE =================

  Widget buildProfile() {
    final user = auth.currentUser;

    if (user == null) {
      return const Center(
        child: Text("Tidak ada user login"),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LoadingWidget();
        }

        final data =
            snapshot.data!.data() as Map<String, dynamic>;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),

              const CircleAvatar(
                radius: 40,
                child: Icon(Icons.person, size: 40),
              ),

              const SizedBox(height: 10),

              Text(
                data['name'] ?? '',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(data['email'] ?? ''),
              Text("@${data['instagram'] ?? ''}"),

              const SizedBox(height: 20),

              ProfileInfoTile(
                icon: Icons.email,
                label: "Email",
                value: data['email'] ?? '',
              ),

              ProfileInfoTile(
                icon: Icons.person,
                label: "Name",
                value: data['name'] ?? '',
              ),

              ProfileInfoTile(
                icon: Icons.camera,
                label: "Instagram",
                value: data['instagram'] ?? '',
              ),

              const Spacer(),

              PrimaryButton(
                title: "Logout",
                onPressed: () async {
                  await auth.logout();

                  if (!context.mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const RegisterScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}