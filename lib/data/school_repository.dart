import '../models/school.dart';

abstract class SchoolRepository {
  Future<List<School>> getSchools();

  Future<School> addSchool({
    required String name,
    required String location,
    int boys = 0,
    int girls = 0,
  });
}

/// Fake schools for the prototype. Only St. Paul's Gachororo has its
/// details filled in (the figures are the ones in your design); the others
/// show "Not added yet" until a real source for these details exists.
class MockSchoolRepository implements SchoolRepository {
  final List<School> _schools = [
    const School(
      id: 'sc1',
      name: "St. Paul's Gachororo",
      location: 'Juja',
      totalStudents: 993,
      boys: 504,
      girls: 489,
    ),
    const School(id: 'sc2', name: 'Maua Primary'),
    const School(id: 'sc3', name: 'KU Primary'),
    const School(id: 'sc4', name: 'Kiwanja Primary'),
    const School(id: 'sc5', name: 'Mathare Primary'),
    const School(id: 'sc6', name: 'Githurai Primary'),
  ];

  @override
  Future<List<School>> getSchools() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<School>.of(_schools);
  }

  @override
  Future<School> addSchool({
    required String name,
    required String location,
    int boys = 0,
    int girls = 0,
  }) async {
    final school = School(
      id: 'sc${_schools.length + 1}',
      name: name,
      location: location,
      totalStudents: boys + girls,
      boys: boys,
      girls: girls,
    );
    _schools.add(school);
    return school;
  }
}