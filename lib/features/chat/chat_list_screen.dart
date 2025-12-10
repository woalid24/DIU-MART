import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/database_service.dart';
import '../../services/auth_service.dart';
import '../../models/chat_model.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final myId = Provider.of<AuthService>(context, listen: false).firebaseUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: StreamBuilder<List<ChatModel>>(
        stream: dbService.getChats(myId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No conversations yet.'));

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final chat = snapshot.data![index];
              final otherUserId = chat.participants.firstWhere((id) => id != myId, orElse: () => 'Unknown');
              
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: FutureBuilder(
                  future: dbService.getUser(otherUserId), // Fetch name dynamically
                  builder: (ctx, snap) => Text(snap.data?.name ?? 'User'),
                ),
                subtitle: Text(chat.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatRoomScreen(
                        chatId: chat.id,
                        otherUserId: otherUserId,
                         // We might want to pass name properly or fetch it inside
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
