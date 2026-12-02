import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/itunes_model.dart';
import '../core/constants.dart';
import 'package:intl/intl.dart';

class MusicDetailScreen extends StatelessWidget {
  final MusicTrack track;

  const MusicDetailScreen({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;
    final textScaler = MediaQuery.textScalerOf(context);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: screenWidth,
            pinned: true,
            stretch: true,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.surface.withOpacity(0.5),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            backgroundColor: theme.colorScheme.surface,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'artwork_${track.trackId}',
                child: CachedNetworkImage(
                  imageUrl: track.artworkUrl100?.replaceAll('100x100', '600x600') ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Icon(Icons.music_note, size: screenWidth * 0.2),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.trackName ?? AppConstants.unknownTrack,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: textScaler.scale(24),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    track.artistName ?? AppConstants.unknownArtist,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: textScaler.scale(18),
                    ),
                  ),
                  const Divider(height: 32),
                  _buildSectionTitle(context, AppConstants.trackDetails),
                  
                  // Displaying the 14 key/value pairs as required
                  _buildInfoRow(context, AppConstants.wrapperType, track.wrapperType),
                  _buildInfoRow(context, AppConstants.kind, track.kind),
                  _buildInfoRow(context, AppConstants.artistId, track.artistId?.toString()),
                  _buildInfoRow(context, AppConstants.collectionId, track.collectionId?.toString()),
                  _buildInfoRow(context, AppConstants.trackId, track.trackId?.toString()),
                  _buildInfoRow(context, AppConstants.artistName, track.artistName),
                  _buildInfoRow(context, AppConstants.collectionName, track.collectionName),
                  _buildInfoRow(context, AppConstants.trackName, track.trackName),
                  _buildInfoRow(context, AppConstants.collectionCensoredName, track.collectionCensoredName),
                  _buildInfoRow(context, AppConstants.trackCensoredName, track.trackCensoredName),
                  _buildInfoRow(context, AppConstants.artistViewUrl, track.artistViewUrl),
                  _buildInfoRow(context, AppConstants.collectionViewUrl, track.collectionViewUrl),
                  _buildInfoRow(context, AppConstants.trackViewUrl, track.trackViewUrl),
                  _buildInfoRow(context, AppConstants.previewUrl, track.previewUrl),

                  // 15. longDescription
                  if (track.longDescription != null) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle(context, AppConstants.longDescription),
                    Text(
                      track.longDescription!,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ],
                  SizedBox(height: screenHeight * 0.05),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.secondary,
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String? value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value ?? AppConstants.notAvailable,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
