import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/utils/csv_export.dart';
import '../core/utils/feedback.dart';
import '../core/utils/formatters.dart';
import '../providers/sales_providers.dart';

Future<void> showExportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _ExportSheet(),
  );
}

class _ExportSheet extends ConsumerStatefulWidget {
  const _ExportSheet();

  @override
  ConsumerState<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<_ExportSheet> {
  bool _busy = false;

  Future<void> _copyCsv() async {
    final sales = ref.read(saleListProvider);
    if (sales.isEmpty) {
      showAppMessage(context, 'Dışa aktarılacak satış kaydı yok.', error: true);
      return;
    }

    final csv = buildSalesCsv(sales);
    await Clipboard.setData(ClipboardData(text: csv));
    lightTap();
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppMessage(
      context,
      '${formatCount(sales.length)} satış kaydı panoya kopyalandı.',
    );
  }

  Future<void> _shareCsv() async {
    final sales = ref.read(saleListProvider);
    if (sales.isEmpty) {
      showAppMessage(context, 'Dışa aktarılacak satış kaydı yok.', error: true);
      return;
    }

    setState(() => _busy = true);
    try {
      final csv = buildSalesCsv(sales, bom: true);
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().split('T').first;
      final file = File(p.join(dir.path, 'bilet_satislari_$stamp.csv'));
      await file.writeAsString(csv, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Bilet Satışları Yedeği ($stamp)',
        ),
      );
      lightTap();
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      showAppMessage(
        context,
        'Dosya paylaşılırken bir sorun oluştu. Panoya kopyalamayı deneyin.',
        error: true,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sales = ref.watch(saleListProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Verileri Dışa Aktar',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '${formatCount(sales.length)} satış kaydını Excel uyumlu CSV dosyası olarak paylaşabilir veya panoya kopyalayabilirsiniz.',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _shareCsv,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.table_chart_outlined),
            label: const Text('CSV / Excel Dosyası Paylaş'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : _copyCsv,
            icon: const Icon(Icons.copy_all_rounded),
            label: const Text('Panoya Kopyala'),
          ),
        ],
      ),
    );
  }
}
