class Offer {
  final String title;
  final String description;

  const Offer({required this.title, required this.description});

  // 🔹 Static list of offers inside the model
  static List<Offer> offersList = const [
    Offer(
      title: "50% OFF",
      description: "Get half price on your first purchase.",
    ),
    Offer(
      title: "Buy 1 Get 1",
      description: "Enjoy two perfumes for the price of one.",
    ),
    Offer(
      title: "Free Shipping",
      description: "No shipping fee on orders above \$50.",
    ),
  ];
}
