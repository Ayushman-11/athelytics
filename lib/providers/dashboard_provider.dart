import 'package:flutter/material.dart';
import '../models/assessment_test.dart';
import '../models/athlete.dart';
import '../services/mock_athlete_service.dart';

class DashboardProvider with ChangeNotifier {
  bool _isLoading = true;
  Athlete? _currentAthlete;
  int _selectedIndex = 0;
  List<AssessmentTest> _allTests = [];

  final MockAthleteService _athleteService = MockAthleteService();

  bool get isLoading => _isLoading;
  Athlete? get currentAthlete => _currentAthlete;
  int get selectedIndex => _selectedIndex;

  List<AssessmentTest> get pendingTests {
    final now = DateTime.now();
    return _allTests.where((test) {
      if (test.lastTaken == null) return true;
      return now.difference(test.lastTaken!) > test.cooldown;
    }).toList();
  }

  Future<void> fetchDashboardData() async {
    _isLoading = true;
    notifyListeners();
    _currentAthlete = await _athleteService.getAthleteById(1);
    _allTests = [
      AssessmentTest(id: 'power_jump', icon: Icons.arrow_upward, title: 'Vertical Jump', category: 'Power', backgroundImageUrl: 'https://images.unsplash.com/photo-1574680096145-f844349f0409?auto=format&fit=crop&q=80&w=1169', duration: 5),
      AssessmentTest(id: 'agility_run', icon: Icons.sync_alt, title: 'Shuttle Run', category: 'Agility', backgroundImageUrl: 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&q=80&w=1170', duration: 10),
      AssessmentTest(id: 'core_situps', icon: Icons.fitness_center, title: 'Sit-ups', category: 'Core Strength', backgroundImageUrl: 'https://images.unsplash.com/photo-1599058917212-d750089bc07e?auto=format&fit=crop&q=80&w=1169', duration: 5, lastTaken: DateTime.now().subtract(const Duration(days: 8))),
      AssessmentTest(id: 'endurance_run', icon: Icons.directions_run, title: '800m Run', category: 'Endurance', backgroundImageUrl: 'https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?auto=format&fit=crop&q=80&w=1170', cooldown: const Duration(days: 14), duration: 15, lastTaken: DateTime.now().subtract(const Duration(days: 2))),
    ];
    _isLoading = false;
    notifyListeners();
  }

  void completeTest(String testId) {
    final testIndex = _allTests.indexWhere((test) => test.id == testId);
    if (testIndex != -1) {
      _allTests[testIndex].lastTaken = DateTime.now();
      notifyListeners();
    }
  }

  void changeNavIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}
