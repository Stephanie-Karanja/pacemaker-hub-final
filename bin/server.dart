import 'dart:async';
import 'dart:convert';
import 'dart:io';

class BackendDatabase {
  final File _file = File('backend_db.json');

  Map<String, dynamic> _data = {};

  Future<void> init() async {
    if (await _file.exists()) {
      try {
        final content = await _file.readAsString();
        _data = Map<String, dynamic>.from(jsonDecode(content) as Map);
      } catch (e) {
        print('Error reading backend_db.json: $e. Initializing seed data.');
        _seed();
        await save();
      }
    } else {
      _seed();
      await save();
    }
  }

  Future<void> save() async {
    await _file.writeAsString(const JsonEncoder.withIndent('  ').convert(_data));
  }

  void _seed() {
    _data = {
      'users': <Map<String, dynamic>>[
        {
          'id': 's1',
          'name': 'Admin',
          'email': 'admin@pacemaker.org',
          'password': 'super123',
          'phone': '0700 000 000',
          'role': 'super_coordinator',
          'school_id': null,
          'school_name': null,
          'cohort': null,
          'must_change_password': false,
          'is_active': true,
        },
        {
          'id': 'c1',
          'name': 'Judy',
          'email': 'judy@pacemaker.org',
          'password': 'coordinator123',
          'phone': '0711 111 111',
          'role': 'coordinator',
          'school_id': null,
          'school_name': null,
          'cohort': null,
          'must_change_password': false,
          'is_active': true,
        },
        {
          'id': 'v1',
          'name': 'Gift Lovet',
          'email': 'gift@pacemaker.org',
          'password': 'volunteer123',
          'phone': '0722 222 222',
          'role': 'volunteer',
          'school_id': 'sc1',
          'school_name': "St. Paul's Gachororo",
          'cohort': 2,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 4, Grade 5',
          'subjects': 'Mathematics, Science',
        },
        {
          'id': 'd1',
          'name': 'Glory Vivian',
          'email': 'glory@pacemaker.org',
          'password': 'password123',
          'phone': '0700 000 001',
          'role': 'volunteer',
          'school_id': 'sc1',
          'school_name': "St. Paul's Gachororo",
          'cohort': 2,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 5, Grade 8',
          'subjects': 'Creative Arts, Pre-Technical Studies',
        },
        {
          'id': 'd2',
          'name': 'Abigael Wanjiku',
          'email': 'abigael@pacemaker.org',
          'password': 'password123',
          'phone': '0700 000 002',
          'role': 'volunteer',
          'school_id': 'sc1',
          'school_name': "St. Paul's Gachororo",
          'cohort': 1,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 3',
          'subjects': 'English Language Activities',
        },
        {
          'id': 'd3',
          'name': 'Mirriam',
          'email': 'mirriam@pacemaker.org',
          'password': 'password123',
          'phone': '0700 000 003',
          'role': 'volunteer',
          'school_id': 'sc1',
          'school_name': "St. Paul's Gachororo",
          'cohort': 1,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 4, Grade 5',
          'subjects': 'English, Kiswahili',
        },
        {
          'id': 'd4',
          'name': 'Clariss',
          'email': 'clariss@pacemaker.org',
          'password': 'password123',
          'phone': '0700 000 004',
          'role': 'volunteer',
          'school_id': 'sc4',
          'school_name': 'Kiwanja Primary',
          'cohort': 2,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 6',
          'subjects': 'Mathematics',
        },
        {
          'id': 'd5',
          'name': 'Aida',
          'email': 'aida@pacemaker.org',
          'password': 'password123',
          'phone': '0700 000 005',
          'role': 'volunteer',
          'school_id': 'sc5',
          'school_name': 'Mathare Primary',
          'cohort': 1,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 2, Grade 3',
          'subjects': 'Mathematical Activities',
        },
        {
          'id': 'd6',
          'name': 'Natasha',
          'email': 'natasha@pacemaker.org',
          'password': 'password123',
          'phone': '0700 000 006',
          'role': 'volunteer',
          'school_id': 'sc6',
          'school_name': 'Githurai Primary',
          'cohort': 2,
          'must_change_password': false,
          'is_active': true,
          'classes': 'Grade 7',
          'subjects': 'Integrated Science',
        },
      ],
      'schools': <Map<String, dynamic>>[
        {
          'id': 'sc1',
          'name': "St. Paul's Gachororo",
          'location': 'Juja',
          'total_students': 993,
          'boys': 504,
          'girls': 489,
        },
        {'id': 'sc2', 'name': 'Maua Primary', 'location': 'Maua', 'total_students': 0, 'boys': 0, 'girls': 0},
        {'id': 'sc3', 'name': 'KU Primary', 'location': 'Kenyatta University', 'total_students': 0, 'boys': 0, 'girls': 0},
        {'id': 'sc4', 'name': 'Kiwanja Primary', 'location': 'Kasarani', 'total_students': 0, 'boys': 0, 'girls': 0},
        {'id': 'sc5', 'name': 'Mathare Primary', 'location': 'Mathare', 'total_students': 0, 'boys': 0, 'girls': 0},
        {'id': 'sc6', 'name': 'Githurai Primary', 'location': 'Githurai', 'total_students': 0, 'boys': 0, 'girls': 0},
      ],
      'attendance': <String, dynamic>{},
      'learners': <String, dynamic>{
        'd1': <Map<String, dynamic>>[
          {'id': 'dl1', 'name': 'Maurice Kameme', 'gender': 'Boy', 'level': 'Letter level'},
          {'id': 'dl2', 'name': 'David King', 'gender': 'Boy', 'level': 'Word level'},
          {'id': 'dl3', 'name': 'Juliet Ajiema', 'gender': 'Girl', 'level': 'Beginner'},
          {'id': 'dl4', 'name': 'Daniel Otieno', 'gender': 'Boy', 'level': 'Paragraph'},
          {'id': 'dl5', 'name': 'Moses Chweya', 'gender': 'Boy', 'level': 'Story'},
        ],
        'd2': <Map<String, dynamic>>[
          {'id': 'dl6', 'name': 'Winrose Abigael', 'gender': 'Girl', 'level': 'Letter level'},
          {'id': 'dl7', 'name': 'Martha Ojiro', 'gender': 'Girl', 'level': 'Word level'},
          {'id': 'dl8', 'name': 'John Ndungu', 'gender': 'Boy', 'level': 'Beginner'},
          {'id': 'dl9', 'name': 'Margaret Simiyu', 'gender': 'Girl', 'level': 'Paragraph'},
        ],
      },
      'sessions': <String, dynamic>{},
      'announcements': <Map<String, dynamic>>[
        {
          'id': 'a2',
          'sender_id': 'c1',
          'sender_name': 'Judy',
          'message': "Bi-Weekly Training this Friday 9:00 AM at Memorial Park. Don't be late",
          'type': 'coordinator',
          'audience': 'Everyone',
          'status': 'sent',
          'sent_at': DateTime(2026, 7, 27, 7, 30).toUtc().toIso8601String(),
          'created_at': DateTime(2026, 7, 27, 7, 30).toUtc().toIso8601String(),
          'read_by': <String>[],
        },
        {
          'id': 'a1',
          'sender_id': 'c1',
          'sender_name': 'Judy',
          'message': 'Share pictures of you in your TaRL camps',
          'type': 'coordinator',
          'audience': 'Everyone',
          'status': 'sent',
          'sent_at': DateTime(2026, 7, 25, 13, 30).toUtc().toIso8601String(),
          'created_at': DateTime(2026, 7, 25, 13, 30).toUtc().toIso8601String(),
          'read_by': <String>[],
        },
      ],
      'saved_plans': <String, dynamic>{},
    };
    _seedSessions();
    _seedAttendance();
  }

