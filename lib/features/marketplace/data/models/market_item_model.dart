class MarketItemModel {
  final String id;
  final String title;
  final String imageUrl;
  final int price;
  final String description;

  const MarketItemModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.description,
  });

  // Mock data uchun (Real loyihada Firestoredan keladi)
  static List<MarketItemModel> get dummyItems => [
    const MarketItemModel(id: '1', title: 'Notebook', imageUrl: 'assets/images/notebook.png', price: 500, description: 'Branded notebook'),
    const MarketItemModel(id: '2', title: '5% Discount', imageUrl: 'assets/images/discount.png', price: 1000, description: 'Discount for next month'),
    const MarketItemModel(id: '3', title: 'Skip Pass', imageUrl: 'assets/images/ticket.png', price: 300, description: 'Extra day off'),
  ];
}