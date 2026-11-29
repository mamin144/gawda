import 'package:supabase_flutter/supabase_flutter.dart';

/// Raw RPC calls for the period aggregates; rows come back exactly as
/// PostgREST returns them.
abstract interface class DashboardService {
  /// `public.certificate_status_counts`.
  Future<List<Map<String, dynamic>>> fetchStatusCounts({
    required int year,
    required int month,
    required int half,
    String? siteId,
  });

  /// `public.certificate_period_sums`.
  Future<List<Map<String, dynamic>>> fetchSitePeriodTotals({
    required int year,
    required int month,
    required int half,
    String? siteId,
  });

  /// `public.period_lateness`.
  Future<List<Map<String, dynamic>>> fetchPeriodLateness({
    required int year,
    required int month,
    required int half,
  });
}

class SupabaseDashboardService implements DashboardService {
  SupabaseDashboardService(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> _rows(String function, Map<String, dynamic> params) async {
    final rows = await _client.rpc<List<dynamic>>(function, params: params);
    return rows.cast<Map<String, dynamic>>();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchStatusCounts({
    required int year,
    required int month,
    required int half,
    String? siteId,
  }) => _rows('certificate_status_counts', {
    'p_year': year,
    'p_month': month,
    'p_half': half,
    'p_site_id': siteId,
  });

  @override
  Future<List<Map<String, dynamic>>> fetchSitePeriodTotals({
    required int year,
    required int month,
    required int half,
    String? siteId,
  }) => _rows('certificate_period_sums', {
    'p_year': year,
    'p_month': month,
    'p_half': half,
    'p_site_id': siteId,
  });

  @override
  Future<List<Map<String, dynamic>>> fetchPeriodLateness({
    required int year,
    required int month,
    required int half,
  }) => _rows('period_lateness', {'p_year': year, 'p_month': month, 'p_half': half});
}
