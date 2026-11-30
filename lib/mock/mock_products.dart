import 'product.dart';
const mockProducts = [
  Product(
    id: 'p1',
    name: 'Felucca Sunset Canvas',
    sellerName: 'Sara Ahmed',
    price: 1450,
    category: ProductCategory.artworks,
    imageUrl: 'https://picsum.photos/seed/p1/300/300',
  ),
  Product(
    id: 'p2',
    name: 'Gouache Paint Set (24)',
    sellerName: 'Nile Studio',
    price: 420,
    category: ProductCategory.artSupplies,
    imageUrl: 'https://picsum.photos/seed/p2/300/300',
  ),
  Product(
    id: 'p3',
    name: 'Boho Macrame Wall Piece',
    sellerName: 'Mariam Crafts',
    price: 340,
    category: ProductCategory.handmade,
    imageUrl: 'https://picsum.photos/seed/p3/300/300',
  ),
  Product(
    id: 'p4',
    name: 'Soldering Iron Kit',
    sellerName: 'Cairo Makers',
    price: 390,
    category: ProductCategory.diyMakers,
    stock: 0, 
  ),
];

//first 3 products are fav to try 
final mockFavorites = [
  mockProducts[0],
  mockProducts[1],
  mockProducts[2],
];