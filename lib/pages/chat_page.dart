import 'dart:io';
import 'package:flutter/foundation.dart'; 
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../viewmodel/chat_viewmodel.dart';

class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final String? receiverAvatar;

  const ChatPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
    this.receiverAvatar,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final ChatViewModel _chatViewModel = ChatViewModel();
  final ImagePicker _picker = ImagePicker();

  String getChatId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  ///  Envoi d’un message texte ou image
  Future<void> _sendMessage({String? imageUrl}) async {
    final user = _auth.currentUser;
    final text = _messageController.text.trim();
    if (user == null || (text.isEmpty && imageUrl == null)) return;

    final chatId = getChatId(user.uid, widget.receiverId);

    // Message texte
    if (text.isNotEmpty) {
      await _chatViewModel.sendMessage(
        chatId: chatId,
        senderId: user.uid,
        receiverId: widget.receiverId,
        text: text,
      );
    }

    // Message image
    if (imageUrl != null) {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add({
        'senderId': user.uid,
        'receiverId': widget.receiverId,
        'text': '',
        'imageUrl': imageUrl,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    _messageController.clear();
  }

  ///  Envoi d’une image (compatible Web et mobile)
  Future<void> _sendImage() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      final user = _auth.currentUser!;
      final chatId = getChatId(user.uid, widget.receiverId);

      final ref = FirebaseStorage.instance
          .ref()
          .child('chat_images/$chatId/${DateTime.now().millisecondsSinceEpoch}.jpg');

      String imageUrl;

      if (kIsWeb) {
        // WEB → Upload via bytes
        final bytes = await picked.readAsBytes();
        final uploadTask = await ref.putData(bytes);
        imageUrl = await uploadTask.ref.getDownloadURL();
      } else {
        // ANDROID / iOS → Upload via File
        final file = File(picked.path);
        final uploadTask = await ref.putFile(file);
        imageUrl = await uploadTask.ref.getDownloadURL();
      }

      await _sendMessage(imageUrl: imageUrl);
    } catch (e) {
      debugPrint('❌ Erreur lors de l’envoi de l’image : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l’envoi de l’image : $e')),
      );
    }
  }

  ///  Suppression d’un message (texte ou image)
  Future<void> _deleteMessage({
    required String chatId,
    required String messageId,
    required String? imageUrl,
  }) async {
    try {
      //  Supprimer l’image du storage si elle existe
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(imageUrl);
          await ref.delete();
        } catch (e) {
          debugPrint('⚠️ Image déjà supprimée ou introuvable : $e');
        }
      }

      //  Supprimer le message Firestore
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🗑️ Message supprimé')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur suppression : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;
    final chatId = getChatId(user.uid, widget.receiverId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.receiverAvatar != null &&
                      widget.receiverAvatar!.isNotEmpty
                  ? NetworkImage(widget.receiverAvatar!)
                  : const AssetImage('assets/avatar_placeholder.png')
                      as ImageProvider,
            ),
            const SizedBox(width: 10),
            Text(
              widget.receiverName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _chatViewModel.getMessages(chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('Aucun message pour le moment'),
                  );
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index].data() as Map<String, dynamic>;
                    final isMe = msg['senderId'] == user.uid;
                    final hasImage = msg['imageUrl'] != null &&
                        msg['imageUrl'].toString().isNotEmpty;

                    return GestureDetector(
                      onLongPress: isMe
                          ? () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Supprimer le message'),
                                  content: const Text(
                                      'Souhaitez-vous vraiment supprimer ce message ?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Annuler'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text(
                                        'Supprimer',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                await _deleteMessage(
                                  chatId: chatId,
                                  messageId: messages[index].id,
                                  imageUrl: msg['imageUrl'],
                                );
                              }
                            }
                          : null,
                      child: Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Colors.deepPurple[300]
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: hasImage
                              ? Image.network(
                                  msg['imageUrl'],
                                  width: 200,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image,
                                          size: 50, color: Colors.grey),
                                )
                              : Text(
                                  msg['text'] ?? '',
                                  style: TextStyle(
                                    color: isMe ? Colors.white : Colors.black87,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          ///  Zone de saisie de message
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image, color: Colors.deepPurple),
                  onPressed: _sendImage,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Écrire un message...',
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.deepPurple),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
