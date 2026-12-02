int clampScore(int value) {
  if (value < 0) return 0;
  if (value > 100) return 100;
  return value;
}

class ScoreBadge {
  String renderLabel(int rawScore) {
    final safe = clampScore(rawScore);
    return 'score:$safe';
  }
}