  void _seedSessions() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final learnerIdsD1 = ['dl1', 'dl2', 'dl3', 'dl4', 'dl5'];
    final sessionsD1 = <Map<String, dynamic>>[];
    const mauriceAttendance = [false, true, true, true, true, false, true, true, false];
    
    for (var n = 1; n <= 9; n++) {
      final sDate = today.subtract(Duration(days: (9 - n + 1) * 7));
      final attMap = <String, bool>{};
      final progMap = <String, String>{};
      final notesMap = <String, String>{};
      
      for (var i = 0; i < learnerIdsD1.length; i++) {
        final id = learnerIdsD1[i];
        final present = id == 'dl1' ? mauriceAttendance[n - 1] : (i * 3 + n * 5) % 7 != 0;
        attMap[id] = present;
        if (present && n >= 3) {
          final pick = (n + i) % 3;
          if (pick == 0) progMap[id] = 'Improving';
          if (pick == 1) progMap[id] = 'No change';
        }
      }
      if (n == 5) {
        progMap['dl1'] = 'Improving';
        notesMap['dl1'] = 'Knows 18 letters now';
      }
      if (n == 8) {
        progMap['dl1'] = 'Improving';
        notesMap['dl1'] = 'Read three simple words aloud';
      }
      
      sessionsD1.add({
        'number': n,
        'date': sDate.toUtc().toIso8601String(),
        'attendance': attMap,
        'progress': progMap,
        'notes': notesMap,
      });
    }

    final sMap = Map<String, dynamic>.from(_data['sessions'] as Map? ?? {});
    sMap['d1'] = sessionsD1;
    _data['sessions'] = sMap;
  }

  void _seedAttendance() {
    const demoIds = ['v1', 'd1', 'd2', 'd3', 'd4', 'd5', 'd6'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final monday = today.subtract(Duration(days: today.weekday - DateTime.monday));
    final att = Map<String, dynamic>.from(_data['attendance'] as Map? ?? {});

    for (var i = 0; i < demoIds.length; i++) {
      final userAtt = <String, dynamic>{};
      for (var day = 0; day < 5; day++) {
        final date = DateTime(monday.year, monday.month, monday.day + day);
        if (!date.isBefore(today)) continue;
        if ((i + day) % 5 == 3) continue;

        final key = '${date.year}-${date.month}-${date.day}';
        final inMins = (i * 7 + day * 11) % 40;
        final outMins = (i * 13 + day * 5) % 90;
        userAtt[key] = {
          'check_in': DateTime(date.year, date.month, date.day, 8, inMins).toUtc().toIso8601String(),
          'check_out': DateTime(date.year, date.month, date.day, 15, outMins).toUtc().toIso8601String(),
        };
      }
      att[demoIds[i]] = userAtt;
    }
    _data['attendance'] = att;
  }

  List<Map<String, dynamic>> get users =>
      List<Map<String, dynamic>>.from((_data['users'] as List? ?? []).map((x) => Map<String, dynamic>.from(x as Map)));

  List<Map<String, dynamic>> get schools =>
      List<Map<String, dynamic>>.from((_data['schools'] as List? ?? []).map((x) => Map<String, dynamic>.from(x as Map)));

  Map<String, dynamic> get attendance =>
      Map<String, dynamic>.from(_data['attendance'] as Map? ?? {});

  Map<String, dynamic> get learners =>
      Map<String, dynamic>.from(_data['learners'] as Map? ?? {});

  Map<String, dynamic> get sessions =>
      Map<String, dynamic>.from(_data['sessions'] as Map? ?? {});

  List<Map<String, dynamic>> get announcements =>
      List<Map<String, dynamic>>.from((_data['announcements'] as List? ?? []).map((x) => Map<String, dynamic>.from(x as Map)));

  Map<String, dynamic> get savedPlans =>
      Map<String, dynamic>.from(_data['saved_plans'] as Map? ?? {});

  void setAnnouncements(List<Map<String, dynamic>> list) {
    _data['announcements'] = list;
  }
}

