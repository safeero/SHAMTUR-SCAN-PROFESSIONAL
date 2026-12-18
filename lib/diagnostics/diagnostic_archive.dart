
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DiagnosticArchiveCode {
  const DiagnosticArchiveCode({
    required this.code,
    required this.pending,
  });

  final String code;
  final bool pending;

  Map<String, dynamic> toJson() => {
        'code': code,
        'pending': pending,
      };

  factory DiagnosticArchiveCode.fromJson(Map<String, dynamic> json) {
    return DiagnosticArchiveCode(
      code: json['code']?.toString() ?? '',
      pending: json['pending'] == true,
    );
  }
}

class DiagnosticArchiveEntry {
  const DiagnosticArchiveEntry({
    required this.id,
    required this.createdAt,
    required this.adapterName,
    required this.protocol,
    required this.codes,
    this.vin,
  });

  final String id;
  final String createdAt;
  final String adapterName;
  final String protocol;
  final String? vin;
  final List<DiagnosticArchiveCode> codes;

  int get storedCount => codes.where((e) => !e.pending).length;
  int get pendingCount => codes.where((e) => e.pending).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt,
        'adapterName': adapterName,
        'protocol': protocol,
        'vin': vin,
        'codes': codes.map((e) => e.toJson()).toList(),
      };

  factory DiagnosticArchiveEntry.fromJson(Map<String, dynamic> json) {
    final rawCodes = json['codes'];
    return DiagnosticArchiveEntry(
      id: json['id']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      adapterName: json['adapterName']?.toString() ?? '',
      protocol: json['protocol']?.toString() ?? '',
      vin: json['vin']?.toString(),
      codes: rawCodes is List
          ? rawCodes
              .whereType<Map>()
              .map((e) => DiagnosticArchiveCode.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList()
          : const [],
    );
  }

  String toReportText() {
    final date = DateTime.tryParse(createdAt)?.toLocal().toString() ??
        createdAt;

    final lines = <String>[
      'SHAMTUR SCAN PROFESSIONAL',
      'DIAGNOSTIC REPORT',
      '-----------------------------',
      'Date: $date',
      'Adapter: $adapterName',
      'Protocol: $protocol',
      'VIN: ${vin?.isNotEmpty == true ? vin : "Unavailable"}',
      'Total codes: ${codes.length}',
      'Stored codes: $storedCount',
      'Pending codes: $pendingCount',
      '-----------------------------',
    ];

    if (codes.isEmpty) {
      lines.add('No trouble codes returned by the vehicle.');
    } else {
      for (final code in codes) {
        lines.add(
          '${code.code} - ${code.pending ? "Pending" : "Stored"}',
        );
      }
    }

    lines.add('-----------------------------');
    lines.add('Source: Actual OBD-II scan result.');

    return lines.join('\n');
  }
}

class DiagnosticArchiveStore {
  DiagnosticArchiveStore._();

  static const String _storageKey = 'shamtur_diagnostic_archive_v1';
  static const int _maximumEntries = 100;

