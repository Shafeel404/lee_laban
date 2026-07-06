enum SauceType {
  nutella,
  lotus,
  kinder,
  pistachio,
  trio,
  strawberry,
  tender,
  none,
}

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final String description;
  final SauceType sauceType;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.sauceType,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String,
      sauceType: SauceType.values.firstWhere(
        (e) => e.name == (json['sauceType'] as String? ?? 'none'),
        orElse: () => SauceType.none,
      ),
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'sauceType': sauceType.name,
      'imageUrl': imageUrl,
    };
  }

  static List<Product> get allProducts => [
    // New Arrivals
    Product(
      id: 'new_1',
      name: 'Lazy Cat',
      category: 'New Arrival',
      price: 250,
      description: 'Rich cold chocolate fudge biscuit cake, served in slices.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'new_2',
      name: 'Fazea Chocola Cake',
      category: 'New Arrival',
      price: 490,
      description: 'Deluxe chocolate layered cake topped with rich hazelnut drizzle.',
      sauceType: SauceType.nutella,
    ),

    // Salankatia (350/-)
    Product(
      id: 'sal_1',
      name: 'Salankatia Nutella',
      category: 'Salankatia',
      price: 350,
      description: 'Classic Salankatia layered with rich Nutella chocolate.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'sal_2',
      name: 'Salankatia Lotus',
      category: 'Salankatia',
      price: 350,
      description: 'Sweet Salankatia topped with creamy Lotus spread and Biscoff crumbs.',
      sauceType: SauceType.lotus,
    ),
    Product(
      id: 'sal_3',
      name: 'Salankatia Kinder',
      category: 'Salankatia',
      price: 350,
      description: 'Smooth Salankatia infused with premium white chocolate Kinder sauce.',
      sauceType: SauceType.kinder,
    ),
    Product(
      id: 'sal_4',
      name: 'Salankatia Pistachio Nutella',
      category: 'Salankatia',
      price: 350,
      description: 'The perfect blend of rich pistachio paste and premium Nutella chocolate.',
      sauceType: SauceType.trio, // blend
    ),
    Product(
      id: 'sal_5',
      name: 'Salankatia Pistachio Kinder',
      category: 'Salankatia',
      price: 350,
      description: 'Creamy pistachio paste blended with silky white Kinder chocolate.',
      sauceType: SauceType.pistachio,
    ),
    Product(
      id: 'sal_6',
      name: 'Salankatia Kinder Nutella',
      category: 'Salankatia',
      price: 350,
      description: 'Double trouble with layers of sweet Kinder sauce and Nutella chocolate.',
      sauceType: SauceType.trio,
    ),
    Product(
      id: 'sal_7',
      name: 'Salankatia Pistachio Lotus',
      category: 'Salankatia',
      price: 350,
      description: 'Sweet Lotus paste combined with premium roasted pistachio paste.',
      sauceType: SauceType.pistachio,
    ),
    Product(
      id: 'sal_8',
      name: 'Salankatia Trio',
      category: 'Salankatia',
      price: 350,
      description: 'Three signature sauces in one bowl for the ultimate indulgence.',
      sauceType: SauceType.trio,
    ),

    // Koshari (350/-)
    Product(
      id: 'kosh_1',
      name: 'Koshari Nutella',
      category: 'Koshari',
      price: 350,
      description: 'Layered dessert cup resembling koshari, with sweet toppings and Nutella.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'kosh_2',
      name: 'Koshari Lotus',
      category: 'Koshari',
      price: 350,
      description: 'Koshari dessert layered with crispy biscoff and velvety Lotus spread.',
      sauceType: SauceType.lotus,
    ),
    Product(
      id: 'kosh_3',
      name: 'Koshari Kinder',
      category: 'Koshari',
      price: 350,
      description: 'Creamy Koshari dessert cup drenched in rich Kinder sauce.',
      sauceType: SauceType.kinder,
    ),
    Product(
      id: 'kosh_4',
      name: 'Koshari Pistachio Nutella',
      category: 'Koshari',
      price: 350,
      description: 'Premium pistachio and Nutella layered over sweet biscuit base.',
      sauceType: SauceType.trio,
    ),
    Product(
      id: 'kosh_5',
      name: 'Koshari Pistachio Kinder',
      category: 'Koshari',
      price: 350,
      description: 'Rich pistachio paste and sweet Kinder chocolate layered dessert.',
      sauceType: SauceType.pistachio,
    ),
    Product(
      id: 'kosh_6',
      name: 'Koshari Kinder Nutella',
      category: 'Koshari',
      price: 350,
      description: 'Sweet Koshari dessert loaded with Kinder and Nutella choco-mix.',
      sauceType: SauceType.trio,
    ),
    Product(
      id: 'kosh_7',
      name: 'Koshari Pistachio Lotus',
      category: 'Koshari',
      price: 350,
      description: 'Premium pistachio and Lotus cookie spread layered Koshari dessert.',
      sauceType: SauceType.pistachio,
    ),
    Product(
      id: 'kosh_8',
      name: 'Koshari Trio',
      category: 'Koshari',
      price: 350,
      description: 'The ultimate sweet Koshari cup featuring three premium sauces.',
      sauceType: SauceType.trio,
    ),

    // Louh (350/-)
    Product(
      id: 'louh_1',
      name: 'Louh Nutella',
      category: 'Louh',
      price: 350,
      description: 'Soft traditional Louh dessert topped with Nutella.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'louh_2',
      name: 'Louh Lotus',
      category: 'Louh',
      price: 350,
      description: 'Traditional Louh dessert with rich Lotus cookie butter.',
      sauceType: SauceType.lotus,
    ),
    Product(
      id: 'louh_3',
      name: 'Louh Kinder',
      category: 'Louh',
      price: 350,
      description: 'Traditional Louh dessert with velvety smooth Kinder sauce.',
      sauceType: SauceType.kinder,
    ),

    // Specials
    Product(
      id: 'spec_1',
      name: 'Cheese Bomb',
      category: 'Specials',
      price: 290,
      description: 'Premium melt-in-your-mouth cheese pastry with sweet syrup.',
      sauceType: SauceType.none,
    ),
    Product(
      id: 'spec_2',
      name: 'Hebba Cake',
      category: 'Specials',
      price: 380,
      description: 'A special rich recipe cake with fudge and chocolate toppings.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'spec_3',
      name: 'Creme De La Creme',
      category: 'Specials',
      price: 380,
      description: 'Creamy, layered strawberry custard and fresh whipped cream dessert.',
      sauceType: SauceType.strawberry,
    ),
    Product(
      id: 'spec_4',
      name: 'Kabsa',
      category: 'Specials',
      price: 380,
      description: 'A rich chocolate cup container packed with pistachio and premium nut fillings.',
      sauceType: SauceType.pistachio,
    ),

    // Crispy Ummu Ali (350/-)
    Product(
      id: 'ua_1',
      name: 'Ummu Ali Pistachio',
      category: 'Crispy Ummu Ali',
      price: 350,
      description: 'Traditional hot bread pudding topped with crispy nuts and rich pistachio sauce.',
      sauceType: SauceType.pistachio,
    ),
    Product(
      id: 'ua_2',
      name: 'Ummu Ali Nutella',
      category: 'Crispy Ummu Ali',
      price: 350,
      description: 'Baked Ummu Ali bread pudding topped with rich, warm Nutella chocolate.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'ua_3',
      name: 'Ummu Ali Lotus',
      category: 'Crispy Ummu Ali',
      price: 350,
      description: 'Hot Ummu Ali bread pudding with crisp Biscoff crumbs and Lotus cookie butter.',
      sauceType: SauceType.lotus,
    ),
    Product(
      id: 'ua_4',
      name: 'Ummu Ali Pistachio Lotus',
      category: 'Crispy Ummu Ali',
      price: 350,
      description: 'Combined premium pistachio paste and Lotus spread over baked bread pudding.',
      sauceType: SauceType.pistachio,
    ),
    Product(
      id: 'ua_5',
      name: 'Ummu Ali Pistachio Nutella',
      category: 'Crispy Ummu Ali',
      price: 350,
      description: 'Hot Ummu Ali bread pudding topped with rich pistachio sauce and Nutella chocolate.',
      sauceType: SauceType.trio,
    ),

    // Qusthuta (290/-)
    Product(
      id: 'qu_1',
      name: 'Qusthuta Nutella',
      category: 'Qusthuta',
      price: 290,
      description: 'Creamy milk cake topped with premium whipping cream and Nutella.',
      sauceType: SauceType.nutella,
    ),
    Product(
      id: 'qu_2',
      name: 'Qusthuta Strawberry',
      category: 'Qusthuta',
      price: 290,
      description: 'Creamy milk cake layered with fresh strawberries and sweet strawberry syrup.',
      sauceType: SauceType.strawberry,
    ),
    Product(
      id: 'qu_3',
      name: 'Qusthuta Tender',
      category: 'Qusthuta',
      price: 290,
      description: 'Soft, melt-in-your-mouth milk cake layered with sweet cream and tender flakes.',
      sauceType: SauceType.tender,
    ),
    Product(
      id: 'qu_4',
      name: 'Qusthuta Pistachio Nutella',
      category: 'Qusthuta',
      price: 290,
      description: 'Creamy milk cake topped with premium pistachio paste and Nutella drizzle.',
      sauceType: SauceType.trio,
    ),
  ];

  static List<String> get categories => [
    'All',
    'New Arrival',
    'Salankatia',
    'Koshari',
    'Louh',
    'Crispy Ummu Ali',
    'Qusthuta',
    'Specials',
  ];
}
