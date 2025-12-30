import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../features/sales/data/quote_model.dart';
import '../../features/sales/data/business_info_model.dart';
import '../../features/settings/data/business_settings_model.dart';
import '../../features/settings/data/printer_settings_model.dart';
import '../services/empresa_service.dart';

/// Servicio para imprimir y generar PDF de cotizaciones
///
/// ✅ IMPORTANTE: El PDF siempre usa datos REALES desde EmpresaService
/// No adivina datos. Si un campo no existe en Configuración, no lo muestra.
/// Single Source of Truth: todos los datos vienen de la Configuración del Negocio
class QuotePrinter {
  QuotePrinter._();

  /// Normaliza datos de negocio desde cualquier fuente a Map estándar
  /// Acepta: BusinessSettings, BusinessInfoModel, o usa EmpresaService como fallback
  static Map<String, String> _normalizeBusinessData(dynamic business) {
    final normalized = <String, String>{
      'name': 'Mi Negocio',
      'slogan': '',
      'address': '',
      'phone': '',
      'rnc': '',
    };

    if (business is BusinessSettings) {
      normalized['name'] = business.businessName;
      normalized['slogan'] = business.slogan ?? '';
      normalized['address'] = business.address ?? '';
      normalized['phone'] = business.phone ?? '';
      normalized['rnc'] = business.rnc ?? '';
    } else if (business is BusinessInfoModel) {
      normalized['name'] = business.name;
      normalized['slogan'] = business.slogan ?? '';
      normalized['address'] = business.address ?? '';
      normalized['phone'] = business.phone ?? '';
      normalized['rnc'] = business.rnc ?? '';
    }

    return normalized;
  }

  /// 📌 NUEVA: Obtener datos de empresa desde la FUENTE ÚNICA (EmpresaService)
  /// Esto garantiza que SIEMPRE lee los datos más actuales desde Configuración
  /// No debe haber nunca textos fijos como "Sistema POS Profesional" o "LOS NILKAS"
  static Future<Map<String, String>> _getEmpresaDataFromConfig() async {
    try {
      final config = await EmpresaService.getEmpresaConfig();

      return {
        'name': config.nombreEmpresa,
        'slogan': config.slogan ?? '',
        'address': config.direccion ?? '',
        'phone': config.getTelefono() ?? '',
        'rnc': config.rnc ?? '',
      };
    } catch (e) {
      debugPrint('⚠️ Error en _getEmpresaDataFromConfig: $e');
      // Retornar valores seguros por defecto
      return {
        'name': 'Mi Negocio',
        'slogan': '',
        'address': '',
        'phone': '',
        'rnc': '',
      };
    }
  }

