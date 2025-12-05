class OrdersCatalog {
  final String dateAndTime;
  final String amountPaid;
  final String status;
  final String itemPurchased;
  final String agentName;

  OrdersCatalog({
    required this.dateAndTime,
    required this.amountPaid,
    required this.status,
    required this.itemPurchased,
    required this.agentName,
  });

 }

List<OrdersCatalog> orders = [
  OrdersCatalog(
    dateAndTime: '2023-10-01 | 12:00:00',
    amountPaid: '100',
    status: 'Completed',
    itemPurchased: '1000 Diamonds',
    agentName: 'Laura Johnson',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-02 | 14:30:00',
    amountPaid: '200',
    status: 'Pending',
    itemPurchased: '1000 Beans',
    agentName: 'Michael Smith',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-03 | 09:15:00',
    amountPaid: '150',
    status: 'Completed',
    itemPurchased: '1500 Diamonds',
    agentName: 'Emily Davis',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-04 | 11:45:00',
    amountPaid: '250',
    status: 'Pending',
    itemPurchased: '1000 Beans',
    agentName: 'David Wilson',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-01 | 12:00:00',
    amountPaid: '100',
    status: 'Completed',
    itemPurchased: '1000 Diamonds',
    agentName: 'Laura Johnson',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-02 | 14:30:00',
    amountPaid: '200',
    status: 'Pending',
    itemPurchased: '1000 Beans',
    agentName: 'Michael Smith',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-03 | 09:15:00',
    amountPaid: '150',
    status: 'Completed',
    itemPurchased: '1500 Diamonds',
    agentName: 'Emily Davis',
  ),
  OrdersCatalog(
    dateAndTime: '2023-10-04 | 11:45:00',
    amountPaid: '250',
    status: 'Pending',
    itemPurchased: '1000 Beans',
    agentName: 'David Wilson',
  ),
];
