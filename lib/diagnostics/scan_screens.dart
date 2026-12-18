import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ui/neon_theme.dart';
import 'obd2_engine.dart';
import 'scan_storage.dart';

int? computeHealthScore(ScanRecord record) {
  if (record.isDemo && record.codes.isEmpty) return 100;
  var score = 100;
  for (final code in record.codes) {
    score -= code.pending ? 6 : 12;
  }
  if (record.milOn == true && score > 70) {
    score = 70;
  }
  return score.clamp(10, 100);
}

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  List<ScanRecord> _records = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await ScanStorage.loadAll();
    if (!mounted) return;
    setState(() {
      _records = items;
      _loading = false;
    });
  }

  Future<void> _deleteRecord(ScanRecord record) async {
    await ScanStorage.deleteById(record.id);
    await _load();
  }

  Future<void> _clearAll() async {
    final palette = ShamturPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.card,
        title: Text(pickLocalized(
          context,
          ar: 'مسح السجل بالكامل؟',
          en: 'Clear all history?',
          tr: 'Tüm geçmiş silinsin mi?',
        )),
        content: Text(pickLocalized(
          context,
          ar: 'سيتم حذف جميع جلسات الفحص المحفوظة محلياً على هذا الجهاز.',
          en: 'All locally saved scan sessions on this device will be deleted.',
          tr: 'Bu cihazda yerel olarak kaydedilen tüm tarama oturumları silinecektir.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(pickLocalized(context, ar: 'إلغاء', en: 'Cancel', tr: 'İptal')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(pickLocalized(context, ar: 'مسح', en: 'Clear', tr: 'Sil')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ScanStorage.clearAll();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    final body = SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            NeonBannerHeader(
              assetPath: 'assets/images/dtc_reports_overview.jpg',
              fallbackIcon: Icons.history,
              accent: palette.purple,
              title: pickLocalized(
                context,
                ar: 'سجل عمليات الفحص',
                en: 'Scan History',
                tr: 'Tarama Geçmişi',
              ),
              subtitle: pickLocalized(
                context,
                ar: '${_records.length} جلسة محفوظة محلياً',
                en: '${_records.length} saved session(s)',
                tr: '${_records.length} kayıtlı oturum',
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_records.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: neonCardDecoration(palette, accent: palette.cyan),
                child: Column(
                  children: [
                    Icon(Icons.history_toggle_off, color: palette.muted, size: 46),
                    const SizedBox(height: 12),
                    Text(
                      pickLocalized(
                        context,
                        ar: 'لا يوجد سجل محفوظ حالياً. ستظهر جلسات الفحص هنا تلقائياً بعد فحص السيارة وحفظ النتائج.',
                        en: 'No scan sessions saved yet. Sessions appear here automatically after scanning a vehicle.',
                        tr: 'Henüz kayıtlı tarama oturumu yok. Araç tarandıktan sonra oturumlar burada görünür.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted, height: 1.5),
                    ),
                  ],
                ),
              )
            else
              ..._records.asMap().entries.map((entry) {
                final index = entry.key;
                final record = entry.value;
                final date = record.timestamp?.toLocal().toString().substring(0, 16) ??
                    record.timestampIso;
                final accent = record.codes.isEmpty
                    ? (palette.isDark ? const Color(0xFF39FFB4) : const Color(0xFF0F766E))
                    : record.milOn == true
                        ? Colors.redAccent
                        : palette.purple;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: neonCardDecoration(palette, accent: accent, radius: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: NeonHealthRing(
                      percent: computeHealthScore(record),
                      label: '',
                      size: 48,
                      accent: accent,
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.vin?.isNotEmpty == true
                                ? record.vin!
                                : record.adapterName,
                            style: TextStyle(
                              color: palette.text,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '#${(_records.length - index).toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: palette.cyan,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '$date  •  ${pickLocalized(context, ar: "${record.codes.length} أخطاء", en: "${record.codes.length} DTC", tr: "${record.codes.length} arıza")}',
                        style: TextStyle(color: palette.muted, fontSize: 11.5),
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => _deleteRecord(record),
                    ),
                    onTap: () => _openReportSheet(context, record, lang),
                  ),
                );
              }),
          ],
        ),
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: AppBar(
        backgroundColor: palette.bg,
        title: Text(pickLocalized(
          context,
          ar: 'سجل عمليات الفحص',
          en: 'Scan History',
          tr: 'Tarama Geçmişi',
        )),
        actions: [
          const ThemeModeIconButton(),
          if (_records.isNotEmpty)
            IconButton(
              tooltip: pickLocalized(
                context,
                ar: 'مسح الكل',
                en: 'Clear all',
                tr: 'Tümünü sil',
              ),
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_sweep, color: Colors.orangeAccent),
            ),
          IconButton(
            onPressed: _load,
            icon: Icon(Icons.refresh, color: palette.cyan),
          ),
        ],
      ),
      body: body,
    );
  }
}