void main() async {
  final db = BackendDatabase();
  await db.init();

  Timer.periodic(const Duration(seconds: 15), (_) async {
    final now = DateTime.now().toUtc();
    var changed = false;
    final list = db.announcements;
    for (final a in list) {
      if (a['status'] == 'scheduled') {
        final sendAtStr = a['send_at'] as String?;
        if (sendAtStr != null) {
          final sendAt = DateTime.parse(sendAtStr).toUtc();
          if (!now.isBefore(sendAt)) {
            a['status'] = 'sent';
            a['sent_at'] = now.toIso8601String();
            changed = true;
            print('[Scheduler] Scheduled announcement "${a['id']}" delivered at $now');
          }
        }
      }
    }
    if (changed) {
      db.setAnnouncements(list);
      await db.save();
    }
  });

  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('Pacemaker Hub Backend Server running on http://${server.address.host}:${server.port}');

  await for (HttpRequest request in server) {
    _handleRequest(request, db);
  }
}

Future<void> _handleRequest(HttpRequest req, BackendDatabase db) async {
  final res = req.response;
  res.headers.add('Access-Control-Allow-Origin', '*');
  res.headers.add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.headers.add('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method == 'OPTIONS') {
    res.statusCode = HttpStatus.ok;
    await res.close();
    return;
  }

  final path = req.uri.path;
  final method = req.method;

  try {
    // --- Auth Routes ---
    if (method == 'POST' && path == '/api/auth/login') {
      final body = await _readJson(req);
      final email = (body['email'] ?? '').toString().trim().toLowerCase();
      final password = (body['password'] ?? '').toString();

      final users = db.users;
      final match = users.where((u) =>
          (u['email'] as String? ?? '').toLowerCase() == email && u['password'] == password);

      if (match.isEmpty) {
        _json(res, {'error': 'Wrong email or password. Try again.'}, status: HttpStatus.unauthorized);
        return;
      }
      final user = match.first;
      if (user['is_active'] == false) {
        _json(res, {'error': 'This account has been deactivated.'}, status: HttpStatus.forbidden);
        return;
      }
      _json(res, user);
      return;
    }

    if (method == 'POST' && path == '/api/auth/change-password') {
      final body = await _readJson(req);
      final userId = body['userId'] as String?;
      final newPassword = body['newPassword'] as String?;

      if (userId == null || newPassword == null || newPassword.length < 8) {
        _json(res, {'error': 'Password must be at least 8 characters.'}, status: HttpStatus.badRequest);
        return;
      }

      final users = db.users;
      final index = users.indexWhere((u) => u['id'] == userId);
      if (index == -1) {
        _json(res, {'error': 'Account not found.'}, status: HttpStatus.notFound);
        return;
      }

      users[index]['password'] = newPassword;
      users[index]['must_change_password'] = false;
      await db.save();
      _json(res, users[index]);
      return;
    }

    // --- Schools Routes ---
    if (method == 'GET' && path == '/api/schools') {
      final schools = db.schools;
      final users = db.users;
      final learnersMap = db.learners;

      final result = schools.map((s) {
        final schoolName = (s['name'] ?? '') as String;
        final schoolVolunteers = users.where((u) => u['role'] == 'volunteer' && u['school_name'] == schoolName).toList();
        final volCount = schoolVolunteers.length;
        
        var learnerCount = 0;
        var tarlBoys = 0;
        var tarlGirls = 0;

        for (final v in schoolVolunteers) {
          final vId = v['id'] as String;
          final vLearners = (learnersMap[vId] as List?) ?? [];
          learnerCount += vLearners.length;
          for (final l in vLearners) {
            final lMap = Map<String, dynamic>.from(l as Map);
            if (lMap['gender'] == 'Boy') tarlBoys++;
            if (lMap['gender'] == 'Girl') tarlGirls++;
          }
        }

        final Map<String, dynamic> schoolItem = Map<String, dynamic>.from(s);
        schoolItem['volunteer_count'] = volCount;
        schoolItem['learner_count'] = learnerCount;
        schoolItem['tarl_boys'] = tarlBoys;
        schoolItem['tarl_girls'] = tarlGirls;
        return schoolItem;
      }).toList();

      _json(res, result);
      return;
    }

    if (method == 'POST' && path == '/api/schools') {
      final body = await _readJson(req);
      final name = (body['name'] ?? '').toString().trim();
      final location = (body['location'] ?? '').toString().trim();
      final totalStudents = (body['total_students'] ?? 0) as int;
      final boys = (body['boys'] ?? 0) as int;
      final girls = (body['girls'] ?? 0) as int;

      if (name.isEmpty) {
        _json(res, {'error': 'School name is required.'}, status: HttpStatus.badRequest);
        return;
      }

      final schools = db.schools;
      if (schools.any((s) => (s['name'] as String? ?? '').toLowerCase() == name.toLowerCase())) {
        _json(res, {'error': 'A school with this name already exists.'}, status: HttpStatus.badRequest);
        return;
      }

      final newSchool = <String, dynamic>{
        'id': 'sc${schools.length + 1}',
        'name': name,
        'location': location,
        'total_students': totalStudents,
        'boys': boys,
        'girls': girls,
      };
      schools.add(newSchool);
      await db.save();
      _json(res, newSchool);
      return;
    }

    if (method == 'PUT' && path.startsWith('/api/schools/') && path.endsWith('/counts')) {
      final parts = path.split('/');
      final schoolId = parts[3];
      final body = await _readJson(req);
      final boys = (body['boys'] ?? 0) as int;
      final girls = (body['girls'] ?? 0) as int;

      final schools = db.schools;
      final index = schools.indexWhere((s) => s['id'] == schoolId);
      if (index == -1) {
        _json(res, {'error': 'School not found'}, status: HttpStatus.notFound);
        return;
      }

      schools[index]['boys'] = boys;
      schools[index]['girls'] = girls;
      schools[index]['total_students'] = boys + girls;
      await db.save();
      _json(res, schools[index]);
      return;
    }

    // --- Volunteers Routes ---
    if (method == 'GET' && path == '/api/volunteers') {
      final users = db.users.where((u) => u['role'] == 'volunteer').toList();
      _json(res, users);
      return;
    }

    if (method == 'POST' && path == '/api/volunteers') {
      final body = await _readJson(req);
      final name = (body['name'] ?? '').toString().trim();
      final email = (body['email'] ?? '').toString().trim().toLowerCase();
      final phone = (body['phone'] ?? '').toString().trim();
      final schoolName = (body['school_name'] ?? '').toString().trim();
      final schoolId = body['school_id'] as String?;
      final cohort = body['cohort'] as int?;
      final tempPassword = (body['temporary_password'] ?? '').toString();

      if (name.isEmpty || email.isEmpty || tempPassword.length < 6 || cohort == null || schoolName.isEmpty) {
        _json(res, {'error': 'All fields are required and password must be >= 6 chars.'}, status: HttpStatus.badRequest);
        return;
      }

      final users = db.users;
      if (users.any((u) => (u['email'] as String? ?? '').toLowerCase() == email)) {
        _json(res, {'error': 'An account with this email already exists.'}, status: HttpStatus.badRequest);
        return;
      }

      final newVol = <String, dynamic>{
        'id': 'v${users.length + 1}',
        'name': name,
        'email': email,
        'phone': phone,
        'role': 'volunteer',
        'school_id': schoolId,
        'school_name': schoolName,
        'cohort': cohort,
        'password': tempPassword,
        'must_change_password': true,
        'is_active': true,
        'classes': '',
        'subjects': '',
      };
      users.add(newVol);
      await db.save();
      _json(res, newVol);
      return;
    }

    if (method == 'PUT' && path.startsWith('/api/volunteers/') && path.endsWith('/school')) {
      final parts = path.split('/');
      final volId = parts[3];
      final body = await _readJson(req);
      final newSchoolName = body['school_name'] as String?;
      final newSchoolId = body['school_id'] as String?;

      final users = db.users;
      final index = users.indexWhere((u) => u['id'] == volId);
      if (index == -1) {
        _json(res, {'error': 'Volunteer not found.'}, status: HttpStatus.notFound);
        return;
      }

      users[index]['school_name'] = newSchoolName;
      users[index]['school_id'] = newSchoolId;
      await db.save();
      _json(res, users[index]);
      return;
    }

    if (method == 'PUT' && path.startsWith('/api/volunteers/') && path.endsWith('/status')) {
      final parts = path.split('/');
      final volId = parts[3];
      final body = await _readJson(req);
      final isActive = body['is_active'] as bool?;

      final users = db.users;
      final index = users.indexWhere((u) => u['id'] == volId);
      if (index == -1) {
        _json(res, {'error': 'Volunteer not found.'}, status: HttpStatus.notFound);
        return;
      }

      users[index]['is_active'] = isActive ?? true;
      await db.save();
      _json(res, users[index]);
      return;
    }

    // --- Coordinators Routes ---
    if (method == 'GET' && path == '/api/coordinators') {
      final users = db.users.where((u) => u['role'] == 'coordinator').toList();
      _json(res, users);
      return;
    }

    if (method == 'POST' && path == '/api/coordinators') {
      final body = await _readJson(req);
      final name = (body['name'] ?? '').toString().trim();
      final email = (body['email'] ?? '').toString().trim().toLowerCase();
      final phone = (body['phone'] ?? '').toString().trim();
      final tempPassword = (body['temporary_password'] ?? '').toString();

      if (name.isEmpty || email.isEmpty || tempPassword.length < 6) {
        _json(res, {'error': 'Name, email, and password (>= 6 chars) are required.'}, status: HttpStatus.badRequest);
        return;
      }

      final users = db.users;
      if (users.any((u) => (u['email'] as String? ?? '').toLowerCase() == email)) {
        _json(res, {'error': 'An account with this email already exists.'}, status: HttpStatus.badRequest);
        return;
      }

      final newCoord = <String, dynamic>{
        'id': 'c${users.length + 1}',
        'name': name,
        'email': email,
        'phone': phone,
        'role': 'coordinator',
        'school_id': null,
        'school_name': null,
        'cohort': null,
        'password': tempPassword,
        'must_change_password': true,
        'is_active': true,
      };
      users.add(newCoord);
      await db.save();
      _json(res, newCoord);
      return;
    }

    // --- Profile Routes ---
    if (method == 'GET' && path.startsWith('/api/profile/')) {
      final userId = path.substring('/api/profile/'.length);
      final users = db.users;
      final match = users.where((u) => u['id'] == userId);
      if (match.isEmpty) {
        _json(res, {'phone': '', 'classes': '', 'subjects': '', 'boys': 0, 'girls': 0});
        return;
      }
      final user = match.first;
      final schoolName = user['school_name'] as String?;
      var boys = 0;
      var girls = 0;
      if (schoolName != null) {
        final schoolMatch = db.schools.where((s) => s['name'] == schoolName);
        if (schoolMatch.isNotEmpty) {
          boys = (schoolMatch.first['boys'] ?? 0) as int;
          girls = (schoolMatch.first['girls'] ?? 0) as int;
        }
      }
      _json(res, {
        'phone': user['phone'] ?? '',
        'classes': user['classes'] ?? '',
        'subjects': user['subjects'] ?? '',
        'boys': boys,
        'girls': girls,
      });
      return;
    }

    if (method == 'PUT' && path.startsWith('/api/profile/')) {
      final userId = path.substring('/api/profile/'.length);
      final body = await _readJson(req);

      final users = db.users;
      final index = users.indexWhere((u) => u['id'] == userId);
      if (index == -1) {
        _json(res, {'error': 'User not found.'}, status: HttpStatus.notFound);
        return;
      }

      users[index]['phone'] = body['phone'] ?? users[index]['phone'];
      users[index]['classes'] = body['classes'] ?? users[index]['classes'];
      users[index]['subjects'] = body['subjects'] ?? users[index]['subjects'];

      final schoolName = users[index]['school_name'] as String?;
      if (schoolName != null && (body['boys'] != null || body['girls'] != null)) {
        final schools = db.schools;
        final sIdx = schools.indexWhere((s) => s['name'] == schoolName);
        if (sIdx != -1) {
          final b = (body['boys'] ?? schools[sIdx]['boys']) as int;
          final g = (body['girls'] ?? schools[sIdx]['girls']) as int;
          schools[sIdx]['boys'] = b;
          schools[sIdx]['girls'] = g;
          schools[sIdx]['total_students'] = b + g;
        }
      }

      await db.save();
      _json(res, {'success': true});
      return;
    }

    // --- Attendance Routes ---
    if (method == 'GET' && path.startsWith('/api/attendance/today/')) {
      final userId = path.substring('/api/attendance/today/'.length);
      final now = DateTime.now().toUtc();
      final key = '${now.year}-${now.month}-${now.day}';

      final userAtt = (db.attendance[userId] as Map?) ?? {};
      final record = userAtt[key] as Map?;

      _json(res, {
        'check_in': record?['check_in'],
        'check_out': record?['check_out'],
      });
      return;
    }

    if (method == 'POST' && path == '/api/attendance/check-in') {
      final body = await _readJson(req);
      final userId = body['userId'] as String;
      final now = DateTime.now().toUtc();
      final key = '${now.year}-${now.month}-${now.day}';

      final attMap = db.attendance;
      final userAtt = Map<String, dynamic>.from((attMap[userId] as Map?) ?? {});

      if (userAtt[key] != null && (userAtt[key] as Map)['check_in'] != null) {
        _json(res, {'error': 'Already checked in today.'}, status: HttpStatus.badRequest);
        return;
      }

      final record = <String, dynamic>{
        'check_in': now.toIso8601String(),
        'check_out': null,
      };
      userAtt[key] = record;
      attMap[userId] = userAtt;
      await db.save();
      _json(res, record);
      return;
    }

    if (method == 'POST' && path == '/api/attendance/check-out') {
      final body = await _readJson(req);
      final userId = body['userId'] as String;
      final now = DateTime.now().toUtc();
      final key = '${now.year}-${now.month}-${now.day}';

      final attMap = db.attendance;
      final userAtt = Map<String, dynamic>.from((attMap[userId] as Map?) ?? {});
      final current = userAtt[key] as Map?;

      if (current == null || current['check_in'] == null) {
        _json(res, {'error': 'Cannot check out before checking in.'}, status: HttpStatus.badRequest);
        return;
      }

      final updatedRecord = Map<String, dynamic>.from(current);
      updatedRecord['check_out'] = now.toIso8601String();
      userAtt[key] = updatedRecord;
      attMap[userId] = userAtt;
      await db.save();
      _json(res, updatedRecord);
      return;
    }

    if (method == 'GET' && path == '/api/attendance/week') {
      final userId = req.uri.queryParameters['userId'];
      final weekStartStr = req.uri.queryParameters['weekStart'];

      if (userId == null || weekStartStr == null) {
        _json(res, {'error': 'Missing userId or weekStart.'}, status: HttpStatus.badRequest);
        return;
      }

      final weekStart = DateTime.parse(weekStartStr);
      final userAtt = (db.attendance[userId] as Map?) ?? {};

      final days = <Map<String, dynamic>>[];
      for (var i = 0; i < 5; i++) {
        final d = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
        final key = '${d.year}-${d.month}-${d.day}';
        final rec = userAtt[key] as Map?;
        days.add({
          'date': d.toIso8601String(),
          'check_in': rec?['check_in'],
          'check_out': rec?['check_out'],
        });
      }
      _json(res, days);
      return;
    }

    // --- TaRL & Learners Routes ---
    if (method == 'GET' && path.startsWith('/api/learners/')) {
      final userId = path.substring('/api/learners/'.length);
      final list = (db.learners[userId] as List?) ?? [];
      _json(res, list);
      return;
    }

    if (method == 'POST' && path == '/api/learners') {
      final body = await _readJson(req);
      final userId = body['userId'] as String;
      final newLearners = List<Map<String, dynamic>>.from((body['learners'] as List).map((x) => Map<String, dynamic>.from(x as Map)));

      final learnersMap = db.learners;
      final userList = List<Map<String, dynamic>>.from(((learnersMap[userId] as List?) ?? []).map((x) => Map<String, dynamic>.from(x as Map)));

      var nextId = userList.length + 1;
      for (final l in newLearners) {
        userList.add({
          'id': 'l_${userId}_${nextId++}',
          'name': l['name'],
          'gender': l['gender'],
          'level': l['level'],
        });
      }

      learnersMap[userId] = userList;
      await db.save();
      _json(res, userList);
      return;
    }

    if (method == 'GET' && path.startsWith('/api/tarl/progress/school/')) {
      final schoolName = Uri.decodeComponent(path.substring('/api/tarl/progress/school/'.length));
      final volunteersAtSchool = db.users.where((u) => u['role'] == 'volunteer' && u['school_name'] == schoolName);

      final result = <Map<String, dynamic>>[];
      final learnersMap = db.learners;

      for (final v in volunteersAtSchool) {
        final vId = v['id'] as String;
        final vName = v['name'] as String;
        final vLearners = (learnersMap[vId] as List?) ?? [];
        for (final l in vLearners) {
          result.add({
            'learner': l,
            'volunteer_id': vId,
            'volunteer_name': vName,
          });
        }
      }
      _json(res, result);
      return;
    }

    // --- Sessions Routes ---
    if (method == 'GET' && path.startsWith('/api/sessions/')) {
      final userId = path.substring('/api/sessions/'.length);
      final list = (db.sessions[userId] as List?) ?? [];
      _json(res, list);
      return;
    }

    if (method == 'POST' && path == '/api/sessions') {
      final body = await _readJson(req);
      final userId = body['userId'] as String;
      final newSessions = List<Map<String, dynamic>>.from((body['sessions'] as List).map((x) => Map<String, dynamic>.from(x as Map)));

      final sMap = db.sessions;
      sMap[userId] = newSessions;
      await db.save();
      _json(res, {'success': true});
      return;
    }

    if (method == 'GET' && path == '/api/tarl/progress/learner') {
      final vId = req.uri.queryParameters['volunteerId'];
      final lId = req.uri.queryParameters['learnerId'];

      if (vId == null || lId == null) {
        _json(res, {'error': 'Missing volunteerId or learnerId.'}, status: HttpStatus.badRequest);
        return;
      }

      final vSessions = List<Map<String, dynamic>>.from(((db.sessions[vId] as List?) ?? []).map((x) => Map<String, dynamic>.from(x as Map)));
      final result = <Map<String, dynamic>>[];

      for (final s in vSessions) {
        final attMap = s['attendance'] as Map?;
        final progMap = s['progress'] as Map?;
        final notesMap = s['notes'] as Map?;

        result.add({
          'number': s['number'],
          'date': s['date'],
          'present': attMap?[lId],
          'progress': progMap?[lId],
          'note': notesMap?[lId] ?? '',
        });
      }
      _json(res, result);
      return;
    }

    // --- Announcements Routes ---
    if (method == 'GET' && path == '/api/announcements') {
      final userId = req.uri.queryParameters['userId'];
      final all = db.announcements;

      if (userId == null) {
        _json(res, all);
        return;
      }

      final userMatch = db.users.where((u) => u['id'] == userId);
      final user = userMatch.isNotEmpty ? userMatch.first : null;
      final role = user?['role'] as String?;
      final cohort = user?['cohort'] as int?;

      final delivered = <Map<String, dynamic>>[];
      for (final a in all) {
        if (role == 'coordinator' || role == 'super_coordinator') {
          delivered.add(a);
        } else {
          if (a['status'] == 'sent') {
            final aud = a['audience'] as String;
            final matchCohort = aud == 'Everyone' ||
                (aud == 'Cohort 1' && cohort == 1) ||
                (aud == 'Cohort 2' && cohort == 2);
            if (matchCohort) delivered.add(a);
          }
        }
      }

      final list = delivered.map((a) {
        final readBy = List<String>.from((a['read_by'] as List?) ?? []);
        return {
          ...a,
          'is_read': readBy.contains(userId),
        };
      }).toList();

      list.sort((a, b) => (b['sent_at'] as String).compareTo(a['sent_at'] as String));
      _json(res, list);
      return;
    }

    if (method == 'POST' && path == '/api/announcements') {
      final body = await _readJson(req);
      final senderId = body['senderId'] as String;
      final message = (body['message'] ?? '').toString().trim();
      final audience = (body['audience'] ?? 'Everyone').toString();
      final type = (body['type'] ?? 'coordinator').toString();
      final sendAtStr = body['sendAt'] as String?;

      if (message.isEmpty || message.length > 500) {
        _json(res, {'error': 'Message must be between 1 and 500 characters.'}, status: HttpStatus.badRequest);
        return;
      }

      final senderMatch = db.users.where((u) => u['id'] == senderId);
      final senderName = senderMatch.isNotEmpty ? (senderMatch.first['name'] as String) : 'Admin';

      final now = DateTime.now().toUtc();
      DateTime? sendAt;
      if (sendAtStr != null) {
        sendAt = DateTime.parse(sendAtStr).toUtc();
      }

      final isScheduled = sendAt != null && sendAt.isAfter(now);

      final newA = <String, dynamic>{
        'id': 'a${db.announcements.length + 1}',
        'sender_id': senderId,
        'sender_name': senderName,
        'message': message,
        'type': type,
        'audience': audience,
        'status': isScheduled ? 'scheduled' : 'sent',
        'send_at': isScheduled ? sendAt.toIso8601String() : now.toIso8601String(),
        'sent_at': isScheduled ? sendAt.toIso8601String() : now.toIso8601String(),
        'created_at': now.toIso8601String(),
        'read_by': <String>[],
      };

      final list = db.announcements;
      list.add(newA);
      db.setAnnouncements(list);
      await db.save();
      _json(res, newA);
      return;
    }

    if (method == 'POST' && path == '/api/announcements/read-all') {
      final body = await _readJson(req);
      final userId = body['userId'] as String;

      final list = db.announcements;
      for (final a in list) {
        final readBy = List<String>.from((a['read_by'] as List?) ?? []);
        if (!readBy.contains(userId)) {
          readBy.add(userId);
          a['read_by'] = readBy;
        }
      }
      db.setAnnouncements(list);
      await db.save();
      _json(res, {'success': true});
      return;
    }

    // --- AI Teaching Assistant Routes ---
    if (method == 'POST' && path == '/api/assistant/tarl-plan') {
      final body = await _readJson(req);
      final context = body['context'] as Map<String, dynamic>?;
      final plan = _generateTarlPlan(context);
      _json(res, plan);
      return;
    }

    if (method == 'POST' && path == '/api/assistant/classroom-plan') {
      final body = await _readJson(req);
      final context = body['context'] as Map<String, dynamic>?;
      final request = body['request'] as Map<String, dynamic>?;
      final plan = _generateClassroomPlan(context, request);
      _json(res, plan);
      return;
    }

    if (method == 'POST' && path == '/api/assistant/chat') {
      final body = await _readJson(req);
      final history = List<Map<String, dynamic>>.from((body['history'] as List? ?? []).map((x) => Map<String, dynamic>.from(x as Map)));
      final response = _generateAiReply(history);
      _json(res, {'reply': response});
      return;
    }

    if (method == 'GET' && path.startsWith('/api/assistant/plans/')) {
      final userId = path.substring('/api/assistant/plans/'.length);
      final userPlans = (db.savedPlans[userId] as Map?) ?? {};
      _json(res, userPlans.values.toList());
      return;
    }

    if (method == 'POST' && path.startsWith('/api/assistant/plans/')) {
      final userId = path.substring('/api/assistant/plans/'.length);
      final plan = await _readJson(req);
      final key = plan['key'] as String;

      final userPlans = Map<String, dynamic>.from((db.savedPlans[userId] as Map?) ?? {});
      userPlans[key] = plan;
      final sPlans = db.savedPlans;
      sPlans[userId] = userPlans;
      await db.save();
      _json(res, {'success': true});
      return;
    }

    _json(res, {'error': 'Route not found: $method $path'}, status: HttpStatus.notFound);
  } catch (e, st) {
    print('Server Error: $e\n$st');
    _json(res, {'error': 'Internal server error'}, status: HttpStatus.internalServerError);
  }
}

