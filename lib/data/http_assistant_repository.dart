import '../models/assistant_context.dart';
import '../models/chat_message.dart';
import '../models/learner.dart';
import '../models/lesson_plan.dart';
import 'api_client.dart';
import 'assistant_repository.dart';

class HttpAssistantRepository implements AssistantRepository {
  final ApiClient _api = ApiClient();

  Map<String, dynamic> _contextToJson(AssistantContext ctx) {
    final map = <String, int>{};
    ctx.learnersByLevel.forEach((level, count) {
      map[level.label] = count;
    });

    return {
      'volunteerName': ctx.volunteerName,
      'schoolName': ctx.schoolName,
      'classes': ctx.classes,
      'subjects': ctx.subjects,
      'learnerCount': ctx.learnerCount,
      'learnersByLevel': map,
      'sessionsHeld': ctx.sessionsHeld,
      'checkedInToday': ctx.checkedInToday,
    };
  }

  LessonPlan _parseLessonPlan(Map<String, dynamic> data) {
    final typeStr = data['type'] as String?;
    final planType = typeStr == 'classroom' ? PlanType.classroom : PlanType.tarl;

    final daysList = (data['days'] as List?) ?? [];
    final days = daysList.map((dItem) {
      final dMap = dItem as Map<String, dynamic>;
      final actsList = (dMap['activities'] as List?)?.cast<String>();

      final lessonsList = (dMap['lessons'] as List?) ?? [];
      final lessons = lessonsList.map((lItem) {
        final lMap = lItem as Map<String, dynamic>;
        return CbcLesson(
          grade: (lMap['grade'] ?? '') as String,
          learningArea: (lMap['learning_area'] ?? '') as String,
          strand: (lMap['strand'] ?? '') as String,
          subStrand: (lMap['sub_strand'] ?? '') as String,
          outcomes: List<String>.from(lMap['outcomes'] as List? ?? []),
          inquiryQuestion: (lMap['inquiry_question'] ?? '') as String,
          resources: List<String>.from(lMap['resources'] as List? ?? []),
          introduction: (lMap['introduction'] ?? '') as String,
          development: List<String>.from(lMap['development'] as List? ?? []),
          conclusion: (lMap['conclusion'] ?? '') as String,
          assessment: (lMap['assessment'] ?? '') as String,
          competencies: List<String>.from(lMap['competencies'] as List? ?? []),
          values: List<String>.from(lMap['values'] as List? ?? []),
        );
      }).toList();

      return LessonDay(
        label: dMap['label'] as String,
        title: dMap['title'] as String,
        activities: actsList ?? const [],
        lessons: lessons.isNotEmpty ? lessons : const [],
      );
    }).toList();

    return LessonPlan(
      type: planType,
      weekStart: DateTime.parse(data['week_start'] as String).toLocal(),
      grade: data['grade'] as int?,
      learningArea: data['learning_area'] as String?,
      topics: data['topics'] as String?,
      days: days,
    );
  }

  @override
  Future<LessonPlan> generateTarlPlan(AssistantContext context) async {
    final data = await _api.post('/api/assistant/tarl-plan', {
      'context': _contextToJson(context),
    }) as Map<String, dynamic>;

    return _parseLessonPlan(data);
  }

  @override
  Future<LessonPlan> generateClassroomPlan(
      AssistantContext context,
      ClassroomRequest request,
      ) async {
    final data = await _api.post('/api/assistant/classroom-plan', {
      'context': _contextToJson(context),
      'request': {
        'grade': request.grade,
        'learningArea': request.learningArea,
        'topics': request.topics,
      },
    }) as Map<String, dynamic>;

    return _parseLessonPlan(data);
  }

  @override
  Future<List<LessonPlan>> getSavedPlans(String userId) async {
    final data = await _api.get('/api/assistant/plans/$userId') as List;
    return data.map((item) => _parseLessonPlan(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> savePlan(String userId, LessonPlan plan) async {
    final daysPayload = plan.days.map((d) {
      final lessonsPayload = d.lessons.map((l) => {
        'grade': l.grade,
        'learning_area': l.learningArea,
        'strand': l.strand,
        'sub_strand': l.subStrand,
        'outcomes': l.outcomes,
        'inquiry_question': l.inquiryQuestion,
        'resources': l.resources,
        'introduction': l.introduction,
        'development': l.development,
        'conclusion': l.conclusion,
        'assessment': l.assessment,
        'competencies': l.competencies,
        'values': l.values,
      }).toList();

      return {
        'label': d.label,
        'title': d.title,
        'activities': d.activities,
        'lessons': lessonsPayload,
      };
    }).toList();

    final payload = {
      'key': plan.key,
      'type': plan.type == PlanType.tarl ? 'tarl' : 'classroom',
      'week_start': plan.weekStart.toIso8601String(),
      'grade': plan.grade,
      'learning_area': plan.learningArea,
      'topics': plan.topics,
      'days': daysPayload,
    };

    await _api.post('/api/assistant/plans/$userId', payload);
  }

  @override
  Future<String> reply({
    required AssistantContext context,
    required List<ChatMessage> history,
    required List<LessonPlan> plans,
  }) async {
    final historyPayload = history.map((m) => {
      'isUser': m.isUser,
      'text': m.text,
    }).toList();

    final data = await _api.post('/api/assistant/chat', {
      'context': _contextToJson(context),
      'history': historyPayload,
    }) as Map<String, dynamic>;

    return (data['reply'] ?? '') as String;
  }
}
