import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/manga.dart';
import '../models/chapter.dart';
import '../providers/manga_provider.dart';
import '../widgets/cover_gallery.dart';
import '../screens/reader_screen.dart';

class MangaDetailScreen extends StatefulWidget {
  final Manga manga;

  const MangaDetailScreen({super.key, required this.manga});

  @override
  State<MangaDetailScreen> createState() => _MangaDetailScreenState();
}

class _MangaDetailScreenState extends State<MangaDetailScreen> {
  List<Chapter> _chapters = [];
  bool _isLoadingChapters = false;

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  void _loadChapters() async {
    setState(() {
      _isLoadingChapters = true;
    });

    try {
      final chapters = await context.read<MangaProvider>().getMangaChapters(
        widget.manga.id,
      );
      setState(() {
        _chapters = chapters;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading chapters: $e')));
    } finally {
      setState(() {
        _isLoadingChapters = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.manga.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            tooltip: 'View Covers',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CoverGallery(
                    mangaId: widget.manga.id,
                    mangaTitle: widget.manga.title,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              widget.manga.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: widget.manga.isFavorite ? Colors.red : null,
            ),
            onPressed: () {
              context.read<MangaProvider>().toggleFavorite(widget.manga);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover and Basic Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 120,
                      height: 180,
                      child: widget.manga.coverImages.bestUrl != null
                          ? CachedNetworkImage(
                              imageUrl: widget.manga.coverImages.bestUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[300],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image, size: 50),
                              ),
                            )
                          : Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.book, size: 50),
                            ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Manga Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.manga.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        if (widget.manga.authors.isNotEmpty)
                          Text(
                            'Author: ${widget.manga.authors.join(', ')}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),

                        if (widget.manga.artists.isNotEmpty)
                          Text(
                            'Artist: ${widget.manga.artists.join(', ')}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(widget.manga.status),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.manga.status.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            if (widget.manga.year != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${widget.manga.year}',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ],
                        ),

                        if (widget.manga.rating != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.manga.rating!.toStringAsFixed(1)}/10',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Genres
            if (widget.manga.genres.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.manga.genres.map((genre) {
                    return Chip(
                      label: Text(genre),
                      backgroundColor: Colors.blue[100],
                      labelStyle: TextStyle(color: Colors.blue[800]),
                    );
                  }).toList(),
                ),
              ),

            // Description
            if (widget.manga.description != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.manga.description!,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),

            // Chapters
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chapters',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  if (_isLoadingChapters)
                    const Center(child: CircularProgressIndicator())
                  else if (_chapters.isEmpty)
                    const Center(child: Text('No chapters available'))
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _chapters.length,
                      itemBuilder: (context, index) {
                        final chapter = _chapters[index];
                        return ListTile(
                          title: Text(chapter.displayTitle),
                          subtitle: chapter.publishAt != null
                              ? Text(
                                  'Published: ${chapter.publishAt!.toLocal().toString().split(' ')[0]}',
                                )
                              : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (chapter.isRead)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                              IconButton(
                                icon: const Icon(Icons.play_arrow),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ReaderScreen(
                                        chapter: chapter,
                                        manga: widget.manga,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReaderScreen(
                                  chapter: chapter,
                                  manga: widget.manga,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ongoing':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'hiatus':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