Map<String, dynamic> _generateTarlPlan(Map<String, dynamic>? ctx) {
  final count = (ctx?['learnerCount'] ?? 0) as int;
  final byLevel = (ctx?['learnersByLevel'] as Map?) ?? {};
  
  final groupParts = <String>[];
  byLevel.forEach((level, lCount) {
    if ((lCount as int) > 0) groupParts.add('$lCount $level');
  });

  final groupLine = count == 0
      ? 'Enroll your learners so I can tailor the groups to their levels'
      : 'Your groups: ${groupParts.join(', ')}';

  final now = DateTime.now();
  final monday = now.subtract(Duration(days: now.weekday - DateTime.monday));

  return {
    'key': 'tarl_${monday.year}_${monday.month}_${monday.day}',
    'type': 'tarl',
    'week_start': monday.toIso8601String(),
    'days': [
      {
        'label': 'Monday',
        'title': 'Letters and sounds',
        'activities': [
          groupLine,
          'Match letters to their sounds with picture cards (10 min)',
          'Sing the alphabet song and point to each letter',
          'Trace letters in a sand tray or on the board',
        ],
      },
      {
        'label': 'Tuesday',
        'title': 'Building words',
        'activities': [
          groupLine,
          'Blend sounds into short words: cat, sun, pen',
          "Word hunt: find objects in the room that start with today's sound",
          'Each learner writes one new word on their slate',
        ],
      },
      {
        'label': 'Wednesday',
        'title': 'Reading words aloud',
        'activities': [
          groupLine,
          'Flash word cards fast, then use each word in a sentence',
          'Pair reading: stronger readers help their partners',
          'Note who is improving in Session Updates',
        ],
      },
      {
        'label': 'Thursday',
        'title': 'Sentences and short paragraphs',
        'activities': [
          groupLine,
          'Read a short sentence together, then one by one',
          'Build sentences with word cards',
          'Paragraph group: read 3 lines and answer one question',
        ],
      },
      {
        'label': 'Friday',
        'title': 'Stories and review',
        'activities': [
          groupLine,
          'Read a short story aloud with expression; learners retell it',
          "Play a review game from the week's words",
          "Quick quiz on the week's words",
        ],
      },
    ],
  };
}

