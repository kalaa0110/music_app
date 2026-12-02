import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:music_app/models/itunes_model.dart';
import 'package:music_app/repositories/music_repository.dart';
import 'package:music_app/viewmodels/music_viewmodel.dart';

class MockMusicRepository extends Mock implements MusicRepository {}

void main() {
  late MusicViewModel viewModel;
  late MockMusicRepository mockRepository;

  setUp(() {
    mockRepository = MockMusicRepository();
    viewModel = MusicViewModel(mockRepository);
  });

  group('MusicViewModel Tests', () {
    const searchTerm = 'Beatles';

    test('initial state is initial', () {
      expect(viewModel.state, MusicState.initial);
      expect(viewModel.tracks, isEmpty);
    });

    test('fetchMusic sets loaded state when repository returns data', () async {
      final mockTracks = [
        MusicTrack(trackId: 1, trackName: 'Song 1', artistName: 'Artist 1'),
      ];
      
      when(() => mockRepository.searchTracks(searchTerm))
          .thenAnswer((_) async => mockTracks);

      final future = viewModel.fetchMusic(searchTerm);
      
      expect(viewModel.state, MusicState.loading);
      
      await future;

      expect(viewModel.state, MusicState.loaded);
      expect(viewModel.tracks, mockTracks);
    });

    test('fetchMusic sets empty state when repository returns no data', () async {
      when(() => mockRepository.searchTracks(searchTerm))
          .thenAnswer((_) async => []);

      await viewModel.fetchMusic(searchTerm);

      expect(viewModel.state, MusicState.empty);
      expect(viewModel.tracks, isEmpty);
    });

    test('fetchMusic sets error state when repository throws exception', () async {
      when(() => mockRepository.searchTracks(searchTerm))
          .thenThrow(Exception('Network Error'));

      await viewModel.fetchMusic(searchTerm);

      expect(viewModel.state, MusicState.error);
      expect(viewModel.errorMessage, 'Network Error');
    });

    test('fetchMusic ignores stale results if search term changes', () async {
       when(() => mockRepository.searchTracks('Term 1'))
          .thenAnswer((_) async {
            await Future.delayed(const Duration(milliseconds: 100));
            return [MusicTrack(trackId: 1)];
          });
       when(() => mockRepository.searchTracks('Term 2'))
          .thenAnswer((_) async => [MusicTrack(trackId: 2)]);

       final firstSearch = viewModel.fetchMusic('Term 1');
       final secondSearch = viewModel.fetchMusic('Term 2');

       await firstSearch;
       await secondSearch;

       expect(viewModel.tracks.first.trackId, 2);
    });
  });
}
