import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:conceps/src/common/model/model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteButton extends StatefulWidget {
  final GameModel game;
  final double size;

  const FavoriteButton({super.key, required this.game, this.size = 24});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        final uid = authSnapshot.data?.uid ?? 'guest';

        return StreamBuilder<QuerySnapshot>(
          stream: FirestoreService().getFavorites(uid),
          builder: (context, snapshot) {
            final isFavorite =
                snapshot.hasData &&
                snapshot.data!.docs.any(
                  (doc) => doc.id == widget.game.id.toString(),
                );

            return IconButton(
              onPressed: _isProcessing
                  ? null
                  : () => _onToggleFavorite(uid, isFavorite),
              icon: _isProcessing
                  ? SizedBox(
                      width: widget.size,
                      height: widget.size,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey<bool>(isFavorite),
                        color: isFavorite ? Colors.red : Colors.grey,
                        size: widget.size,
                      ),
                    ),
            );
          },
        );
      },
    );
  }

  Future<void> _onToggleFavorite(String uid, bool isFavorite) async {
    if (uid == 'guest') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to save favorites")),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      await FirestoreService().toggleFavorite(
        uid,
        widget.game.id,
        widget.game.toJson(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update favorites: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }
}
