import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:music_app/screens/music_list_screen.dart';
import 'package:music_app/viewmodels/music_viewmodel.dart';
import 'package:music_app/models/itunes_model.dart';
import 'package:music_app/repositories/music_repository.dart';
import 'package:music_app/core/constants.dart';

class MockMusicRepository extends Mock implements MusicRepository {}

void main() {
  late MockMusicRepository mockRepository;
  late MusicViewModel viewModel;

  setUp(() {
    mockRepository = MockMusicRepository();
    viewModel = MusicViewModel(mockRepository);
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: ChangeNotifierProvider<MusicViewModel>.value(
        value: viewModel,
        child: const MusicListScreen(),
      ),
    );
  }

  group('MusicListScreen Widget Tests', () {
    testWidgets('shows loading indicator when state is loading', (tester) async {
      when(() => mockRepository.searchTracks(any())).thenAnswer(
        (_) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return [];
        },
      );

      await tester.pumpWidget(createWidgetUnderTest());
      
      // Use a non-awaited call to trigger the fetch
      viewModel.fetchMusic(AppConstants.defaultSearchTerm);

      // Rebuild to show loading state
      await tester.pump(); 

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      
      // Clean up the pending future
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('shows grid view on large screens when tracks are loaded', (tester) async {
      final mockTracks = List.generate(10, (i) => MusicTrack(trackId: i, trackName: 'Track $i'));
      
      when(() => mockRepository.searchTracks(any())).thenAnswer((_) async => mockTracks);

      // Set screen size to tablet width
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await viewModel.fetchMusic(AppConstants.defaultSearchTerm);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // Handle state change rebuild

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Track 0'), findsOneWidget);
    });

    testWidgets('shows error state with retry button', (tester) async {
      when(() => mockRepository.searchTracks(any())).thenThrow(Exception('Failed to load'));

      await viewModel.fetchMusic(AppConstants.defaultSearchTerm);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      expect(find.text(AppConstants.errorTitle), findsOneWidget);
      expect(find.text('Failed to load'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text(AppConstants.retry), findsOneWidget);
    });

    testWidgets('shows empty state when no tracks found', (tester) async {
      when(() => mockRepository.searchTracks(any())).thenAnswer((_) async => []);

      await viewModel.fetchMusic(AppConstants.defaultSearchTerm);
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      expect(find.text(AppConstants.noMusicFound), findsOneWidget);
    });
  });
}
