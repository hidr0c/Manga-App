import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/manga.dart';
import '../providers/manga_provider.dart';

class CoverGallery extends StatefulWidget {
  final String mangaId;
  final String mangaTitle;

  const CoverGallery({
    super.key,
    required this.mangaId,
    required this.mangaTitle,
  });

  @override
  State<CoverGallery> createState() => _CoverGalleryState();
}

class _CoverGalleryState extends State<CoverGallery> {
  List<CoverImages> _covers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCovers();
  }

  void _loadCovers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final covers = await context.read<MangaProvider>().getMangaCovers(
        widget.mangaId,
      );
      setState(() {
        _covers = covers;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading covers: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.mangaTitle} - Covers')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _covers.isEmpty
          ? const Center(child: Text('No additional covers found'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 3 / 4,
              ),
              itemCount: _covers.length,
              itemBuilder: (context, index) {
                final cover = _covers[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: cover.bestUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: cover.bestUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.broken_image,
                                          size: 50,
                                        ),
                                      ),
                                )
                              : Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.book, size: 50),
                                ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (cover.volume != null)
                              Text(
                                'Volume ${cover.volume}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            if (cover.description != null)
                              Text(
                                cover.description!,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