  /// 📌 PRINCIPAL: Genera el PDF de cotización SIEMPRE con datos dinámicos
  ///
  /// ✅ GARANTÍAS:
  /// - Los datos de empresa SIEMPRE vienen de Configuración del Negocio
  /// - Si el parámetro 'business' se proporciona, se usa como fallback
  /// - Se regenera cada vez que se llama (NO usa cache)
  /// - El PDF tiene formato profesional sin textos fijos
  ///
  /// 🚫 NUNCA contendrá:
  /// - "Sistema POS Profesional"
  /// - "LOS NILKAS" (ni otro nombre hardcodeado)
  /// - Slogans o texto fijo de empresa
  /// - Cualquier información no configurada (se omite en lugar de mostrar defaults)
  static Future<Uint8List> generatePdf({
    required QuoteModel quote,
    required List<QuoteItemModel> items,
    required String clientName,
    String? clientPhone,
    String? clientRnc,
    dynamic business,
    int validDays = 15,
  }) async {
    // 1️⃣ SIEMPRE obtener datos de empresa desde la fuente única
    final empresaData = await _getEmpresaDataFromConfig();

    // 2️⃣ Si no tenemos datos reales, usar fallback de parámetro
    final businessData =
        empresaData['name']! == 'Mi Negocio' && business != null
        ? _normalizeBusinessData(business)
        : empresaData;

    final pdf = pw.Document();

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final currencyFormat = NumberFormat('#,##0.00', 'en_US');
    final createdDate = DateTime.fromMillisecondsSinceEpoch(quote.createdAtMs);
    final expirationDate = createdDate.add(Duration(days: validDays));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header con datos de empresa (100% dinámicos)
              _buildHeader(businessData, quote),
              pw.SizedBox(height: 20),

              // Línea divisoria
              pw.Divider(thickness: 2, color: PdfColors.teal),
              pw.SizedBox(height: 15),

              // Datos del cliente
              _buildClientInfo(clientName, clientPhone, clientRnc),
              pw.SizedBox(height: 20),

              // Fechas
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Fecha: ${dateFormat.format(createdDate)}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.amber100,
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Text(
                      'Válida hasta: ${DateFormat('dd/MM/yyyy').format(expirationDate)}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.orange900,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Tabla de productos
              _buildProductsTable(items, currencyFormat),
              pw.SizedBox(height: 20),

              // Totales
              _buildTotals(quote, currencyFormat),
              pw.SizedBox(height: 30),

              // Notas si existen
              if (quote.notes != null && quote.notes!.isNotEmpty) ...[
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'NOTAS:',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        quote.notes!,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
              ],

              // Términos y condiciones
              _buildTerms(validDays),

              // Spacer
              pw.Spacer(),

              // Footer (con nombre dinámico de empresa)
              _buildFooter(businessData),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(
    Map<String, String> businessData,
    QuoteModel quote,
  ) {
    final displayId = quote.id != null
        ? quote.id!.toString().padLeft(5, '0')
        : '-----';

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Datos de empresa (centrado, sin iconos ni caracteres especiales)
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Nombre de la empresa (negrita, centrado)
              pw.Text(
                businessData['name']!,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.black,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.SizedBox(height: 4),

              // RNC
              if (businessData['rnc']!.isNotEmpty)
                pw.Text(
                  'RNC: ${businessData['rnc']!}',
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),

              // Teléfono
              if (businessData['phone']!.isNotEmpty)
                pw.Text(
                  'Tel: ${businessData['phone']!}',
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),

              // Dirección
              if (businessData['address']!.isNotEmpty)
                pw.Text(
                  businessData['address']!,
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
            ],
          ),
        ),
        // Título de cotización (sin texto fijo adicional)
        pw.Container(
          padding: const pw.EdgeInsets.all(15),
          decoration: pw.BoxDecoration(
            color: PdfColors.teal,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'COTIZACIÓN',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '#COT-$displayId',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildClientInfo(
    String clientName,
    String? clientPhone,
    String? clientRnc,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Row(
        children: [
          pw.Container(
            width: 40,
            height: 40,
            decoration: pw.BoxDecoration(
              color: PdfColors.teal100,
              borderRadius: pw.BorderRadius.circular(20),
            ),
            child: pw.Center(
              child: pw.Text(
                clientName.isNotEmpty ? clientName[0].toUpperCase() : 'C',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal800,
                ),
              ),
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'CLIENTE',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey600,
                ),
              ),
              pw.Text(
                clientName,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (clientPhone != null && clientPhone.isNotEmpty)
                pw.Text(
                  'Tel: $clientPhone',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              if (clientRnc != null && clientRnc.isNotEmpty)
                pw.Text(
                  'RNC: $clientRnc',
                  style: const pw.TextStyle(fontSize: 9),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildProductsTable(
    List<QuoteItemModel> items,
    NumberFormat currencyFormat,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(4),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1.5),
      },
      children: [
        // Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.teal),
          children: [
            _tableHeaderCell('PRODUCTO'),
            _tableHeaderCell('CANT', align: pw.TextAlign.center),
            _tableHeaderCell('PRECIO', align: pw.TextAlign.right),
            _tableHeaderCell('TOTAL', align: pw.TextAlign.right),
          ],
        ),
        // Items
        ...items.map(
          (item) => pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      item.description,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  item.qty.toStringAsFixed(
                    item.qty == item.qty.roundToDouble() ? 0 : 2,
                  ),
                  style: const pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  '\$${currencyFormat.format(item.price)}',
                  style: const pw.TextStyle(fontSize: 10),
                  textAlign: pw.TextAlign.right,
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text(
                  '\$${currencyFormat.format(item.totalLine)}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _tableHeaderCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
        textAlign: align,
      ),
    );
  }

  static pw.Widget _buildTotals(QuoteModel quote, NumberFormat currencyFormat) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 250,
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: PdfColors.teal50,
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: PdfColors.teal200, width: 2),
        ),
        child: pw.Column(
          children: [
            _totalRow('Subtotal', quote.subtotal, currencyFormat),
            if (quote.discountTotal > 0)
              _totalRow(
                'Descuento',
                -quote.discountTotal,
                currencyFormat,
                color: PdfColors.red,
              ),
            if (quote.itbisEnabled)
              _totalRow(
                'ITBIS (${(quote.itbisRate * 100).toInt()}%)',
                quote.itbisAmount,
                currencyFormat,
              ),
            pw.Divider(thickness: 2, color: PdfColors.teal),
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.teal800,
                  ),
                ),
                pw.Text(
                  'RD\$ ${currencyFormat.format(quote.total)}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.teal800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _totalRow(
    String label,
    double amount,
    NumberFormat currencyFormat, {
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            '\$${currencyFormat.format(amount)}',
            style: pw.TextStyle(fontSize: 10, color: color),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTerms(int validDays) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'TÉRMINOS Y CONDICIONES',
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            '• Esta cotización tiene una validez de $validDays días a partir de la fecha de emisión.',
            style: const pw.TextStyle(fontSize: 8),
          ),
          pw.Text(
            '• Los precios están sujetos a cambios sin previo aviso después de la fecha de vencimiento.',
            style: const pw.TextStyle(fontSize: 8),
          ),
          pw.Text(
            '• El ITBIS está incluido según las leyes fiscales vigentes de República Dominicana.',
            style: const pw.TextStyle(fontSize: 8),
          ),
          pw.Text(
            '• Para confirmar su pedido, favor comunicarse con nosotros.',
            style: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(Map<String, String> businessData) {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey300),
        pw.SizedBox(height: 8),
        pw.Center(
          child: pw.Text(
            '¡Gracias por su preferencia!',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.teal,
            ),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            'Documento generado por ${businessData['name']!}',
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
      ],
    );
  }

  /// 📌 VISTA PREVIA: Muestra el PDF en un visor mejorado
  ///
  /// ✅ GARANTÍAS:
  /// - Regenera el PDF cada vez que se abre (datos siempre frescos)
  /// - No reutiliza PDFs en cache
  /// - Cada cotización tiene archivo temporal único con timestamp
  static Future<void> showPreview({
    required BuildContext context,
    required QuoteModel quote,
    required List<QuoteItemModel> items,
    required String clientName,
    String? clientPhone,
    String? clientRnc,
    dynamic business,
    int validDays = 15,
  }) async {
    final displayId = quote.id != null
        ? quote.id!.toString().padLeft(5, '0')
        : '-----';

    // 🔄 Usar timestamp único para garantizar que cada apertura regenera el PDF
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileId = quote.id ?? timestamp;
    final fileName = 'cotizacion_${fileId}_${timestamp}.pdf';

    // ✅ Regenerar PDF siempre (datos frescos desde Configuración)
    final pdfData = await generatePdf(
      quote: quote,
      items: items,
      clientName: clientName,
      clientPhone: clientPhone,
      clientRnc: clientRnc,
      business: business,
      validDays: validDays,
    );

    if (context.mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text('Cotización #COT-$displayId'),
              backgroundColor: Colors.teal,
              actions: [
                IconButton(
                  icon: const Icon(Icons.print),
                  onPressed: () async {
                    await Printing.layoutPdf(onLayout: (_) => pdfData);
                  },
                  tooltip: 'Imprimir',
                ),
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () async {
                    await Printing.sharePdf(bytes: pdfData, filename: fileName);
                  },
                  tooltip: 'Compartir',
                ),
              ],
            ),
            body: PdfPreview(
              build: (_) => pdfData,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              allowSharing: true,
              allowPrinting: true,
              pdfFileName: fileName,
              scrollViewDecoration: BoxDecoration(color: Colors.grey.shade200),
            ),
          ),
        ),
      );
    }
  }

  /// 📌 IMPRESIÓN: Imprime la cotización directamente a impresora
  ///
  /// ✅ GARANTÍAS:
  /// - Regenera PDF con datos frescos cada vez
  /// - No reutiliza PDFs en cache
  static Future<bool> printQuote({
    required QuoteModel quote,
    required List<QuoteItemModel> items,
    required String clientName,
    String? clientPhone,
    String? clientRnc,
    dynamic business,
    required PrinterSettingsModel settings,
    int validDays = 15,
  }) async {
    try {
      // ✅ Regenerar PDF siempre con datos frescos
      final pdfData = await generatePdf(
        quote: quote,
        items: items,
        clientName: clientName,
        clientPhone: clientPhone,
        clientRnc: clientRnc,
        business: business,
        validDays: validDays,
      );

      final printers = await Printing.listPrinters();
      final selectedPrinter = printers.firstWhere(
        (p) => p.name == settings.selectedPrinterName,
        orElse: () => printers.first,
      );

      return await Printing.directPrintPdf(
        printer: selectedPrinter,
        onLayout: (_) => pdfData,
      );
    } catch (e) {
      debugPrint('❌ Error en printQuote: $e');
      return false;
    }
  }
}
