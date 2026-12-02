import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants.dart';
import '../models/itunes_model.dart';
import '../viewmodels/music_viewmodel.dart';
import 'music_detail_screen.dart';

class MusicListScreen extends StatefulWidget {
  const MusicListScreen({super.key});

  @override
  State<MusicListScreen> createState() => _MusicListScreenState();
}

class _MusicListScreenState extends State<MusicListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    if (value.trim().isNotEmpty) {
      context.read<MusicViewModel>().fetchMusic(value.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final bool isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: AppConstants.searchHint,
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                style: const TextStyle(fontSize: 18),
                onSubmitted: _onSearch,
              )
            : const Text(AppConstants.appTitle),
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: Consumer<MusicViewModel>(
        builder: (context, viewModel, child) {
          // Only show full screen loader if we don't have data yet
          if (viewModel.state == MusicState.loading && viewModel.tracks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.state == MusicState.error && viewModel.tracks.isEmpty) {
            return _buildCenteredMessage(
              context,
              icon: Icons.error_outline,
              title: AppConstants.errorTitle,
              message: viewModel.errorMessage,
              onRetry: () => viewModel.fetchMusic(
                viewModel.currentSearchTerm.isEmpty
                    ? AppConstants.defaultSearchTerm
                    : viewModel.currentSearchTerm,
              ),
            );
          }

          if (viewModel.state == MusicState.empty) {
            return _buildCenteredMessage(
              context,
              icon: Icons.music_off_outlined,
              title: AppConstants.noMusicFound,
              message: AppConstants.trySearchAgain,
              onRetry: () => viewModel.fetchMusic(
                viewModel.currentSearchTerm.isEmpty
                    ? AppConstants.defaultSearchTerm
                    : viewModel.currentSearchTerm,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => viewModel.fetchMusic(
              viewModel.currentSearchTerm.isEmpty
                  ? AppConstants.defaultSearchTerm
                  : viewModel.currentSearchTerm,
            ),
            child: isTablet
                ? GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 500,
                      mainAxisExtent: 110,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: viewModel.tracks.length,
                    itemBuilder: (context, index) => _MusicListItem(track: viewModel.tracks[index]),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: viewModel.tracks.length,
                    itemBuilder: (context, index) => _MusicListItem(track: viewModel.tracks[index]),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildCenteredMessage(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    VoidCallback? onRetry,
  }) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: width * 0.2, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(AppConstants.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MusicListItem extends StatelessWidget {
  final MusicTrack track;

  const _MusicListItem({required this.track});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Hero(
          tag: 'artwork_${track.trackId}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: track.artworkUrl30 ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[300],
                child: const Icon(Icons.music_note),
              ),
              errorWidget: (context, url, error) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[300],
                child: const Icon(Icons.error),
              ),
            ),
          ),
        ),
        title: Text(
          track.trackName ?? 'Unknown Track',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              track.artistName ?? 'Unknown Artist',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 2),
            Text(
              track.primaryGenreName ?? 'General',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MusicDetailScreen(track: track),
            ),
          );
        },
      ),
    );
  }
}
