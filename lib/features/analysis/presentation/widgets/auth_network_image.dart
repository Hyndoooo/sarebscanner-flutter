import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Menampilkan gambar dari backend yang dilindungi login.
/// Header `Authorization: Bearer <Firebase ID token>` ditambahkan otomatis.
class AuthNetworkImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final double? height;
  final double? width;

  /// Lebar dekode (px). Isi untuk thumbnail agar hemat memori.
  final int? cacheWidth;

  const AuthNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.height,
    this.width,
    this.cacheWidth,
  });

  @override
  State<AuthNetworkImage> createState() => _AuthNetworkImageState();
}

class _AuthNetworkImageState extends State<AuthNetworkImage> {
  late final Future<String?> _token;

  @override
  void initState() {
    super.initState();
    _token = FirebaseAuth.instance.currentUser?.getIdToken() ??
        Future<String?>.value(null);
  }

  Widget _placeholder({IconData icon = Icons.image_outlined}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: widget.height,
      width: widget.width,
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(icon, color: colors.onSurfaceVariant),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _token,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(
            height: widget.height,
            width: widget.width,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final token = snapshot.data;

        return Image.network(
          widget.url,
          height: widget.height,
          width: widget.width,
          fit: widget.fit,
          cacheWidth: widget.cacheWidth,
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
          },
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              height: widget.height,
              width: widget.width,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (_, __, ___) =>
              _placeholder(icon: Icons.broken_image_outlined),
        );
      },
    );
  }
}
