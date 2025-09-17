import '../models/athlete.dart';

class MockAthleteService {
  static final List<Athlete> _athletes = [
    Athlete(id: 1, name: "Priya Singh", imageUrl: 'https://i.pravatar.cc/150?img=25'),
    Athlete(id: 2, name: "Rohan Sharma", imageUrl: 'https://i.pravatar.cc/150?img=12'),
    Athlete(id: 3, name: "Anika Reddy", imageUrl: 'https://i.pravatar.cc/150?img=32'),
  ];

  Future<Athlete> getAthleteById(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _athletes.firstWhere((athlete) => athlete.id == id, orElse: () => _athletes.first);
  }
}