class ScanReportsScreen extends StatefulWidget {
  const ScanReportsScreen({super.key});

  @override
  State<ScanReportsScreen> createState() => _ScanReportsScreenState();
}

class _ScanReportsScreenState extends State<ScanReportsScreen> {
  List<ScanRecord> _records = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await ScanStorage.loadAll();
    if (!mounted) return;
    setState(() {
      _records = items;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: palette.bg,
      appBar: AppBar(
        backgroundColor: palette.bg,
        title: Text(pickLocalized(
          context,
          ar: 'تقارير التشخيص',
          en: 'Diagnostic Reports',
          tr: 'Teşhis Raporları',
        )),
        actions: [
          const ThemeModeIconButton(),
          IconButton(
            onPressed: _load,
            icon: Icon(Icons.refresh, color: palette.cyan),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            NeonBannerHeader(
              assetPath: 'assets/images/diagnostic_report.jpg',
              fallbackIcon: Icons.description,
              accent: palette.cyan,
              title: pickLocalized(
                context,
                ar: 'تقارير الفحص الاحترافية',
                en: 'Professional Diagnostic Reports',
                tr: 'Profesyonel Teşhis Raporları',
              ),
              subtitle: pickLocalized(
                context,
                ar: 'عرض الحالة العامة ونسخ التقرير الكامل',
                en: 'Inspect overall status and copy formatted reports',
                tr: 'Genel durumu inceleyin ve raporları kopyalayın',
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_records.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: neonCardDecoration(palette),
                child: Text(
                  pickLocalized(
                    context,
                    ar: 'ستظهر التقارير هنا بعد إتمام فحص حقيقي وحفظ نتائجه من شاشة التشخيص.',
                    en: 'Reports appear here after completing and saving a scan from the Diagnostics screen.',
                    tr: 'Teşhis ekranından bir tarama kaydedildikten sonra raporlar burada görünür.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.muted, height: 1.5),
                ),
              )
            else
              ..._records.map((record) {
                final date = record.timestamp?.toLocal().toString().substring(0, 16) ??
                    record.timestampIso;
                final health = computeHealthScore(record);
                final engineOk = record.codes.isEmpty && record.milOn != true;
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(15),
                  decoration: neonCardDecoration(
                    palette,
                    accent: engineOk ? palette.cyan : palette.purple,
                    strongGlow: true,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          NeonHealthRing(
                            percent: health,
                            label: pickLocalized(context, ar: 'الحالة', en: 'Health', tr: 'Durum'),
                            size: 64,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.vin?.isNotEmpty == true
                                      ? record.vin!
                                      : record.adapterName,
                                  style: TextStyle(
                                    color: palette.text,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  date,
                                  style: TextStyle(color: palette.muted, fontSize: 11.5),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pickLocalized(
                                    context,
                                    ar: 'إجمالي الأعطال: ${record.codes.length}',
                                    en: 'Total DTCs: ${record.codes.length}',
                                    tr: 'Toplam Arıza: ${record.codes.length}',
                                  ),
                                  style: TextStyle(
                                    color: engineOk ? Colors.greenAccent : Colors.orangeAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _miniSystemBadge(
                              palette,
                              icon: Icons.engineering,
                              label: pickLocalized(context, ar: 'المحرك', en: 'Engine', tr: 'Motor'),
                              status: engineOk ? 'OK' : 'CHECK',
                              accent: engineOk ? Colors.greenAccent : Colors.orangeAccent,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _miniSystemBadge(
                              palette,
                              icon: Icons.tire_repair,
                              label: 'ABS',
                              status: 'N/A',
                              accent: palette.muted,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _miniSystemBadge(
                              palette,
                              icon: Icons.health_and_safety,
                              label: pickLocalized(context, ar: 'SRS', en: 'Airbag', tr: 'Airbag'),
                              status: 'N/A',
                              accent: palette.muted,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _miniSystemBadge(
                              palette,
                              icon: Icons.battery_charging_full,
                              label: pickLocalized(context, ar: 'البطارية', en: 'Battery', tr: 'Akü'),
                              status: record.liveSnapshot['voltage'] ?? 'N/A',
                              accent: record.liveSnapshot.containsKey('voltage')
                                  ? palette.cyan
                                  : palette.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openReportSheet(context, record, lang),
                              icon: const Icon(Icons.visibility, size: 18),
                              label: Text(pickLocalized(
                                context,
                                ar: 'عرض التقرير',
                                en: 'View Report',
                                tr: 'Görüntüle',
                              )),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.cyan,
                                foregroundColor: const Color(0xFF030816),
                              ),
                              onPressed: () async {
                                final text = record.formatAsReportText(languageCode: lang);
                                await Clipboard.setData(ClipboardData(text: text));
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(pickLocalized(
                                      context,
                                      ar: 'تم نسخ التقرير المنظّم لمشاركته أو طباعته.',
                                      en: 'Formatted report copied for sharing or printing.',
                                      tr: 'Biçimlendirilmiş rapor paylaşım için kopyalandı.',
                                    )),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.share, size: 18),
                              label: Text(pickLocalized(
                                context,
                                ar: 'مشاركة / نسخ',
                                en: 'Share / Copy',
                                tr: 'Paylaş / Kopyala',
                              )),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

Widget _miniSystemBadge(
  ShamturPalette palette, {
  required IconData icon,
  required String label,
  required String status,
  required Color accent,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    decoration: BoxDecoration(
      color: palette.isDark ? const Color(0xFF071326) : const Color(0xFFF3F7FD),
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: accent.withOpacity(0.55)),
    ),
    child: Column(
      children: [
        Icon(icon, color: accent, size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: palette.text, fontSize: 10, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          status,
          style: TextStyle(color: accent, fontSize: 9.5, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

void _openReportSheet(BuildContext context, ScanRecord record, String lang) {
  final palette = ShamturPalette.of(context);
  final reportText = record.formatAsReportText(languageCode: lang);
  showModalBottomSheet(
    context: context,
    backgroundColor: palette.card,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              pickLocalized(
                sheetContext,
                ar: 'تفاصيل التقرير',
                en: 'Report Details',
                tr: 'Rapor Detayları',
              ),
              style: TextStyle(
                color: palette.cyan,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: palette.border),
                  ),
                  child: SelectableText(
                    reportText,
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: palette.cyan,
                foregroundColor: const Color(0xFF030816),
              ),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: reportText));
                if (!sheetContext.mounted) return;
                Navigator.pop(sheetContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(pickLocalized(
                      context,
                      ar: 'تم نسخ التقرير إلى الحافظة.',
                      en: 'Report copied to clipboard.',
                      tr: 'Rapor panoya kopyalandı.',
                    )),
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: Text(pickLocalized(
                sheetContext,
                ar: 'نسخ التقرير',
                en: 'Copy Report',
                tr: 'Raporu Kopyala',
              )),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Center screen matching the Programming Center neon mockup layout.
class ProgrammingCenterScreen extends StatelessWidget {
  const ProgrammingCenterScreen({
    super.key,
    required this.onOpenModule,
    this.embedded = false,
  });

  final void Function(BuildContext context, String moduleKey) onOpenModule;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    final engine = Obd2Engine.instance;
    final items = <({String key, IconData icon, bool cyanAccent, String ar, String en, String tr, bool ready})>[
      (key: 'ecu', icon: Icons.memory, cyanAccent: true, ar: 'برمجة ECU', en: 'ECU Info', tr: 'ECU Bilgileri', ready: true),
      (key: 'abs', icon: Icons.tire_repair, cyanAccent: true, ar: 'نظام ABS / ESP', en: 'ABS / ESP', tr: 'ABS / ESP', ready: false),
      (key: 'airbag', icon: Icons.health_and_safety, cyanAccent: false, ar: 'الأكياس الهوائية SRS', en: 'Airbag / SRS', tr: 'Airbag / SRS', ready: false),
      (key: 'bcm', icon: Icons.electrical_services, cyanAccent: false, ar: 'وحدة الجسم BCM', en: 'Body Module BCM', tr: 'Gövde Modülü BCM', ready: false),
      (key: 'tcu', icon: Icons.settings_input_component, cyanAccent: false, ar: 'ناقل الحركة TCU', en: 'Transmission TCU', tr: 'Şanzıman TCU', ready: false),
      (key: 'key', icon: Icons.key, cyanAccent: false, ar: 'برمجة المفاتيح', en: 'Key System', tr: 'Anahtar Sistemi', ready: false),
      (key: 'service', icon: Icons.build_circle, cyanAccent: true, ar: 'وظائف الخدمة', en: 'Service Functions', tr: 'Servis Fonksiyonları', ready: false),
      (key: 'ev', icon: Icons.battery_charging_full, cyanAccent: true, ar: 'البطارية الهجينة EV', en: 'EV / Hybrid', tr: 'EV / Hibrit', ready: false),
    ];

    final content = SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NeonBannerHeader(
            assetPath: 'assets/images/programming_center.jpg',
            fallbackIcon: Icons.memory,
            accent: palette.cyan,
            height: 158,
            title: pickLocalized(
              context,
              ar: 'مركز البرمجة المتقدمة',
              en: 'Advanced Programming Center',
              tr: 'Gelişmiş Programlama Merkezi',
            ),
            subtitle: engine.ecuResponding
                ? pickLocalized(
                    context,
                    ar: 'متصل بوحدة السيارة • ${engine.adapterName}',
                    en: 'ECU Connected • ${engine.adapterName}',
                    tr: 'ECU Bağlı • ${engine.adapterName}',
                  )
                : engine.isConnected
                    ? pickLocalized(
                        context,
                        ar: 'المحول متصل • بانتظار استجابة السيارة',
                        en: 'Adapter connected • Awaiting ECU',
                        tr: 'Adaptör bağlı • ECU bekleniyor',
                      )
                    : pickLocalized(
                        context,
                        ar: 'غير متصل بمحول OBD-II',
                        en: 'OBD-II adapter not connected',
                        tr: 'OBD-II adaptörü bağlı değil',
                      ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.48,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final accent = item.cyanAccent ? palette.cyan : palette.purple;
              return InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () => onOpenModule(context, item.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: neonCardDecoration(palette, accent: accent, radius: 15),
                  child: Row(
                    children: [
                      Icon(item.icon, color: accent, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pickLocalized(context, ar: item.ar, en: item.en, tr: item.tr),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.text,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.ready
                                    ? pickLocalized(context, ar: 'جاهز (Mode 09)', en: 'Ready (Mode 09)', tr: 'Hazır (Mod 09)')
                                    : pickLocalized(context, ar: 'يتطلب VCI خاص', en: 'VCI required', tr: 'VCI gerekli'),
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 9.2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          const EcuInfoCard(),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: neonCardDecoration(palette, accent: palette.border),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pickLocalized(
                    context,
                    ar: 'معلومات النظام والبرنامج',
                    en: 'System & Software Information',
                    tr: 'Sistem ve Yazılım Bilgileri',
                  ),
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${pickLocalized(context, ar: "الإصدار", en: "Version", tr: "Sürüm")}: 1.0.0',
                  style: TextStyle(color: palette.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 4),
                Text(
                  '${pickLocalized(context, ar: "البروتوكول النشط", en: "Active Protocol", tr: "Aktif Protokol")}: ${engine.protocol.isEmpty ? "OBD-II Auto" : engine.protocol}',
                  style: TextStyle(color: palette.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (embedded) return content;

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: AppBar(
        backgroundColor: palette.bg,
        title: Text(pickLocalized(
          context,
          ar: 'مركز البرمجة المتقدمة',
          en: 'Programming Center',
          tr: 'Programlama Merkezi',
        )),
        actions: const [ThemeModeIconButton()],
      ),
      body: content,
    );
  }
}

class EcuInfoCard extends StatefulWidget {
  const EcuInfoCard({super.key});

  @override
  State<EcuInfoCard> createState() => _EcuInfoCardState();
}

class _EcuInfoCardState extends State<EcuInfoCard> {
  bool _loading = false;
  ObdEcuInfo? _info;
  String? _error;

  Future<void> _readEcu() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await Obd2Engine.instance.readEcuInfo();
      if (!mounted) return;
      setState(() => _info = result);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _row(ShamturPalette palette, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: palette.muted, fontSize: 12)),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: SelectableText(
              value,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: palette.text,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ShamturPalette.of(context);
    final ready = Obd2Engine.instance.ecuResponding;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: neonCardDecoration(palette, accent: palette.cyan),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            pickLocalized(
              context,
              ar: 'قراءة بيانات وحدة التحكم القياسية (OBD-II Mode 09)',
              en: 'Read Standard ECU Identification (OBD-II Mode 09)',
              tr: 'Standart ECU Kimlik Bilgilerini Oku (OBD-II Mod 09)',
            ),
            style: TextStyle(color: palette.text, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: palette.cyan,
              foregroundColor: const Color(0xFF030816),
            ),
            onPressed: !ready || _loading ? null : _readEcu,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.memory),
            label: Text(pickLocalized(
              context,
              ar: ready ? 'قراءة معلومات ECU الآن' : 'اتصل بالسيارة من شاشة التشخيص أولاً',
              en: ready ? 'Read ECU Info Now' : 'Connect to vehicle in Diagnostics first',
              tr: ready ? 'ECU Bilgilerini Oku' : 'Önce Teşhis ekranından araca bağlanın',
            )),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
          ],
          if (_info != null) ...[
            const SizedBox(height: 12),
            const Divider(),
            _row(palette, 'VIN', _info!.vin ?? '—'),
            _row(
              palette,
              pickLocalized(context, ar: 'معرّف المعايرة', en: 'Calibration ID', tr: 'Kalibrasyon Kimliği'),
              _info!.calibrationId ?? '—',
            ),
            _row(
              palette,
              pickLocalized(context, ar: 'اسم الوحدة', en: 'ECU Name', tr: 'ECU Adı'),
              _info!.ecuName ?? '—',
            ),
            _row(
              palette,
              pickLocalized(context, ar: 'البروتوكول', en: 'Protocol', tr: 'Protokol'),
              _info!.protocol.isEmpty ? '—' : _info!.protocol,
            ),
          ],
        ],
      ),
    );
  }
}
