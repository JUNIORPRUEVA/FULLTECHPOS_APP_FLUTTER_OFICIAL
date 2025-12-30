import 'package:flutter/material.dart';
import 'models/models.dart';
import '../../features/settings/data/printer_settings_model.dart';

/// Widget de vista previa SIMPLIFICADO que usa TicketRenderer
///
/// FUENTE ÚNICA DE VERDAD: Usa exactamente las mismas líneas que la impresión
class SimplifiedTicketPreviewWidget extends StatelessWidget {
  final PrinterSettingsModel settings;
  final CompanyInfo? company;
  final TicketData? data;

  const SimplifiedTicketPreviewWidget({
    super.key,
    required this.settings,
    this.company,
    this.data,
  });

  @override
  Widget build(BuildContext context) {
    final previewData = data ?? TicketData.demo();
    final companyInfo = company ?? CompanyInfo.defaults();
    final layout = TicketLayoutConfig.fromPrinterSettings(settings);

    // FUENTE ÚNICA: Usar TicketRenderer para generar las líneas
    final renderer = TicketRenderer(config: layout, company: companyInfo);
    final lines = renderer.buildLines(previewData);

    // Calcular ancho basado en maxCharsPerLine
    final charWidth = 8.5; // Aproximado para monospace
    final width = layout.maxCharsPerLine * charWidth + 16.0;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 8.0 + layout.leftMarginMm.toDouble(),
          right: 8.0 + layout.rightMarginMm.toDouble(),
          top: layout.topMarginPx.toDouble(),
          bottom: layout.bottomMarginPx.toDouble(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mostrar cada línea exactamente como saldrá en la impresión
            for (final line in lines)
              Text(
                line,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: layout.adjustedFontSize,
                  height: 1.2,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