Map<String, dynamic> _generateClassroomPlan(Map<String, dynamic>? ctx, Map<String, dynamic>? req) {
  final grade = (req?['grade'] ?? 1) as int;
  final learningArea = (req?['learningArea'] ?? 'English').toString();
  final rawTopics = (req?['topics'] ?? "This week's topic").toString();

  final topics = rawTopics
      .split(RegExp(r'[,;\n]'))
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();
  if (topics.isEmpty) topics.add("This week's topic");

  final labels = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  final now = DateTime.now();
  final monday = now.subtract(Duration(days: now.weekday - DateTime.monday));

  final days = <Map<String, dynamic>>[];
  for (var i = 0; i < labels.length; i++) {
    final topic = topics.length == 1 ? '${topics.first} (part ${i + 1})' : topics[i % topics.length];
    days.add({
      'label': labels[i],
      'title': learningArea,
      'lessons': [
        {
          'grade': 'Grade $grade',
          'learning_area': learningArea,
          'strand': 'CBC Curriculum Strand',
          'sub_strand': topic,
          'outcomes': [
            'Explain the main idea of "$topic" in their own words',
            'Complete a short practical activity on "$topic"',
          ],
          'inquiry_question': 'How does "$topic" help us in everyday life?',
          'resources': [
            'Chalkboard or manila paper',
            'Real objects from classroom or home',
            "Learners' exercise books",
          ],
          'introduction': 'Recall the last lesson with two quick oral questions, then introduce "$topic".',
          'development': [
            'Demonstrate one example on the board.',
            'Learners work in groups of four on a practical activity.',
            'Each group shares what they found with the class.',
          ],
          'conclusion': 'Ask each group for one thing they learned, then summarise on the board.',
          'assessment': 'Observe group work and ask oral questions.',
          'competencies': ['Communication and collaboration', 'Critical thinking and problem solving'],
          'values': ['Respect', 'Responsibility'],
        }
      ],
    });
  }

  return {
    'key': 'classroom_${grade}_${learningArea}_${monday.year}_${monday.month}_${monday.day}',
    'type': 'classroom',
    'week_start': monday.toIso8601String(),
    'grade': grade,
    'learning_area': learningArea,
    'topics': rawTopics,
    'days': days,
  };
}

