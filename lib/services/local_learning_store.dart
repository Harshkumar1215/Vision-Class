import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalLearningStore {
  static const _defaultOfflineUid = 'vision_class_offline';
  static const _legacyPreferenceSuffix = "Instance of 'Future<String>'";

  Future<String> get _uid async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('offline_uid') ?? _defaultOfflineUid;
  }

  Future<int> loadSelectedClass() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('selected_class') ?? 10;
  }

  Future<Directory> _classDirectory(int classNumber) async {
    final uid = await _uid;
    final root = await getApplicationSupportDirectory();
    final directory = Directory(
      '${root.path}${Platform.pathSeparator}local_data${Platform.pathSeparator}'
      'users${Platform.pathSeparator}$uid${Platform.pathSeparator}'
      'class_$classNumber',
    );
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> _file(int classNumber, String name) async {
    final directory = await _classDirectory(classNumber);
    return File('${directory.path}${Platform.pathSeparator}$name.json');
  }

  Future<Map<String, dynamic>> readRecord(int classNumber, String name) async {
    final file = await _file(classNumber, name);
    final backup = File('${file.path}.bak');
    final source = await file.exists()
        ? file
        : await backup.exists()
        ? backup
        : null;
    if (source == null) return <String, dynamic>{};
    try {
      final value = jsonDecode(await source.readAsString());
      return value is Map
          ? Map<String, dynamic>.from(value)
          : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  Future<void> writeRecord(
    int classNumber,
    String name,
    Map<String, dynamic> value,
  ) async {
    final target = await _file(classNumber, name);
    final temporary = File('${target.path}.tmp');
    final backup = File('${target.path}.bak');
    await temporary.writeAsString(jsonEncode(value), flush: true);
    if (await backup.exists()) await backup.delete();
    if (await target.exists()) await target.rename(backup.path);
    try {
      await temporary.rename(target.path);
      if (await backup.exists()) await backup.delete();
    } catch (_) {
      if (!await target.exists() && await backup.exists()) {
        await backup.rename(target.path);
      }
      rethrow;
    }
  }

  String practiceKey({
    required String subject,
    required String chapter,
    required int setNumber,
  }) => '${subject.toLowerCase()}|$chapter|$setNumber';

  Future<Map<String, dynamic>> loadPractice(int classNumber, String key) async {
    final progress = await readRecord(classNumber, 'progress');
    final value = progress[key];
    return value is Map
        ? Map<String, dynamic>.from(value)
        : <String, dynamic>{};
  }

  Future<void> savePractice({
    required int classNumber,
    required String key,
    required Map<String, int> answers,
    required Set<String> skipped,
    required int resumeIndex,
    required bool completed,
    required int correctCount,
    required DateTime startedAt,
    required String quizSessionId,
    Set<String> hintedQuestionIds = const {},
    Set<String> rewardEarnedQuestionIds = const {},
    Map<String, List<int>> eliminatedOptionIndices = const {},
    Map<String, dynamic>? submission,
  }) async {
    final progress = await readRecord(classNumber, 'progress');
    final previous = progress[key];
    final best = previous is Map ? previous['bestScore'] : null;
    progress[key] = <String, dynamic>{
      'answers': answers,
      'skipped': skipped.toList(),
      'resumeIndex': resumeIndex,
      'completed': completed,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'quizSessionId': quizSessionId,
      'hintedQuestionIds': hintedQuestionIds.toList(),
      'rewardEarnedQuestionIds': rewardEarnedQuestionIds.toList(),
      'eliminatedOptionIndices': eliminatedOptionIndices,
      if (completed)
        'bestScore': best is int && best > correctCount ? best : correctCount
      else if (best is int)
        'bestScore': best,
      if (submission case final submissionValue?) 'submission': submissionValue,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
    await writeRecord(classNumber, 'progress', progress);
  }

  Future<Set<String>> loadBookmarks(int classNumber) async {
    final data = await readRecord(classNumber, 'bookmarks');
    return (data['questionIds'] as List? ?? const []).map((e) => '$e').toSet();
  }

  Future<void> saveBookmarks(int classNumber, Set<String> ids) => writeRecord(
    classNumber,
    'bookmarks',
    {'questionIds': ids.toList()..sort()},
  );

  Future<void> recordMistake(int classNumber, String questionId) =>
      recordMistakes(classNumber, [questionId]);

  Future<void> recordMistakes(int classNumber, List<String> questionIds) async {
    if (questionIds.isEmpty) return;
    final data = await readRecord(classNumber, 'mistakes');
    final counts = data['counts'] is Map
        ? Map<String, dynamic>.from(data['counts'] as Map)
        : <String, dynamic>{};
    for (final questionId in questionIds) {
      counts[questionId] = (counts[questionId] as num? ?? 0).toInt() + 1;
    }
    await writeRecord(classNumber, 'mistakes', {'counts': counts});
  }

  Future<void> recordAnswer({
    required int classNumber,
    required String subject,
    required String chapter,
    required bool correct,
  }) => recordAnswerCounts(
    classNumber: classNumber,
    subject: subject,
    chapter: chapter,
    correctCount: correct ? 1 : 0,
    incorrectCount: correct ? 0 : 1,
  );

  Future<void> recordAnswerCounts({
    required int classNumber,
    required String subject,
    required String chapter,
    required int correctCount,
    required int incorrectCount,
  }) async {
    final attempted = correctCount + incorrectCount;
    if (attempted == 0) return;
    final data = await readRecord(classNumber, 'statistics');
    void increment(Map<String, dynamic> record, String key, int count) {
      if (count > 0) record[key] = (record[key] as num? ?? 0).toInt() + count;
    }

    increment(data, 'totalAttempted', attempted);
    increment(data, 'totalCorrect', correctCount);
    increment(data, 'totalIncorrect', incorrectCount);
    final subjects = data['subjects'] is Map
        ? Map<String, dynamic>.from(data['subjects'] as Map)
        : <String, dynamic>{};
    final subjectStats = subjects[subject] is Map
        ? Map<String, dynamic>.from(subjects[subject] as Map)
        : <String, dynamic>{};
    increment(subjectStats, 'attempted', attempted);
    increment(subjectStats, 'correct', correctCount);
    increment(subjectStats, 'incorrect', incorrectCount);
    subjects[subject] = subjectStats;
    data['subjects'] = subjects;
    data['lastOpenedChapter'] = chapter;
    data['lastOpenedSubject'] = subject;
    data['updatedAt'] = DateTime.now().toUtc().toIso8601String();
    await writeRecord(classNumber, 'statistics', data);
  }

  Future<void> appendHistory(
    int classNumber,
    Map<String, dynamic> entry,
  ) async {
    final data = await readRecord(classNumber, 'practice_history');
    final items = List<Map<String, dynamic>>.from(
      (data['items'] as List? ?? const []).map(
        (item) => Map<String, dynamic>.from(item as Map),
      ),
    );
    items.insert(0, entry);
    if (items.length > 500) items.removeRange(500, items.length);
    await writeRecord(classNumber, 'practice_history', {'items': items});
  }

  Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {...defaultSettings, ...?_readProfilePreferences(prefs, 'settings')};
  }

  Future<void> saveSettings(Map<String, dynamic> values) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('offline_uid') ?? _defaultOfflineUid;
    if (!await prefs.setString('settings.$uid', jsonEncode(values))) {
      throw StateError('Could not save settings.');
    }
  }

  Future<void> cacheAccountProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('offline_uid') ?? _defaultOfflineUid;
    if (!await prefs.setString('account.$uid', jsonEncode(profile))) {
      throw StateError('Could not save account profile.');
    }
  }

  Future<Map<String, dynamic>?> loadCachedAccountProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return _readProfilePreferences(prefs, 'account');
  }

  Map<String, dynamic>? _readProfilePreferences(
    SharedPreferences prefs,
    String prefix,
  ) {
    final uid = prefs.getString('offline_uid') ?? _defaultOfflineUid;
    final raw =
        prefs.getString('$prefix.$uid') ??
        (uid == _defaultOfflineUid
            ? prefs.getString('$prefix.$_legacyPreferenceSuffix')
            : null);
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? value : null;
    } on FormatException {
      return null;
    }
  }

  Future<int> storageBytes(int classNumber) async {
    final directory = await _classDirectory(classNumber);
    var bytes = 0;
    await for (final entity in directory.list()) {
      if (entity is File) bytes += await entity.length();
    }
    return bytes;
  }

  Future<void> clearRecord(int classNumber, String name) async {
    final file = await _file(classNumber, name);
    if (await file.exists()) await file.delete();
    final backup = File('${file.path}.bak');
    if (await backup.exists()) await backup.delete();
  }

  Future<void> resetLearningData(int classNumber) async {
    final directory = await _classDirectory(classNumber);
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  static const defaultSettings = <String, dynamic>{
    'theme': 'system',
    'language': 'english',
    'sound': true,
    'vibration': true,
    'reducedMotion': false,
    'reminders': false,
  };
}
