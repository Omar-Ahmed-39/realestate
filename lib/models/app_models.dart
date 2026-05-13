class UserProfile {
  final String id;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;

  UserProfile({required this.id, this.fullName, this.phone, this.avatarUrl});

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class PostImage {
  final String id;
  final String postId;
  final String imageUrl;
  final int sortOrder;
  final bool isMain;

  PostImage({
    required this.id,
    required this.postId,
    required this.imageUrl,
    required this.sortOrder,
    required this.isMain,
  });

  factory PostImage.fromJson(Map<String, dynamic> json) {
    return PostImage(
      id: json['id'] as String,
      postId: json['post_id'] as String,
      imageUrl: json['image_url'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isMain: json['is_main'] as bool? ?? false,
    );
  }
}

class Post {
  final String id;
  final String userId;
  final String title;
  final String description;
  final double price;
  final String city;
  final String? district;
  final String propertyType;
  final String purpose;
  final double? area;
  final bool isPublished;
  final DateTime createdAt;
  final UserProfile? owner;
  final List<PostImage> images;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.price,
    required this.city,
    this.district,
    required this.propertyType,
    required this.purpose,
    this.area,
    required this.isPublished,
    required this.createdAt,
    this.owner,
    this.images = const [],
  });

  String get mainImageUrl {
    if (images.isEmpty) return '';
    final main = images.where((image) => image.isMain).toList();
    return main.isNotEmpty ? main.first.imageUrl : images.first.imageUrl;
  }

  String get typeArabic {
    switch (propertyType) {
      case 'apartment':
        return 'شقة';
      case 'villa':
        return 'فيلا';
      case 'land':
        return 'أرض';
      case 'office':
        return 'مكتب';
      case 'shop':
        return 'محل';
      default:
        return propertyType;
    }
  }

  String get purposeArabic => purpose == 'sale' ? 'للبيع' : 'للإيجار';

  factory Post.fromJson(Map<String, dynamic> json) {
    final profileJson = json['profiles'];
    final rawImages = json['post_images'];

    return Post(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: double.parse(json['price'].toString()),
      city: json['city'] as String,
      district: json['district'] as String?,
      propertyType: json['property_type'] as String,
      purpose: json['purpose'] as String,
      area: json['area'] == null ? null : double.parse(json['area'].toString()),
      isPublished: json['is_published'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      owner: profileJson is Map<String, dynamic>
          ? UserProfile.fromJson({'id': json['user_id'], ...profileJson})
          : null,
      images: rawImages is List
          ? rawImages
              .map((item) => PostImage.fromJson(item as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}

class PostComment {
  final String id;
  final String postId;
  final String userId;
  final String content;
  final DateTime createdAt;
  final UserProfile? user;

  PostComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.user,
  });

  factory PostComment.fromJson(Map<String, dynamic> json) {
    final profileJson = json['profiles'];

    return PostComment(
      id: json['id'] as String,
      postId: json['post_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      user: profileJson is Map<String, dynamic>
          ? UserProfile.fromJson({'id': json['user_id'], ...profileJson})
          : null,
    );
  }
}
