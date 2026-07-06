const seedProducts = [
  // New Arrivals
  {
    'id': 'new_1',
    'name': 'Lazy Cat',
    'category': 'New Arrival',
    'price': 250.0,
    'description': 'Rich cold chocolate fudge biscuit cake, served in slices.',
    'sauceType': 'nutella'
  },
  {
    'id': 'new_2',
    'name': 'Fazea Chocola Cake',
    'category': 'New Arrival',
    'price': 490.0,
    'description': 'Deluxe chocolate layered cake topped with rich hazelnut drizzle.',
    'sauceType': 'nutella'
  },

  // Salankatia (350/-)
  {
    'id': 'sal_1',
    'name': 'Salankatia Nutella',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Classic Salankatia layered with rich Nutella chocolate.',
    'sauceType': 'nutella'
  },
  {
    'id': 'sal_2',
    'name': 'Salankatia Lotus',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Sweet Salankatia topped with creamy Lotus spread and Biscoff crumbs.',
    'sauceType': 'lotus'
  },
  {
    'id': 'sal_3',
    'name': 'Salankatia Kinder',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Smooth Salankatia infused with premium white chocolate Kinder sauce.',
    'sauceType': 'kinder'
  },
  {
    'id': 'sal_4',
    'name': 'Salankatia Pistachio Nutella',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'The perfect blend of rich pistachio paste and premium Nutella chocolate.',
    'sauceType': 'trio'
  },
  {
    'id': 'sal_5',
    'name': 'Salankatia Pistachio Kinder',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Creamy pistachio paste blended with silky white Kinder chocolate.',
    'sauceType': 'pistachio'
  },
  {
    'id': 'sal_6',
    'name': 'Salankatia Kinder Nutella',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Double trouble with layers of sweet Kinder sauce and Nutella chocolate.',
    'sauceType': 'trio'
  },
  {
    'id': 'sal_7',
    'name': 'Salankatia Pistachio Lotus',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Sweet Lotus paste combined with premium roasted pistachio paste.',
    'sauceType': 'pistachio'
  },
  {
    'id': 'sal_8',
    'name': 'Salankatia Trio',
    'category': 'Salankatia',
    'price': 350.0,
    'description': 'Three signature sauces in one bowl for the ultimate indulgence.',
    'sauceType': 'trio'
  },

  // Koshari (350/-)
  {
    'id': 'kosh_1',
    'name': 'Koshari Nutella',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Layered dessert cup resembling koshari, with sweet toppings and Nutella.',
    'sauceType': 'nutella'
  },
  {
    'id': 'kosh_2',
    'name': 'Koshari Lotus',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Koshari dessert layered with crispy biscoff and velvety Lotus spread.',
    'sauceType': 'lotus'
  },
  {
    'id': 'kosh_3',
    'name': 'Koshari Kinder',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Creamy Koshari dessert cup drenched in rich Kinder sauce.',
    'sauceType': 'kinder'
  },
  {
    'id': 'kosh_4',
    'name': 'Koshari Pistachio Nutella',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Premium pistachio and Nutella layered over sweet biscuit base.',
    'sauceType': 'trio'
  },
  {
    'id': 'kosh_5',
    'name': 'Koshari Pistachio Kinder',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Rich pistachio paste and sweet Kinder chocolate layered dessert.',
    'sauceType': 'pistachio'
  },
  {
    'id': 'kosh_6',
    'name': 'Koshari Kinder Nutella',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Sweet Koshari dessert loaded with Kinder and Nutella choco-mix.',
    'sauceType': 'trio'
  },
  {
    'id': 'kosh_7',
    'name': 'Koshari Pistachio Lotus',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'Premium pistachio and Lotus cookie spread layered Koshari dessert.',
    'sauceType': 'pistachio'
  },
  {
    'id': 'kosh_8',
    'name': 'Koshari Trio',
    'category': 'Koshari',
    'price': 350.0,
    'description': 'The ultimate sweet Koshari cup featuring three premium sauces.',
    'sauceType': 'trio'
  },

  // Louh (350/-)
  {
    'id': 'louh_1',
    'name': 'Louh Nutella',
    'category': 'Louh',
    'price': 350.0,
    'description': 'Soft traditional Louh dessert topped with Nutella.',
    'sauceType': 'nutella'
  },
  {
    'id': 'louh_2',
    'name': 'Louh Lotus',
    'category': 'Louh',
    'price': 350.0,
    'description': 'Traditional Louh dessert with rich Lotus cookie butter.',
    'sauceType': 'lotus'
  },
  {
    'id': 'louh_3',
    'name': 'Louh Kinder',
    'category': 'Louh',
    'price': 350.0,
    'description': 'Traditional Louh dessert with velvety smooth Kinder sauce.',
    'sauceType': 'kinder'
  },

  // Specials
  {
    'id': 'spec_1',
    'name': 'Cheese Bomb',
    'category': 'Specials',
    'price': 290.0,
    'description': 'Premium melt-in-your-mouth cheese pastry with sweet syrup.',
    'sauceType': 'none'
  },
  {
    'id': 'spec_2',
    'name': 'Hebba Cake',
    'category': 'Specials',
    'price': 380.0,
    'description': 'A special rich recipe cake with fudge and chocolate toppings.',
    'sauceType': 'nutella'
  },
  {
    'id': 'spec_3',
    'name': 'Creme De La Creme',
    'category': 'Specials',
    'price': 380.0,
    'description': 'Creamy, layered strawberry custard and fresh whipped cream dessert.',
    'sauceType': 'strawberry'
  },
  {
    'id': 'spec_4',
    'name': 'Kabsa',
    'category': 'Specials',
    'price': 380.0,
    'description': 'A rich chocolate cup container packed with pistachio and premium nut fillings.',
    'sauceType': 'pistachio'
  },

  // Crispy Ummu Ali (350/-)
  {
    'id': 'ua_1',
    'name': 'Ummu Ali Pistachio',
    'category': 'Crispy Ummu Ali',
    'price': 350.0,
    'description': 'Traditional hot bread pudding topped with crispy nuts and rich pistachio sauce.',
    'sauceType': 'pistachio'
  },
  {
    'id': 'ua_2',
    'name': 'Ummu Ali Nutella',
    'category': 'Crispy Ummu Ali',
    'price': 350.0,
    'description': 'Baked Ummu Ali bread pudding topped with rich, warm Nutella chocolate.',
    'sauceType': 'nutella'
  },
  {
    'id': 'ua_3',
    'name': 'Ummu Ali Lotus',
    'category': 'Crispy Ummu Ali',
    'price': 350.0,
    'description': 'Hot Ummu Ali bread pudding with crisp Biscoff crumbs and Lotus cookie butter.',
    'sauceType': 'lotus'
  },
  {
    'id': 'ua_4',
    'name': 'Ummu Ali Pistachio Lotus',
    'category': 'Crispy Ummu Ali',
    'price': 350.0,
    'description': 'Combined premium pistachio paste and Lotus spread over baked bread pudding.',
    'sauceType': 'pistachio'
  },
  {
    'id': 'ua_5',
    'name': 'Ummu Ali Pistachio Nutella',
    'category': 'Crispy Ummu Ali',
    'price': 350.0,
    'description': 'Hot Ummu Ali bread pudding topped with rich pistachio sauce and Nutella chocolate.',
    'sauceType': 'trio'
  },

  // Qusthuta (290/-)
  {
    'id': 'qu_1',
    'name': 'Qusthuta Nutella',
    'category': 'Qusthuta',
    'price': 290.0,
    'description': 'Creamy milk cake topped with premium whipping cream and Nutella.',
    'sauceType': 'nutella'
  },
  {
    'id': 'qu_2',
    'name': 'Qusthuta Strawberry',
    'category': 'Qusthuta',
    'price': 290.0,
    'description': 'Creamy milk cake layered with fresh strawberries and sweet strawberry syrup.',
    'sauceType': 'strawberry'
  },
  {
    'id': 'qu_3',
    'name': 'Qusthuta Tender',
    'category': 'Qusthuta',
    'price': 290.0,
    'description': 'Soft, melt-in-your-mouth milk cake layered with sweet cream and tender flakes.',
    'sauceType': 'tender'
  },
  {
    'id': 'qu_4',
    'name': 'Qusthuta Pistachio Nutella',
    'category': 'Qusthuta',
    'price': 290.0,
    'description': 'Creamy milk cake topped with premium pistachio paste and Nutella drizzle.',
    'sauceType': 'trio'
  }
];
