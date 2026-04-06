class AnalysisResult {
  final String description;
  final List<String> mood;
  final String behavior;
  final double confidence;

  const AnalysisResult({
    required this.description,
    required this.mood,
    required this.behavior,
    required this.confidence,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      description: json['description'] as String? ?? '',
      mood: (json['mood'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      behavior: json['behavior'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'description': description,
        'mood': mood,
        'behavior': behavior,
        'confidence': confidence,
      };
}
