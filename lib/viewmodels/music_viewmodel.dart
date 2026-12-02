import 'package:flutter/material.dart';
import '../models/itunes_model.dart';
import '../repositories/music_repository.dart';

enum MusicState { initial, loading, loaded, empty, error }

class MusicViewModel extends ChangeNotifier {
  final MusicRepository _repository;
  
  MusicViewModel(this._repository);
  
  MusicState _state = MusicState.initial;
  MusicState get state => _state;

  List<MusicTrack> _tracks = [];
  List<MusicTrack> get tracks => _tracks;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  String? _currentSearchTerm;
  String get currentSearchTerm => _currentSearchTerm ?? '';

  Future<void> fetchMusic(String term) async {
    if (term.isEmpty) return;
    
    // Guard against overlapping searches for the same term if already loading
    if (_state == MusicState.loading && _currentSearchTerm == term) return;

    _currentSearchTerm = term;
    _state = MusicState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await _repository.searchTracks(term);
      
      // Check if the term has changed while we were waiting
      if (_currentSearchTerm != term) return;

      if (results.isNotEmpty) {
        _tracks = results;
        _state = MusicState.loaded;
      } else {
        _tracks = [];
        _state = MusicState.empty;
      }
    } catch (e) {
      if (_currentSearchTerm != term) return;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _state = MusicState.error;
    }
    notifyListeners();
  }
}
