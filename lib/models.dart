class ArticleModel {
  final int id;
  final String title;
  final String imageUrl;
  final String summary;
  final String newsSite;
  final String publishedAt;
  final String url;

  ArticleModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.summary,
    required this.newsSite,
    required this.publishedAt,
    required this.url,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      imageUrl: json['image_url'] ?? '',
      summary: json['summary'] ?? '',
      newsSite: json['news_site'] ?? '',
      publishedAt: json['published_at'] ?? '',
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'image_url': imageUrl,
      'summary': summary,
      'news_site': newsSite,
      'published_at': publishedAt,
      'url': url,
    };
  }
}

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String instagram;
  final String photoUrl;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.instagram,
    required this.photoUrl,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      instagram: map['instagram'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'instagram': instagram,
      'photoUrl': photoUrl,
    };
  }
}

class FavoriteModel {
  final String documentId;
  final int articleId;
  final String title;
  final String imageUrl;
  final String publisher;
  final String userId;

  FavoriteModel({
    required this.documentId,
    required this.articleId,
    required this.title,
    required this.imageUrl,
    required this.publisher,
    required this.userId,
  });

  factory FavoriteModel.fromMap(
    String documentId,
    Map<String, dynamic> map,
  ) {
    return FavoriteModel(
      documentId: documentId,
      articleId: map['articleId'] ?? 0,
      title: map['title'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      publisher: map['publisher'] ?? '',
      userId: map['userId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'articleId': articleId,
      'title': title,
      'imageUrl': imageUrl,
      'publisher': publisher,
      'userId': userId,
    };
  }
}

class NotificationModel {
  final String title;
  final String message;
  final DateTime createdAt;

  NotificationModel({
    required this.title,
    required this.message,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}