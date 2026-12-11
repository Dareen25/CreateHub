
class ChatbotProduct {
  final String id;
  final String nameEn;
  final String nameAr;
  final String categoryId;
  final String description;
  final double price;
  final double rating;
  final int stock;
  final String imageUrl;

  ChatbotProduct({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.categoryId,
    required this.description,
    required this.price,
    required this.rating,
    required this.stock,
    required this.imageUrl,
  });

  // Check product availability.
  bool get inStock => stock > 0;

  // Convert Firestore data to a product.
  factory ChatbotProduct.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    // Remove extra spaces from field names.
    data = data.map(
      (key, value) => MapEntry(key.trim(), value),
    );

    final name = data['name'];
    final images = data['imageUrl'];
    final desc = data['description'];

    String imageUrl = '';
    String description = '';

    // Handle image stored as String or List.
    if (images is String) {
      imageUrl = images.trim();
    } else if (images is List && images.isNotEmpty) {
      imageUrl = images.first.toString().trim();
    }

    // Handle description stored as String or Map.
    if (desc is String) {
      description = desc.trim();
    } else if (desc is Map) {
      description = '${desc['en'] ?? ''} ${desc['ar'] ?? ''}'.trim();
    }

    return ChatbotProduct(
      id: id,
      nameEn: name is Map ? (name['en'] ?? '').toString() : (name ?? '').toString(),
      nameAr: name is Map ? (name['ar'] ?? '').toString() : '',
      categoryId: (data['categoryId'] ?? '').toString().trim(),
      description: description,
      price: (data['price'] ?? 0).toDouble(),
      rating: (data['ratingAvg'] ?? 0).toDouble(),
      stock: (data['stock'] ?? 0).toInt(),
      imageUrl: imageUrl,
    );
  }

  //convert artwork data to the same model because artworks have different fields
  factory ChatbotProduct.fromArtwork(
    String id,
    Map<String, dynamic> data,
  ) {
    data = data.map(
      (key, value) => MapEntry(key.trim(), value),
    );

    return ChatbotProduct(
      id: 'artwork:$id',
      nameEn: (data['titleEn'] ?? '').toString().trim(),
      nameAr: (data['titleAr'] ?? '').toString().trim(),
      categoryId: (data['type'] ?? '').toString().trim(),
      description: (data['description'] ?? '').toString().trim(),
      price: (data['price'] ?? 0).toDouble(),
      rating: 0,

      //artworks don't have a stock field, so we treat active artworks as available
      stock: 1,
      imageUrl: (data['imageUrl'] ?? '').toString().trim(),
    );
  }
}
