import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../providers/manga_provider.dart';
import '../widgets/manga_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _selectedGenres = [];
  String? _selectedStatus;
  bool _isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Load genres for filter functionality
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MangaProvider>().loadGenres();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _loadMore() {
    final provider = context.read<MangaProvider>();
    if (!provider.isLoading && !_isLoadingMore) {
      setState(() {
        _isLoadingMore = true;
      });

      provider
          .searchManga(
            query: _searchController.text,
            selectedGenres: _selectedGenres,
            status: _selectedStatus,
            loadMore: true,
          )
          .then((_) {
            setState(() {
              _isLoadingMore = false;
            });
          });
    }
  }

  void _performSearch() {
    final provider = context.read<MangaProvider>();
    provider.searchManga(
      query: _searchController.text,
      selectedGenres: _selectedGenres,
      status: _selectedStatus,
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      builder: (context) => FilterBottomSheet(
        selectedGenres: _selectedGenres,
        selectedStatus: _selectedStatus,
        onGenresChanged: (genres) {
          setState(() {
            _selectedGenres = genres;
          });
        },
        onStatusChanged: (status) {
          setState(() {
            _selectedStatus = status;
          });
        },
        onApply: () {
          Navigator.pop(context);
          _performSearch();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Manga'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search manga...',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _performSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _performSearch,
                  child: const Text('Search'),
                ),
              ],
            ),
          ),
          if (_selectedGenres.isNotEmpty || _selectedStatus != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  ..._selectedGenres.map(
                    (genre) => Chip(
                      label: Text(genre),
                      onDeleted: () {
                        setState(() {
                          _selectedGenres.remove(genre);
                        });
                        _performSearch();
                      },
                    ),
                  ),
                  if (_selectedStatus != null)
                    Chip(
                      label: Text('Status: $_selectedStatus'),
                      onDeleted: () {
                        setState(() {
                          _selectedStatus = null;
                        });
                        _performSearch();
                      },
                    ),
                ],
              ),
            ),
          Expanded(
            child: Consumer<MangaProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.mangaList.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Error: ${provider.error}'),
                        ElevatedButton(
                          onPressed: _performSearch,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.mangaList.isEmpty && !provider.isLoading) {
                  return const Center(child: Text('No manga found'));
                }

                return MasonryGridView.count(
                  controller: _scrollController,
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  padding: const EdgeInsets.all(8),
                  itemCount:
                      provider.mangaList.length + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == provider.mangaList.length) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final manga = provider.mangaList[index];
                    return MangaCard(manga: manga);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FilterBottomSheet extends StatefulWidget {
  final List<String> selectedGenres;
  final String? selectedStatus;
  final Function(List<String>) onGenresChanged;
  final Function(String?) onStatusChanged;
  final VoidCallback onApply;

  const FilterBottomSheet({
    super.key,
    required this.selectedGenres,
    required this.selectedStatus,
    required this.onGenresChanged,
    required this.onStatusChanged,
    required this.onApply,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late List<String> _tempSelectedGenres;
  late String? _tempSelectedStatus;

  @override
  void initState() {
    super.initState();
    _tempSelectedGenres = List.from(widget.selectedGenres);
    _tempSelectedStatus = widget.selectedStatus;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MangaProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Manga',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('Status'),
          DropdownButton<String>(
            value: _tempSelectedStatus,
            hint: const Text('Select status'),
            items: ['ongoing', 'completed', 'hiatus', 'cancelled']
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.capitalize()),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _tempSelectedStatus = value;
              });
            },
          ),
          const SizedBox(height: 16),
          const Text('Genres'),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: provider.genres.map((genre) {
                  final isSelected = _tempSelectedGenres.contains(genre);
                  return FilterChip(
                    label: Text(genre),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _tempSelectedGenres.add(genre);
                        } else {
                          _tempSelectedGenres.remove(genre);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  widget.onGenresChanged(_tempSelectedGenres);
                  widget.onStatusChanged(_tempSelectedStatus);
                  widget.onApply();
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
