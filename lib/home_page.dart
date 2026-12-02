
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favorites_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final List<Anime> animes = [];

  String? _nextUrl;
  String? _errorMessage;
  String _currentQuery = '';

  bool _showUpcoming = false;
  bool _isLoading = false;
  bool _isInitialLoading = true;
  bool _hasNext = true;

  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();

    debugPrint('Home: initState');

    _scrollController.addListener(_onScroll);

    unawaited(favoritesController.loadForCurrentUser());

    _loadFirstPage();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadNextPage();
    }
  }

  Future<void> _logout() async {
    await authController.logout();
  }

  Future<void> _search(String value) async {
    final query = value.trim();

    setState(() {
      _currentQuery = query;
      animes.clear();
      _nextUrl = null;
      _hasNext = true;
      _errorMessage = null;
    });

    await _loadFirstPage();
  }

  Future<void> _changeAnimeType(bool showUpcoming) async {
    if (_showUpcoming == showUpcoming) return;

    setState(() {
      _showUpcoming = showUpcoming;
      animes.clear();
      _nextUrl = null;
      _hasNext = true;
      _errorMessage = null;
    });

    await _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    final requestGeneration = ++_requestGeneration;

    setState(() {
      _isLoading = true;
      _isInitialLoading = animes.isEmpty;
      _errorMessage = null;
    });

    try {
      final page = _currentQuery.isNotEmpty
          ? await AnimeService.searchAnime(query: _currentQuery)
          : await AnimeService.getAllData(
              offset: 0,
              status: _showUpcoming ? 'upcoming' : null,
            );

      if (!mounted || requestGeneration != _requestGeneration) {
        return;
      }

      setState(() {
        animes
          ..clear()
          ..addAll(page.animes);

        _nextUrl = page.nextUrl;
        _hasNext = page.hasNext;
      });
    } on ApiException catch (e) {
      if (!mounted || requestGeneration != _requestGeneration) {
        return;
      }

      setState(() {
        _errorMessage = e.message;
      });

      if (animes.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted && requestGeneration == _requestGeneration) {
        setState(() {
          _isLoading = false;
          _isInitialLoading = false;
        });
      }
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || !_hasNext || _nextUrl == null) {
      return;
    }

    final requestGeneration = _requestGeneration;
    final requestedUrl = _nextUrl!;

    setState(() {
      _isLoading = true;
    });

    try {
      final page = await AnimeService.getAllData(
        nextUrl: requestedUrl,
      );

      if (!mounted || requestGeneration != _requestGeneration) {
        return;
      }

      setState(() {
        animes.addAll(page.animes);
        _nextUrl = page.nextUrl;
        _hasNext = page.hasNext;
      });
    } on ApiException catch (e) {
      if (!mounted || requestGeneration != _requestGeneration) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _loadNextPage,
          ),
        ),
      );
    } finally {
      if (mounted && requestGeneration == _requestGeneration) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refresh() async {
    await _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          Center(
            child: Text(authController.currentUser ?? ''),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'MyAnime Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              selected: true,
              onTap: () {
                Navigator.pop(context);
                context.push('/home');
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favorites'),
              onTap: () {
                Navigator.pop(context);
                context.go('/fav');
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search anime...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: false,
                  label: Text('All Anime'),
                  icon: Icon(Icons.movie),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label: Text('Upcoming'),
                  icon: Icon(Icons.upcoming),
                ),
              ],
              selected: {_showUpcoming},
              onSelectionChanged: (selection) {
                _changeAnimeType(selection.first);
              },
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (animes.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: _isInitialLoading
                            ? const CircularProgressIndicator()
                            : _errorMessage != null
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _errorMessage!,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton(
                                        onPressed: _loadFirstPage,
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  )
                                : Text(
                                    _currentQuery.isNotEmpty
                                        ? 'No results for "$_currentQuery"'
                                        : 'No anime available.',
                                    textAlign: TextAlign.center,
                                  ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(8),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return AnimeCard(
                              anime: animes[index],
                            );
                          },
                          childCount: animes.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                        ),
                      ),
                    ),

                  if (_isLoading && animes.isNotEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
