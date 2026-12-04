// 校验技巧清单：JSON 不变量 + Markdown 表格一致性。
// 用法：dart tools/verify_catalog.dart

import 'dart:convert';
import 'dart:io';

const jsonPath = 'docs/design/technique-catalog.v1.json';
const mdPath = 'docs/design/technique-catalog.md';

void main() {
  final errors = <String>[];

  final jsonFile = File(jsonPath);
  final mdFile = File(mdPath);
  if (!jsonFile.existsSync()) {
    stderr.writeln('missing $jsonPath');
    exit(1);
  }
  if (!mdFile.existsSync()) {
    stderr.writeln('missing $mdPath');
    exit(1);
  }

  final Map<String, dynamic> doc;
  try {
    doc = jsonDecode(jsonFile.readAsStringSync()) as Map<String, dynamic>;
  } catch (e) {
    stderr.writeln('invalid JSON: $e');
    exit(1);
  }

  final techniques = (doc['techniques'] as List).cast<Map<String, dynamic>>();
  final ids = <String>{};
  final byId = <String, Map<String, dynamic>>{};
  final maxWeightByLevel = <int, double>{};
  final minWeightByLevel = <int, double>{};

  for (final t in techniques) {
    final id = t['id'] as String? ?? '';
    final level = (t['level'] as num?)?.toInt() ?? 0;
    final weight = (t['weight'] as num?)?.toDouble() ?? -1;
    final action = t['action'];

    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(id)) {
      errors.add('bad id "$id"');
    }
    if (!ids.add(id)) {
      errors.add('duplicate id "$id"');
    }
    if (level < 1 || level > 8) {
      errors.add('$id: level $level outside 1..8');
    }
    if (weight < 0 || weight > 10) {
      errors.add('$id: weight $weight outside 0..10');
    }
    if (t['zh'] == null || t['en'] == null || t['rule'] == null) {
      errors.add('$id: missing zh/en/rule');
    }
    if (action != 'place' && action != 'eliminate' && action != 'mixed') {
      errors.add('$id: bad action "$action"');
    }
    byId[id] = t;
    maxWeightByLevel[level] = maxWeightByLevel[level] == null
        ? weight
        : (maxWeightByLevel[level]! < weight
              ? weight
              : maxWeightByLevel[level]!);
    minWeightByLevel[level] = minWeightByLevel[level] == null
        ? weight
        : (minWeightByLevel[level]! > weight
              ? weight
              : minWeightByLevel[level]!);
  }

  for (var level = 1; level < 8; level++) {
    final hi = maxWeightByLevel[level];
    final lo = minWeightByLevel[level + 1];
    if (hi != null && lo != null && hi > lo) {
      errors.add(
        'weight scale not monotone across levels: level $level max $hi > '
        'level ${level + 1} min $lo',
      );
    }
  }

  final v1 = techniques.where((t) => t['v1'] == true).toList();
  if (v1.length != 16) {
    errors.add('v1 implementation count must be 16, got ${v1.length}');
  }
  if (techniques.length != 27) {
    errors.add('technique count must be 27, got ${techniques.length}');
  }
  for (var level = 1; level <= 5; level++) {
    if (!v1.any((t) => t['level'] == level)) {
      errors.add('v1 has no technique at level $level');
    }
  }

  final rating = doc['rating'] as Map<String, dynamic>? ?? {};
  final bands = (rating['bands'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  if (bands.isEmpty) {
    errors.add('rating.bands missing');
  } else {
    if ((bands.first['min'] as num).toDouble() != 0.0) {
      errors.add('first band must start at 0.0');
    }
    if ((bands.last['max'] as num).toDouble() != 10.0) {
      errors.add('last band must end at 10.0');
    }
    for (var i = 0; i < bands.length - 1; i++) {
      final a = (bands[i]['max'] as num).toDouble();
      final b = (bands[i + 1]['min'] as num).toDouble();
      if (a != b) {
        errors.add(
          'bands not contiguous at ${bands[i]['id']} -> ${bands[i + 1]['id']} '
          '($a != $b)',
        );
      }
    }
    for (final b in bands) {
      if ((b['max'] as num) <= (b['min'] as num)) {
        errors.add('band ${b['id']} has empty range');
      }
    }
  }

  final hints =
      (doc['hints']?['levels'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  if (hints.length != 5) {
    errors.add('hints.levels must have 5 entries, got ${hints.length}');
  }
  for (var i = 0; i < hints.length; i++) {
    if (hints[i]['level'] != i + 1) {
      errors.add('hint level mismatch at index $i');
    }
  }

  final mastery = doc['mastery'] as Map<String, dynamic>? ?? {};
  final weak = (mastery['weakThreshold'] as num?)?.toDouble() ?? -1;
  final strong = (mastery['strongThreshold'] as num?)?.toDouble() ?? -1;
  if (weak >= strong) {
    errors.add('mastery weakThreshold must be < strongThreshold');
  }

  final rowPattern = RegExp(
    r'^\|\s*(\d+)\s*\|\s*`([a-z0-9_]+)`\s*\|\s*([^|]*)\|\s*([^|]*)\|\s*([0-9]+(?:\.[0-9]+)?)\s*\|\s*(✅|—)\s*\|',
  );
  final mdRows = <String, Map<String, dynamic>>{};
  for (final line in mdFile.readAsLinesSync()) {
    final m = rowPattern.firstMatch(line);
    if (m == null) continue;
    final id = m.group(2)!;
    final row = <String, dynamic>{
      'level': int.parse(m.group(1)!),
      'weight': double.parse(m.group(5)!),
      'v1': m.group(6) == '✅',
    };
    if (mdRows.containsKey(id)) {
      errors.add('duplicate markdown row for $id');
    }
    mdRows[id] = row;
  }

  if (mdRows.length != techniques.length) {
    errors.add(
      'markdown rows ${mdRows.length} != JSON techniques ${techniques.length}',
    );
  }
  for (final id in mdRows.keys) {
    if (!byId.containsKey(id)) {
      errors.add('markdown has $id but JSON does not');
    }
  }
  for (final id in byId.keys) {
    final row = mdRows[id];
    if (row == null) {
      errors.add('JSON has $id but markdown does not');
      continue;
    }
    final t = byId[id]!;
    if (row['level'] != t['level']) {
      errors.add('$id: markdown level ${row['level']} != JSON ${t['level']}');
    }
    if ((row['weight'] as double) != (t['weight'] as num).toDouble()) {
      errors.add(
        '$id: markdown weight ${row['weight']} != JSON ${t['weight']}',
      );
    }
    if (row['v1'] != (t['v1'] as bool)) {
      errors.add('$id: markdown v1 ${row['v1']} != JSON ${t['v1']}');
    }
  }

  if (errors.isEmpty) {
    stdout.writeln(
      'OK: ${techniques.length} techniques (v1=${v1.length}), '
      'levels 1..8, ${bands.length} rating bands, ${hints.length} hint levels; '
      'markdown matches JSON.',
    );
  } else {
    stderr.writeln('FAIL: ${errors.length} problem(s)');
    for (final e in errors) {
      stderr.writeln('  - $e');
    }
    exit(1);
  }
}
