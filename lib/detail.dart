import 'package:flutter/material.dart';

import 'models.dart';
import 'services.dart';
import 'widgets.dart';

class DetailScreen extends StatefulWidget {
  final ArticleModel article;

  const DetailScreen({
    super.key,
    required this.article,
  });

  @override
  State<DetailScreen> createState() =>
      _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final FirestoreService firestore =
      FirestoreService();

  final AuthService auth = AuthService();

  bool isFav = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    checkFavorite();
  }

  void checkFavorite() async {
    final user = auth.currentUser;

    if (user == null) return;

    isFav = await firestore.isFavorite(
      widget.article.id,
      user.uid,
    );

    setState(() => loading = false);
  }

  void toggleFavorite() async {
    final user = auth.currentUser;

    if (user == null) return;

    if (isFav) {
      final docId = await firestore.getFavoriteDocId(
        widget.article.id,
        user.uid,
      );

      if (docId != null) {
        await firestore.removeFavorite(docId);
      }
    } else {
      await firestore.saveFavorite(
        articleId: widget.article.id,
        title: widget.article.title,
        imageUrl: widget.article.imageUrl,
        publisher: widget.article.newsSite,
        userId: user.uid,
      );
    }

    setState(() {
      isFav = !isFav;
    });
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                article.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            actions: [
              loading
                  ? const SizedBox()
                  : IconButton(
                      onPressed: toggleFavorite,
                      icon: Icon(
                        isFav
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFav
                            ? Colors.red
                            : Colors.white,
                      ),
                    ),
            ],
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Source: ${article.newsSite}",
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Summary",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      article.summary.isEmpty
                          ? "No summary available"
                          : article.summary,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 30),

                    PrimaryButton(
                      title: "Open Full Article",
                      onPressed: () {
                        // bisa ditambahkan url launcher nanti
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Feature coming soon",
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}