  static Future<List<DiagnosticArchiveEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map(
            (e) => DiagnosticArchiveEntry.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .where((e) => e.id.isNotEmpty)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveScan({
    required List<DiagnosticArchiveCode> codes,
    required String adapterName,
    required String protocol,
    String? vin,
  }) async {
    final entries = await load();

    final now = DateTime.now();

    final entry = DiagnosticArchiveEntry(
      id: now.microsecondsSinceEpoch.toString(),
      createdAt: now.toIso8601String(),
      adapterName: adapterName,
      protocol: protocol,
      vin: vin,
      codes: List.unmodifiable(codes),
    );

    entries.insert(0, entry);

    if (entries.length > _maximumEntries) {
      entries.removeRange(_maximumEntries, entries.length);
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _storageKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> delete(String id) async {
    final entries = await load();
    entries.removeWhere((e) => e.id == id);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _storageKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}

class DiagnosticReportsScreen extends StatelessWidget {
  const DiagnosticReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DiagnosticArchiveScreen(isHistory: false);
  }
}

class DiagnosticHistoryScreen extends StatelessWidget {
  const DiagnosticHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DiagnosticArchiveScreen(isHistory: true);
  }
}

class DiagnosticArchiveScreen extends StatefulWidget {
  const DiagnosticArchiveScreen({
    super.key,
    required this.isHistory,
  });

  final bool isHistory;

  @override
  State<DiagnosticArchiveScreen> createState() =>
      _DiagnosticArchiveScreenState();
}

class _DiagnosticArchiveScreenState
    extends State<DiagnosticArchiveScreen> {
  Future<List<DiagnosticArchiveEntry>>? _entriesFuture;

  bool get _isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  bool get _isTurkish =>
      Localizations.localeOf(context).languageCode == 'tr';

  String _text(String ar, String en, String tr) {
    if (_isArabic) return ar;
    if (_isTurkish) return tr;
    return en;
  }

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _entriesFuture = DiagnosticArchiveStore.load();
    });
  }

  Future<void> _copyReport(DiagnosticArchiveEntry entry) async {
    await Clipboard.setData(
      ClipboardData(text: entry.toReportText()),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _text(
            'تم نسخ التقرير',
            'Report copied',
            'Rapor kopyalandı',
          ),
        ),
      ),
    );
  }

  Future<void> _deleteReport(DiagnosticArchiveEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF111D32),
        title: Text(
          _text('حذف التقرير؟', 'Delete report?', 'Rapor silinsin mi?'),
        ),
        content: Text(
          _text(
            'لا يمكن التراجع عن هذه العملية.',
            'This action cannot be undone.',
            'Bu işlem geri alınamaz.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_text('إلغاء', 'Cancel', 'İptal')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_text('حذف', 'Delete', 'Sil')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await DiagnosticArchiveStore.delete(entry.id);

    if (mounted) _refresh();
  }

  void _showDetails(DiagnosticArchiveEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF080D1B),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              shrinkWrap: true,
              children: [
                Text(
                  _text(
                    'تفاصيل تقرير التشخيص',
                    'Diagnostic report details',
                    'Teşhis raporu ayrıntıları',
                  ),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF35DFFF),
                  ),
                ),
                const SizedBox(height: 18),
                _detail('Adapter', entry.adapterName),
                _detail('Protocol', entry.protocol),
                _detail('VIN', entry.vin ?? 'Unavailable'),
                _detail('Date', entry.createdAt),
                _detail('Total codes', '${entry.codes.length}'),
                const Divider(color: Colors.white24),
                ...entry.codes.map(
                  (code) => ListTile(
                    leading: Icon(
                      Icons.warning_amber_rounded,
                      color: code.pending
                          ? Colors.orangeAccent
                          : Colors.redAccent,
                    ),
                    title: Text(
                      code.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      code.pending ? 'Pending' : 'Stored',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    await _copyReport(entry);
                  },
                  icon: const Icon(Icons.copy),
                  label: Text(
                    _text('نسخ التقرير', 'Copy report', 'Raporu kopyala'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white60),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.end,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isHistory
        ? _text('سجل الفحوصات', 'Scan history', 'Tarama geçmişi')
        : _text('تقارير التشخيص', 'Diagnostic reports', 'Teşhis raporları');

    return Scaffold(
      backgroundColor: const Color(0xFF080D1B),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF080D1B),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: _text('تحديث', 'Refresh', 'Yenile'),
          ),
        ],
      ),
      body: FutureBuilder<List<DiagnosticArchiveEntry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF35DFFF),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                _text(
                  'تعذر تحميل السجل',
                  'Could not load archive',
                  'Arşiv yüklenemedi',
                ),
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final entries = snapshot.data ?? [];

          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.folder_open,
                      size: 65,
                      color: Color(0xFF35DFFF),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _text(
                        'لا توجد فحوصات محفوظة بعد',
                        'No saved diagnostic scans yet',
                        'Henüz kaydedilmiş tarama yok',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _text(
                        'ستظهر النتائج هنا بعد قراءة أكواد حقيقية من السيارة.',
                        'Results appear here after reading real codes from a vehicle.',
                        'Gerçek araç kodları okunduktan sonra sonuçlar burada görünür.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111D32),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF35DFFF).withOpacity(.35),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(13),
                    onTap: () => _showDetails(entry),
                    leading: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF35DFFF),
                      size: 31,
                    ),
                    title: Text(
                      '${entry.codes.length} ${_text('أكواد', 'codes', 'kod')}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${entry.createdAt}\n${entry.adapterName} • ${entry.protocol}',
                        style: const TextStyle(
                          color: Colors.white60,
                          height: 1.5,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
                        color: Color(0xFF35DFFF),
                      ),
                      onSelected: (value) {
                        if (value == 'copy') _copyReport(entry);
                        if (value == 'delete') _deleteReport(entry);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'copy',
                          child: Text(_text('نسخ', 'Copy', 'Kopyala')),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(_text('حذف', 'Delete', 'Sil')),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