String _generateAiReply(List<Map<String, dynamic>> history) {
  if (history.isEmpty) return 'Hello! How can I assist you with your teaching today?';
  final last = (history.last['text'] ?? '').toString().toLowerCase();

  if (last.contains('quiz') || last.contains('test')) {
    return 'Quick Quiz / Assessment:\n\n'
        '1. Ask beginner learners to state letter sounds for 3 flashcards.\n'
        '2. Word level: ask learners to decode 3 new words.\n'
        '3. Paragraph level: ask learners to read a 2-line sentence.\n'
        '4. Story level: ask learners to retell main event of the story.\n\n'
        'Score 1 point per correct answer and update Session Updates!';
  }
  if (last.contains('game')) {
    return 'Interactive Classroom Games:\n\n'
        '• Letter Hop: Draw letters in circles on the floor. Call out a sound for learners to jump to.\n'
        '• Word Bingo: Learners check off words on their slate as you call them out.\n'
        '• Story Chain: Each learner adds one sentence to build a class story.';
  }
  if (last.contains('idea')) {
    return 'Teaching Ideas & Best Practices:\n\n'
        '• Pair stronger readers with beginner partners.\n'
        '• Use physical objects (stones, leaves, sticks) for hands-on learning.\n'
        '• Keep activities under 10 minutes to maintain high engagement.';
  }
  return 'I am your AI Teaching Assistant powered by KICD aligned guidelines. '
      'I can generate TaRL plans, CBC classroom plans, games, quizzes, and teaching tips!';
}

Future<Map<String, dynamic>> _readJson(HttpRequest req) async {
  final content = await utf8.decoder.bind(req).join();
  if (content.isEmpty) return {};
  return Map<String, dynamic>.from(jsonDecode(content) as Map);
}

void _json(HttpResponse res, dynamic data, {int status = HttpStatus.ok}) {
  res.statusCode = status;
  res.headers.contentType = ContentType.json;
  res.write(jsonEncode(data));
  res.close();
}
