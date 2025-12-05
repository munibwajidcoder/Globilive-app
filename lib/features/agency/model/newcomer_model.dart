class ItemCount {
  final String name;
  final String reward;
  final bool unfinished; // true if task is not finished

  ItemCount({
    required this.name,
    required this.reward,
    this.unfinished = false,
  });
}

final List<ItemCount> itemLists = [
  ItemCount(name: "Follow BroadCast", reward: "x300", unfinished: true),
  ItemCount(name: "Send gift to BroadCast", reward: "x300", unfinished: false),
  ItemCount(name: "Send gifts to BroadCast", reward: "x300", unfinished: true),
  ItemCount(name: "like a BroadCast", reward: "x300", unfinished: false),
];
