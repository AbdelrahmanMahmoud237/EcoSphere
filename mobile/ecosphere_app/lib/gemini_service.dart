import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

// ─── Result model ─────────────────────────────────────────────────────────────
class BillAnalysisResult {
  final double kwhUsed;
  final double reductionPercent;   // negative = reduction, positive = increase
  final double co2OffsetKg;
  final double confidence;         // 0.0 – 1.0
  final String explanation;
  final String month;
  final bool success;
  final String? error;

  const BillAnalysisResult({
    required this.kwhUsed,
    required this.reductionPercent,
    required this.co2OffsetKg,
    required this.confidence,
    required this.explanation,
    required this.month,
    required this.success,
    this.error,
  });

  static const failed = BillAnalysisResult(
    kwhUsed: 0, reductionPercent: 0, co2OffsetKg: 0,
    confidence: 0, explanation: '', month: '', success: false,
    error: 'Analysis failed',
  );

  /// CO₂ saved label (positive = saved, negative = extra emitted)
  String get co2Label => reductionPercent < 0
      ? '+${co2OffsetKg.toStringAsFixed(1)} kg saved'
      : '−${co2OffsetKg.toStringAsFixed(1)} kg extra';

  String get reductionLabel => reductionPercent < 0
      ? '${reductionPercent.toStringAsFixed(1)}% reduction'
      : '+${reductionPercent.toStringAsFixed(1)}% increase';
}

// ─── Gemini Service ────────────────────────────────────────────────────────────
class GeminiService {
  static const _apiKey = 'AIzaSyBNWwObFNqnhuPbj2wtS_Zf9Ni7A27PRcg';

  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-1.5-flash:generateContent';

  static const _prompt = '''
You are an expert at analyzing electricity bills. The user has uploaded a photo of their electricity bill.

Extract the following information and respond ONLY with a valid JSON object — no markdown, no explanation outside the JSON:

{
  "kwh_used": <number: total kWh consumed this billing period>,
  "previous_kwh": <number: kWh from previous period if shown, else 0>,
  "reduction_percent": <number: negative means reduction vs previous, positive means increase. 0 if no comparison available>,
  "month": "<string: billing month/period e.g. 'March 2025'>",
  "confidence": <number between 0.0 and 1.0: how confident you are in the reading>,
  "explanation": "<string: 1-2 sentence summary of what you found on the bill>"
}

If you cannot read the bill or it's not an electricity bill, return:
{
  "kwh_used": 0,
  "previous_kwh": 0,
  "reduction_percent": 0,
  "month": "Unknown",
  "confidence": 0.0,
  "explanation": "Could not read bill — please ensure the image is clear and well-lit."
}
''';

  /// Analyze a bill image file using Gemini 1.5 Flash Vision.
  static Future<BillAnalysisResult> analyzeBill(File imageFile) async {
    try {
      // Encode image as base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Detect MIME type from extension
      final ext = imageFile.path.split('.').last.toLowerCase();
      final mimeType = ext == 'png' ? 'image/png'
          : ext == 'webp' ? 'image/webp'
          : 'image/jpeg';

      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': _prompt},
              {
                'inlineData': {
                  'mimeType': mimeType,
                  'data': base64Image,
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,   // low temp = deterministic extraction
          'maxOutputTokens': 512,
        },
      });

      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        return BillAnalysisResult(
          kwhUsed: 0, reductionPercent: 0, co2OffsetKg: 0,
          confidence: 0, month: 'Unknown', success: false,
          explanation: '',
          error: 'API error ${response.statusCode}: ${response.body}',
        );
      }

      final json = jsonDecode(response.body);
      final text = (json['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '') as String;

      // Extract JSON from the response text
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch == null) {
        return BillAnalysisResult(
          kwhUsed: 0, reductionPercent: 0, co2OffsetKg: 0,
          confidence: 0, month: 'Unknown', success: false,
          explanation: text,
          error: 'Could not parse response',
        );
      }

      final data = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;

      final kwhUsed = (data['kwh_used'] as num?)?.toDouble() ?? 0;
      final reduction = (data['reduction_percent'] as num?)?.toDouble() ?? 0;
      final confidence = (data['confidence'] as num?)?.toDouble() ?? 0.5;
      final month = data['month'] as String? ?? 'This Month';
      final explanation = data['explanation'] as String? ?? '';

      // CO₂ calculation: Egyptian grid ≈ 0.45 kg CO₂/kWh (adjust per region)
      // If reduction: CO₂ saved = (kWh saved) × emission factor
      final prevKwh = (data['previous_kwh'] as num?)?.toDouble() ?? 0;
      final kwhSaved = prevKwh > 0 ? prevKwh - kwhUsed : kwhUsed * (-reduction / 100);
      final co2Offset = (kwhSaved * 0.45).abs();

      return BillAnalysisResult(
        kwhUsed: kwhUsed,
        reductionPercent: reduction,
        co2OffsetKg: co2Offset,
        confidence: confidence,
        explanation: explanation,
        month: month,
        success: confidence > 0.3,
        error: confidence <= 0.3 ? 'Low confidence — try a clearer photo' : null,
      );
    } catch (e) {
      return BillAnalysisResult(
        kwhUsed: 0, reductionPercent: 0, co2OffsetKg: 0,
        confidence: 0, month: 'Unknown', success: false,
        explanation: '',
        error: 'Error: $e',
      );
    }
  }
}
