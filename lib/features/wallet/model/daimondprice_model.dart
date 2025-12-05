class DiamondPack {
  final int diamonds;
  final double priceUsd;

  DiamondPack({required this.diamonds, required this.priceUsd});
}

List<DiamondPack> diamondPacks = [
  DiamondPack(diamonds: 50, priceUsd: 0.99),
  DiamondPack(diamonds: 120, priceUsd: 1.99),
  DiamondPack(diamonds: 300, priceUsd: 4.99),
  DiamondPack(diamonds: 800, priceUsd: 9.99),
  DiamondPack(diamonds: 2000, priceUsd: 19.99),
  DiamondPack(diamonds: 5000, priceUsd: 49.99),
];
