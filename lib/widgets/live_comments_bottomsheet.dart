import 'package:flutter/material.dart';
import 'package:globilive/widgets/custom_snackbar.dart';

class LiveCommentsBottomSheet extends StatefulWidget {
  const LiveCommentsBottomSheet({super.key});

  @override
  State<LiveCommentsBottomSheet> createState() =>
      _LiveCommentsBottomSheetState();
}

class _LiveCommentsBottomSheetState extends State<LiveCommentsBottomSheet> {
  List<Map<String, String>> comments = [
    {
      "user": "Ali",
      "text": "This is awesome 🔥",
      "image": "https://i.pravatar.cc/150?img=1",
      "time": "2m ago",
    },
    {
      "user": "Sara",
      "text": "Nice stream!",
      "image": "https://i.pravatar.cc/150?img=2",
      "time": "3m ago",
    },
    {
      "user": "John",
      "text": "Hello everyone 👋",
      "image": "https://i.pravatar.cc/150?img=3",
      "time": "5m ago",
    },
    {
      "user": "Zara",
      "text": "Great vibes 🎶",
      "image": "https://i.pravatar.cc/150?img=4",
      "time": "10m ago",
    },
    {
      "user": "Omar",
      "text": "Keep it up 💯",
      "image": "https://i.pravatar.cc/150?img=5",
      "time": "12m ago",
    },
    {
      "user": "Hina",
      "text": "Love this stream 😍",
      "image": "https://i.pravatar.cc/150?img=6",
      "time": "15m ago",
    },
    {
      "user": "David",
      "text": "Greetings from UK 🇬🇧",
      "image": "https://i.pravatar.cc/150?img=7",
      "time": "18m ago",
    },
    {
      "user": "Ayesha",
      "text": "Such good energy ✨",
      "image": "https://i.pravatar.cc/150?img=8",
      "time": "20m ago",
    },
    {
      "user": "Michael",
      "text": "I like the setup 👍",
      "image": "https://i.pravatar.cc/150?img=9",
      "time": "22m ago",
    },
    {
      "user": "Noor",
      "text": "Best live today ❤️",
      "image": "https://i.pravatar.cc/150?img=10",
      "time": "25m ago",
    },
    {
      "user": "Chris",
      "text": "Yo, that’s cool 😎",
      "image": "https://i.pravatar.cc/150?img=11",
      "time": "28m ago",
    },
    {
      "user": "Fatima",
      "text": "Big fan of this 🥳",
      "image": "https://i.pravatar.cc/150?img=12",
      "time": "30m ago",
    },
    {
      "user": "Rizwan",
      "text": "Shoutout please 🙌",
      "image": "https://i.pravatar.cc/150?img=13",
      "time": "32m ago",
    },
    {
      "user": "Sophia",
      "text": "Sending love 💕",
      "image": "https://i.pravatar.cc/150?img=14",
      "time": "35m ago",
    },
    {
      "user": "Bilal",
      "text": "Cool stream bro 👏",
      "image": "https://i.pravatar.cc/150?img=15",
      "time": "40m ago",
    },
  ];

  void _showCommentActions(int index) {
    final comment = comments[index];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Comment Actions"),
        content: Text("Choose an action for '${comment["user"]}'"),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text("Delete", style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                comments.removeAt(index);
              });
              Navigator.pop(context);
              showSnackbar(message: "Comment deleted", isError: true);
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.block, color: Colors.orange),
            label: const Text("Block", style: TextStyle(color: Colors.orange)),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                comments.removeAt(index);
              });
              Navigator.pop(context);
              final user = comment["user"];
              showSnackbar(message: "$user has been blocked 🚫");
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 6,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Center(
                child: Text(
                  "All Comments",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: controller,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: comments.length,
                itemBuilder: (context, index) {
                  final comment = comments[index];
                  return GestureDetector(
                    onLongPress: () => _showCommentActions(index),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(comment["image"]!),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      comment["user"]!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      comment["time"] ?? "",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    comment["text"]!,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
