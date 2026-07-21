import '../models/ledger_entry_model.dart';
import 'api_service.dart';

class LedgerResult {
  final List<LedgerEntryModel> entries;
  final LedgerSummaryModel summary;

  LedgerResult({required this.entries, required this.summary});
}

class ReportService {
  final ApiService api;
  ReportService(this.api);

  Future<LedgerResult> getLedger({String? from, String? to}) async {
    final query = <String, dynamic>{};
    if (from != null && from.isNotEmpty) query['from'] = from;
    if (to != null && to.isNotEmpty) query['to'] = to;

    final data = await api.get('/ledger.php', query: query.isNotEmpty ? query : null);
    final entriesJson = (data['entries'] as List?) ?? [];
    final summaryJson = (data['summary'] as Map?)?.cast<String, dynamic>() ?? {};

    return LedgerResult(
      entries: entriesJson.map((e) => LedgerEntryModel.fromJson((e as Map).cast<String, dynamic>())).toList(),
      summary: LedgerSummaryModel.fromJson(summaryJson),
    );
  }
}
