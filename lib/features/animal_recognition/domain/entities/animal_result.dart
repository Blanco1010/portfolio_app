/// Domain entity representing the classification result for an animal.
class AnimalResult {
  final String label;
  final String? sublabel;
  final double confidence;
  final bool isDog;
  final bool isCat;
  final bool isAnalyzing;

  const AnimalResult({
    required this.label,
    this.sublabel,
    this.confidence = 0.0,
    this.isDog = false,
    this.isCat = false,
    this.isAnalyzing = false,
  });

  const AnimalResult.idle()
    : label = '',
      sublabel = null,
      confidence = 0.0,
      isDog = false,
      isCat = false,
      isAnalyzing = false;

  const AnimalResult.analyzing()
    : label = '',
      sublabel = null,
      confidence = 0.0,
      isDog = false,
      isCat = false,
      isAnalyzing = true;

  bool get hasResult => label.isNotEmpty && !isAnalyzing;
}
