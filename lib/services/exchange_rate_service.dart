import 'dart:convert';
import 'package:http/http.dart' as http;

/// Fetches daily JPY→TWD exchange rate for a given date.
/// API: https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api
/// Returns JPY→TWD (how many TWD per 1 JPY).
class ExchangeRateService {
  static const double _fallbackRate = 0.217; // hardcoded fallback

  /// Fetch daily rate for [date]. Falls back to "latest" if date lookup fails.
  static Future<double> fetchRate(DateTime date) async {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    // Try specific date first, then "latest" as fallback
    for (final d in [dateStr, 'latest']) {
      final rate = await _fetch(d);
      if (rate != null) return rate;
    }
    return _fallbackRate;
  }

  static Future<double?> _fetch(String dateOrLatest) async {
    try {
      final url = Uri.parse(
        'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@$dateOrLatest/v1/currencies/jpy.json',
      );
      final res = await http.get(url).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final data = json.decode(res.body) as Map<String, dynamic>;
      final jpy = data['jpy'] as Map<String, dynamic>?;
      // jpy→twd: how many TWD per 1 JPY
      final twd = (jpy?['twd'] as num?)?.toDouble();
      return twd;
    } catch (_) {
      return null;
    }
  }
}
