import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ApiService {
  static const String baseUrl =
      'https://api.spaceflightnewsapi.net/v4/articles/?limit=20';

  Future<List<ArticleModel>> getArticles() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        List results = jsonData['results'];

        return results
            .map((e) => ArticleModel.fromJson(e))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = credential.user;

      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'instagram': '',
          'photoUrl': '',
        });
      }

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email,
      );

      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

class FirestoreService {
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  Future<void> saveFavorite({
    required int articleId,
    required String title,
    required String imageUrl,
    required String publisher,
    required String userId,
  }) async {
    await firestore.collection('favorites').add({
      'articleId': articleId,
      'title': title,
      'imageUrl': imageUrl,
      'publisher': publisher,
      'userId': userId,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeFavorite(
    String documentId,
  ) async {
    await firestore
        .collection('favorites')
        .doc(documentId)
        .delete();
  }

  Stream<QuerySnapshot> getFavorites(
    String userId,
  ) {
    return firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Future<bool> isFavorite(
    int articleId,
    String userId,
  ) async {
    final snapshot = await firestore
        .collection('favorites')
        .where('articleId', isEqualTo: articleId)
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  Future<String?> getFavoriteDocId(
    int articleId,
    String userId,
  ) async {
    final snapshot = await firestore
        .collection('favorites')
        .where('articleId', isEqualTo: articleId)
        .where('userId', isEqualTo: userId)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.id;
    }

    return null;
  }

  Future<UserModel?> getCurrentUser(
    String uid,
  ) async {
    try {
      final doc =
          await firestore.collection('users').doc(uid).get();

      if (!doc.exists) return null;

      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateInstagram({
    required String uid,
    required String instagram,
  }) async {
    await firestore.collection('users').doc(uid).update({
      'instagram': instagram,
    });
  }

  Future<void> addNotification({
    required String title,
    required String message,
  }) async {
    await firestore.collection('notifications').add({
      'title': title,
      'message': message,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<QuerySnapshot> getNotifications() {
    return firestore
        .collection('notifications')
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots();
  }
}

class SessionService {
  static const String loginKey = 'is_login';

  Future<void> saveLogin() async {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(loginKey, true);
  }

  Future<void> clearLogin() async {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(loginKey);
  }

  Future<bool> isLoggedIn() async {
    SharedPreferences prefs =
        await SharedPreferences.getInstance();

    return prefs.getBool(loginKey) ?? false;
  }
}