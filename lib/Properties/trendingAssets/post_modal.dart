import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PostModal extends StatefulWidget {
  final TextEditingController postController;
  final String currentUserId;
  final String currentUserName;

  const PostModal({
    super.key,
    required this.postController,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<PostModal> createState() => _PostModalState();
}

class _PostModalState extends State<PostModal> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  Future<void> _submitPost() async {
    if (widget.postController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    try {
      await _firestore.collection('posts').add({
        'userId': widget.currentUserId,
        'userName': widget.currentUserName,
        'description': widget.postController.text.trim(),
        'images': '', // upload to Cloudinary and store URL here
        'hearts': 0,
        'likedBy': [],
        'rates': '0',
        'timestamp': FieldValue.serverTimestamp(),
      });

      widget.postController.clear();
      Navigator.pop(context);
    } catch (e) {
      print('Error posting: $e');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Create Post",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: widget.postController,
              decoration: const InputDecoration(
                hintText: "What's on your mind?",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _submitPost,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: const Text("Post"),
            ),
          ],
        ),
      ),
    );
  }
}
