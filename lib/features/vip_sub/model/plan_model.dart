class Plan {
  final String name;
  final String tagline1;
  final String tagline2;
  final String priceFor6Month;
  final String priceFor1Month;

  const Plan({
    required this.name,
    required this.tagline1,
    required this.tagline2,
    required this.priceFor6Month,
    required this.priceFor1Month,
  });

  static const List<Plan> plans = [
    Plan(
      name: 'Weekly New',
      tagline1: 'Only direct Funds',
      tagline2: 'Pay with Paypal',
      priceFor6Month: '\$149.00',
      priceFor1Month: '\$123.30',
    ),
    Plan(
      name: 'Monthly New',
      tagline1: 'Only direct Funds',
      tagline2: 'Pay with Paypal',
      priceFor6Month: '\$240.00',
      priceFor1Month: '\$220.30',
    ),
    Plan(
      name: 'Annually New',
      tagline1: 'Only direct Funds',
      tagline2: 'Pay with Paypal',
      priceFor6Month: '\$399.00',
      priceFor1Month: '\$299.30',
    ),
  ];
}
