import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../services/app_configuration_service.dart';
import '../../features/settings/data/printer_settings_model.dart';
import '../../features/settings/data/printer_settings_repository.dart';
import '../../features/loans/data/loan_models.dart';
import 'thermal_printer_service.dart';

/// Impresora de documentos de préstamos para impresoras térmicas USB (80mm/58mm)
class LoanPrinter {
  LoanPrinter._();

  static String _resolveBusinessName(String headerBusinessName) {
    final header = headerBusinessName.trim();
    final headerUpper = header.toUpperCase();
    final business = appConfigService.getBusinessName().trim();
    final shouldFallback =
        header.isEmpty ||
        headerUpper == 'LOS NILKAS' ||
        headerUpper == 'MI NEGOCIO';
    if (shouldFallback && business.isNotEmpty) {
      return business;
    }
    return header.isNotEmpty ? header : business;
  }

  /// Imprime el contrato/resumen del préstamo
  static Future<bool> printLoanContract({
    required LoanDetailDto loanDetail,
    String? cashierName,
  }) async {
    try {
      final settings = await PrinterSettingsRepository.getOrCreate();
      final pdf = _generateLoanContractPdf(
        loanDetail: loanDetail,
        settings: settings,
        cashierName: cashierName,
      );

      final result = await ThermalPrinterService.printDocument(
        document: pdf,
        settings: settings,
      );

      if (result.success) {
        debugPrint('✅ Contrato de préstamo impreso: #${loanDetail.loan.id}');
      } else {
        debugPrint('❌ Error imprimiendo contrato: ${result.message}');
      }

      return result.success;
    } catch (e) {
      debugPrint('❌ Error en printLoanContract: $e');
      return false;
    }
  }

  /// Imprime un recibo de pago (versión completa con LoanDetailDto)
  static Future<bool> printPaymentReceiptFull({
    required LoanDetailDto loanDetail,
    required LoanPaymentModel payment,
    required double newBalance,
    String? cashierName,
  }) async {
    try {
      final settings = await PrinterSettingsRepository.getOrCreate();
      final pdf = _generatePaymentReceiptPdf(
        loanDetail: loanDetail,
        payment: payment,
        newBalance: newBalance,
        settings: settings,
        cashierName: cashierName,
      );

      final result = await ThermalPrinterService.printDocument(
        document: pdf,
        settings: settings,
      );

      if (result.success) {
        debugPrint('✅ Recibo de pago impreso: #${payment.id}');
      } else {
        debugPrint('❌ Error imprimiendo recibo: ${result.message}');
      }

      return result.success;
    } catch (e) {
      debugPrint('❌ Error en printPaymentReceiptFull: $e');
      return false;
    }
  }

  /// Imprime un recibo de pago (versión simplificada)
  static Future<bool> printPaymentReceipt({
    required int loanId,
    required String clientName,
    required double amount,
    required String method,
    required double newBalance,
    required DateTime date,
    String? cashierName,
  }) async {
    try {
      final settings = await PrinterSettingsRepository.getOrCreate();
      final pdf = _generateSimplePaymentReceiptPdf(
        loanId: loanId,
        clientName: clientName,
        amount: amount,
        method: method,
        newBalance: newBalance,
        date: date,
        settings: settings,
        cashierName: cashierName,
      );

      final result = await ThermalPrinterService.printDocument(
        document: pdf,
        settings: settings,
      );

      if (result.success) {
        debugPrint('✅ Recibo de pago impreso para préstamo #$loanId');
      } else {
        debugPrint('❌ Error imprimiendo recibo: ${result.message}');
      }

      return result.success;
    } catch (e) {
      debugPrint('❌ Error en printPaymentReceipt simple: $e');
      return false;
    }
  }

  /// Imprime el estado de cuenta del préstamo
  static Future<bool> printLoanStatement({
    required LoanDetailDto loanDetail,
    String? cashierName,
  }) async {
    try {
      final settings = await PrinterSettingsRepository.getOrCreate();
      final pdf = _generateLoanStatementPdf(
        loanDetail: loanDetail,
        settings: settings,
        cashierName: cashierName,
      );

      final result = await ThermalPrinterService.printDocument(
        document: pdf,
        settings: settings,
      );

      if (result.success) {
        debugPrint('✅ Estado de cuenta impreso: #${loanDetail.loan.id}');
      } else {
        debugPrint('❌ Error imprimiendo estado: ${result.message}');
      }

      return result.success;
    } catch (e) {
      debugPrint('❌ Error en printLoanStatement: $e');
      return false;
    }
  }

  /// Genera PDF del contrato de préstamo
  static pw.Document _generateLoanContractPdf({
    required LoanDetailDto loanDetail,
    required PrinterSettingsModel settings,
    String? cashierName,
  }) {
    final doc = pw.Document();
    final loan = loanDetail.loan;

    final double pageWidth = settings.paperWidthMm * PdfPageFormat.mm;
    final baseFont = pw.Font.courier();
    final boldFont = pw.Font.courierBold();

    final double titleSize = settings.paperWidthMm == 80 ? 12.0 : 10.0;
    final double normalSize = settings.paperWidthMm == 80 ? 9.0 : 8.0;
    final double smallSize = settings.paperWidthMm == 80 ? 8.0 : 7.0;

    final content = <pw.Widget>[];
    final separator = pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Text(
        '-' * settings.charsPerLine,
        style: pw.TextStyle(font: baseFont, fontSize: smallSize),
      ),
    );

    // === HEADER ===
    final businessName = _resolveBusinessName(settings.headerBusinessName);
    content.add(
      pw.Center(
        child: pw.Text(
          businessName.toUpperCase(),
          style: pw.TextStyle(font: boldFont, fontSize: titleSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );

    if ((settings.headerPhone ?? '').isNotEmpty) {
      content.add(
        pw.Center(
          child: pw.Text(
            'Tel: ${settings.headerPhone}',
            style: pw.TextStyle(font: baseFont, fontSize: normalSize),
          ),
        ),
      );
    }

    content.add(separator);

    // === TÍTULO ===
    content.add(
      pw.Center(
        child: pw.Text(
          '*** CONTRATO DE PRÉSTAMO ***',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );
    content.add(
      pw.Center(
        child: pw.Text(
          'Préstamo #${loan.id}',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === FECHA ===
    final createdDate = DateTime.fromMillisecondsSinceEpoch(loan.createdAtMs);
    content.add(
      pw.Center(
        child: pw.Text(
          _formatDate(createdDate),
          style: pw.TextStyle(font: baseFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === DATOS DEL CLIENTE ===
    content.add(
      pw.Text(
        'CLIENTE:',
        style: pw.TextStyle(font: boldFont, fontSize: normalSize),
      ),
    );
    content.add(
      pw.Text(
        loanDetail.clientName,
        style: pw.TextStyle(font: baseFont, fontSize: normalSize),
      ),
    );

    content.add(separator);

    // === DETALLES DEL PRÉSTAMO ===
    content.add(
      pw.Text(
        'DETALLES DEL PRÉSTAMO:',
        style: pw.TextStyle(font: boldFont, fontSize: normalSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      _buildRow('Tipo:', _translateLoanType(loan.type), baseFont, normalSize),
    );
    content.add(
      _buildRow(
        'Capital:',
        _formatCurrency(loan.principal),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Tasa de interés:',
        '${loan.interestRate}%',
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Modo:',
        _translateInterestMode(loan.interestMode),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Frecuencia:',
        _translateFrequency(loan.frequency),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow('Cuotas:', '${loan.installmentsCount}', baseFont, normalSize),
    );

    final startDate = DateTime.fromMillisecondsSinceEpoch(loan.startDateMs);
    content.add(
      _buildRow(
        'Fecha inicio:',
        _formatDateShort(startDate),
        baseFont,
        normalSize,
      ),
    );

    content.add(separator);

    // === TOTALES ===
    content.add(
      _buildRow(
        'Total a pagar:',
        _formatCurrency(loan.totalDue),
        boldFont,
        normalSize,
      ),
    );

    if (loanDetail.installments.isNotEmpty) {
      final cuotaAmount = loan.totalDue / loan.installmentsCount;
      content.add(
        _buildRow('Cuota:', _formatCurrency(cuotaAmount), baseFont, normalSize),
      );
    }

    content.add(separator);

    // === GARANTÍA (si aplica) ===
    if (loanDetail.collateral != null) {
      final col = loanDetail.collateral!;
      content.add(
        pw.Text(
          'GARANTÍA:',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      );
      content.add(
        pw.Text(
          col.description,
          style: pw.TextStyle(font: baseFont, fontSize: normalSize),
        ),
      );
      if (col.serial != null && col.serial!.isNotEmpty) {
        content.add(
          pw.Text(
            'Serial: ${col.serial}',
            style: pw.TextStyle(font: baseFont, fontSize: smallSize),
          ),
        );
      }
      if (col.estimatedValue != null) {
        content.add(
          pw.Text(
            'Valor est.: ${_formatCurrency(col.estimatedValue!)}',
            style: pw.TextStyle(font: baseFont, fontSize: smallSize),
          ),
        );
      }
      content.add(separator);
    }

    // === CALENDARIO DE PAGOS ===
    content.add(
      pw.Text(
        'CALENDARIO DE PAGOS:',
        style: pw.TextStyle(font: boldFont, fontSize: smallSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '#',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
          pw.Text(
            'FECHA',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
          pw.Text(
            'MONTO',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
        ],
      ),
    );

    for (final inst in loanDetail.installments) {
      final dueDate = DateTime.fromMillisecondsSinceEpoch(inst.dueDateMs);
      content.add(
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${inst.number}',
              style: pw.TextStyle(font: baseFont, fontSize: smallSize),
            ),
            pw.Text(
              _formatDateShort(dueDate),
              style: pw.TextStyle(font: baseFont, fontSize: smallSize),
            ),
            pw.Text(
              _formatCurrency(inst.amountDue),
              style: pw.TextStyle(font: baseFont, fontSize: smallSize),
            ),
          ],
        ),
      );
    }

    content.add(separator);

    // === NOTA (si existe) ===
    if (loan.note != null && loan.note!.isNotEmpty) {
      content.add(
        pw.Text(
          'Nota: ${loan.note}',
          style: pw.TextStyle(
            font: baseFont,
            fontSize: smallSize,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
      );
      content.add(separator);
    }

    // === ATENDIDO POR ===
    if (cashierName != null && cashierName.isNotEmpty) {
      content.add(
        pw.Text(
          'Atendido por: $cashierName',
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
        ),
      );
    }

    // === FOOTER ===
    content.add(pw.SizedBox(height: 8));
    content.add(
      pw.Center(
        child: pw.Text(
          settings.footerMessage,
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );

    // Espacio para firmas
    content.add(pw.SizedBox(height: 20));
    content.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            children: [
              pw.Container(width: 80, height: 1, color: PdfColors.black),
              pw.Text(
                'Cliente',
                style: pw.TextStyle(font: baseFont, fontSize: smallSize),
              ),
            ],
          ),
          pw.Column(
            children: [
              pw.Container(width: 80, height: 1, color: PdfColors.black),
              pw.Text(
                'Negocio',
                style: pw.TextStyle(font: baseFont, fontSize: smallSize),
              ),
            ],
          ),
        ],
      ),
    );

    if (settings.autoCut == 1) {
      content.add(pw.SizedBox(height: 30));
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          pageWidth,
          double.infinity,
          marginLeft: settings.leftMargin * PdfPageFormat.mm + 2,
          marginRight: settings.rightMargin * PdfPageFormat.mm + 2,
          marginTop: 4,
          marginBottom: 4,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          mainAxisSize: pw.MainAxisSize.min,
          children: content,
        ),
      ),
    );

    return doc;
  }

  /// Genera PDF del recibo de pago
  static pw.Document _generatePaymentReceiptPdf({
    required LoanDetailDto loanDetail,
    required LoanPaymentModel payment,
    required double newBalance,
    required PrinterSettingsModel settings,
    String? cashierName,
  }) {
    final doc = pw.Document();
    final loan = loanDetail.loan;

    final double pageWidth = settings.paperWidthMm * PdfPageFormat.mm;
    final baseFont = pw.Font.courier();
    final boldFont = pw.Font.courierBold();

    final double titleSize = settings.paperWidthMm == 80 ? 12.0 : 10.0;
    final double normalSize = settings.paperWidthMm == 80 ? 9.0 : 8.0;
    final double smallSize = settings.paperWidthMm == 80 ? 8.0 : 7.0;

    final content = <pw.Widget>[];
    final separator = pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Text(
        '-' * settings.charsPerLine,
        style: pw.TextStyle(font: baseFont, fontSize: smallSize),
      ),
    );

    // === HEADER ===
    final businessName = _resolveBusinessName(settings.headerBusinessName);
    content.add(
      pw.Center(
        child: pw.Text(
          businessName.toUpperCase(),
          style: pw.TextStyle(font: boldFont, fontSize: titleSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );

    if ((settings.headerPhone ?? '').isNotEmpty) {
      content.add(
        pw.Center(
          child: pw.Text(
            'Tel: ${settings.headerPhone}',
            style: pw.TextStyle(font: baseFont, fontSize: normalSize),
          ),
        ),
      );
    }

    content.add(separator);

    // === TÍTULO ===
    content.add(
      pw.Center(
        child: pw.Text(
          '*** RECIBO DE PAGO ***',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );
    content.add(
      pw.Center(
        child: pw.Text(
          'Pago #${payment.id ?? "---"}',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === FECHA Y HORA ===
    final paymentDate = DateTime.fromMillisecondsSinceEpoch(payment.paidAtMs);
    content.add(
      pw.Center(
        child: pw.Text(
          _formatDate(paymentDate),
          style: pw.TextStyle(font: baseFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === DATOS DEL CLIENTE ===
    content.add(
      _buildRow('Cliente:', loanDetail.clientName, baseFont, normalSize),
    );
    content.add(_buildRow('Préstamo #:', '${loan.id}', baseFont, normalSize));

    content.add(separator);

    // === DETALLE DEL PAGO ===
    content.add(
      pw.Text(
        'DETALLE DEL PAGO:',
        style: pw.TextStyle(font: boldFont, fontSize: normalSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      _buildRow(
        'Método:',
        _translatePaymentMethod(payment.method),
        baseFont,
        normalSize,
      ),
    );

    content.add(pw.SizedBox(height: 4));
    content.add(
      _buildRow(
        'MONTO PAGADO:',
        _formatCurrency(payment.amount),
        boldFont,
        titleSize,
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(separator);

    // === ESTADO DEL PRÉSTAMO ===
    content.add(
      pw.Text(
        'ESTADO DEL PRÉSTAMO:',
        style: pw.TextStyle(font: boldFont, fontSize: normalSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      _buildRow(
        'Total préstamo:',
        _formatCurrency(loan.totalDue),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Pagado antes:',
        _formatCurrency(loan.totalDue - loan.balance),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Este pago:',
        _formatCurrency(payment.amount),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Nuevo balance:',
        _formatCurrency(newBalance),
        boldFont,
        normalSize,
      ),
    );

    if (newBalance <= 0) {
      content.add(pw.SizedBox(height: 8));
      content.add(
        pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
            child: pw.Text(
              '*** PRÉSTAMO PAGADO ***',
              style: pw.TextStyle(font: boldFont, fontSize: normalSize),
            ),
          ),
        ),
      );
    }

    content.add(separator);

    // === NOTA (si existe) ===
    if (payment.note != null && payment.note!.isNotEmpty) {
      content.add(
        pw.Text(
          'Nota: ${payment.note}',
          style: pw.TextStyle(
            font: baseFont,
            fontSize: smallSize,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
      );
      content.add(separator);
    }

    // === ATENDIDO POR ===
    if (cashierName != null && cashierName.isNotEmpty) {
      content.add(
        pw.Text(
          'Recibido por: $cashierName',
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
        ),
      );
    }

    // === FOOTER ===
    content.add(pw.SizedBox(height: 8));
    content.add(
      pw.Center(
        child: pw.Text(
          settings.footerMessage,
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );
    content.add(pw.SizedBox(height: 4));
    content.add(
      pw.Center(
        child: pw.Text(
          'Conserve este recibo',
          style: pw.TextStyle(
            font: baseFont,
            fontSize: smallSize,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
      ),
    );

    if (settings.autoCut == 1) {
      content.add(pw.SizedBox(height: 30));
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          pageWidth,
          double.infinity,
          marginLeft: settings.leftMargin * PdfPageFormat.mm + 2,
          marginRight: settings.rightMargin * PdfPageFormat.mm + 2,
          marginTop: 4,
          marginBottom: 4,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          mainAxisSize: pw.MainAxisSize.min,
          children: content,
        ),
      ),
    );

    return doc;
  }

  /// Genera PDF del recibo de pago (versión simplificada)
  static pw.Document _generateSimplePaymentReceiptPdf({
    required int loanId,
    required String clientName,
    required double amount,
    required String method,
    required double newBalance,
    required DateTime date,
    required PrinterSettingsModel settings,
    String? cashierName,
  }) {
    final doc = pw.Document();

    final double pageWidth = settings.paperWidthMm * PdfPageFormat.mm;
    final baseFont = pw.Font.courier();
    final boldFont = pw.Font.courierBold();

    final double titleSize = settings.paperWidthMm == 80 ? 12.0 : 10.0;
    final double normalSize = settings.paperWidthMm == 80 ? 9.0 : 8.0;
    final double smallSize = settings.paperWidthMm == 80 ? 8.0 : 7.0;

    final content = <pw.Widget>[];
    final separator = pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Text(
        '-' * settings.charsPerLine,
        style: pw.TextStyle(font: baseFont, fontSize: smallSize),
      ),
    );

    // === HEADER ===
    final businessName = _resolveBusinessName(settings.headerBusinessName);
    content.add(
      pw.Center(
        child: pw.Text(
          businessName.toUpperCase(),
          style: pw.TextStyle(font: boldFont, fontSize: titleSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );

    if ((settings.headerPhone ?? '').isNotEmpty) {
      content.add(
        pw.Center(
          child: pw.Text(
            'Tel: ${settings.headerPhone}',
            style: pw.TextStyle(font: baseFont, fontSize: normalSize),
          ),
        ),
      );
    }

    content.add(separator);

    // === TÍTULO ===
    content.add(
      pw.Center(
        child: pw.Text(
          '*** RECIBO DE PAGO ***',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === FECHA Y HORA ===
    content.add(
      pw.Center(
        child: pw.Text(
          _formatDate(date),
          style: pw.TextStyle(font: baseFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === DATOS DEL CLIENTE ===
    content.add(_buildRow('Cliente:', clientName, baseFont, normalSize));
    content.add(_buildRow('Préstamo #:', '$loanId', baseFont, normalSize));

    content.add(separator);

    // === DETALLE DEL PAGO ===
    content.add(
      pw.Text(
        'DETALLE DEL PAGO:',
        style: pw.TextStyle(font: boldFont, fontSize: normalSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      _buildRow(
        'Método:',
        _translatePaymentMethod(method),
        baseFont,
        normalSize,
      ),
    );

    content.add(pw.SizedBox(height: 4));
    content.add(
      _buildRow('MONTO PAGADO:', _formatCurrency(amount), boldFont, titleSize),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(separator);

    // === NUEVO BALANCE ===
    content.add(
      _buildRow(
        'NUEVO SALDO:',
        _formatCurrency(newBalance),
        boldFont,
        normalSize,
      ),
    );

    if (newBalance <= 0) {
      content.add(pw.SizedBox(height: 8));
      content.add(
        pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
            child: pw.Text(
              '*** PRÉSTAMO PAGADO ***',
              style: pw.TextStyle(font: boldFont, fontSize: normalSize),
            ),
          ),
        ),
      );
    }

    content.add(separator);

    // === ATENDIDO POR ===
    if (cashierName != null && cashierName.isNotEmpty) {
      content.add(
        pw.Text(
          'Recibido por: $cashierName',
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
        ),
      );
    }

    // === FOOTER ===
    content.add(pw.SizedBox(height: 8));
    content.add(
      pw.Center(
        child: pw.Text(
          settings.footerMessage,
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );
    content.add(pw.SizedBox(height: 4));
    content.add(
      pw.Center(
        child: pw.Text(
          '¡Gracias por su pago!',
          style: pw.TextStyle(
            font: baseFont,
            fontSize: smallSize,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
      ),
    );

    if (settings.autoCut == 1) {
      content.add(pw.SizedBox(height: 30));
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          pageWidth,
          double.infinity,
          marginLeft: settings.leftMargin * PdfPageFormat.mm + 2,
          marginRight: settings.rightMargin * PdfPageFormat.mm + 2,
          marginTop: 4,
          marginBottom: 4,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          mainAxisSize: pw.MainAxisSize.min,
          children: content,
        ),
      ),
    );

    return doc;
  }

  /// Genera PDF del estado de cuenta
  static pw.Document _generateLoanStatementPdf({
    required LoanDetailDto loanDetail,
    required PrinterSettingsModel settings,
    String? cashierName,
  }) {
    final doc = pw.Document();
    final loan = loanDetail.loan;

    final double pageWidth = settings.paperWidthMm * PdfPageFormat.mm;
    final baseFont = pw.Font.courier();
    final boldFont = pw.Font.courierBold();

    final double titleSize = settings.paperWidthMm == 80 ? 12.0 : 10.0;
    final double normalSize = settings.paperWidthMm == 80 ? 9.0 : 8.0;
    final double smallSize = settings.paperWidthMm == 80 ? 8.0 : 7.0;

    final content = <pw.Widget>[];
    final separator = pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Text(
        '-' * settings.charsPerLine,
        style: pw.TextStyle(font: baseFont, fontSize: smallSize),
      ),
    );

    // === HEADER ===
    final businessName = _resolveBusinessName(settings.headerBusinessName);
    content.add(
      pw.Center(
        child: pw.Text(
          businessName.toUpperCase(),
          style: pw.TextStyle(font: boldFont, fontSize: titleSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );

    content.add(separator);

    // === TÍTULO ===
    content.add(
      pw.Center(
        child: pw.Text(
          '*** ESTADO DE CUENTA ***',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );
    content.add(
      pw.Center(
        child: pw.Text(
          'Préstamo #${loan.id}',
          style: pw.TextStyle(font: boldFont, fontSize: normalSize),
        ),
      ),
    );

    content.add(separator);

    // === FECHA DE IMPRESIÓN ===
    content.add(
      pw.Center(
        child: pw.Text(
          'Fecha: ${_formatDate(DateTime.now())}',
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
        ),
      ),
    );

    content.add(separator);

    // === DATOS DEL CLIENTE ===
    content.add(
      _buildRow('Cliente:', loanDetail.clientName, baseFont, normalSize),
    );

    content.add(separator);

    // === RESUMEN DEL PRÉSTAMO ===
    content.add(
      pw.Text(
        'RESUMEN:',
        style: pw.TextStyle(font: boldFont, fontSize: normalSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      _buildRow(
        'Capital:',
        _formatCurrency(loan.principal),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow('Interés:', '${loan.interestRate}%', baseFont, normalSize),
    );
    content.add(
      _buildRow(
        'Total deuda:',
        _formatCurrency(loan.totalDue),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Total pagado:',
        _formatCurrency(loan.totalDue - loan.balance),
        baseFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow(
        'Balance:',
        _formatCurrency(loan.balance),
        boldFont,
        normalSize,
      ),
    );
    content.add(
      _buildRow('Estado:', _translateStatus(loan.status), baseFont, normalSize),
    );

    content.add(separator);

    // === CUOTAS ===
    content.add(
      pw.Text(
        'CUOTAS:',
        style: pw.TextStyle(font: boldFont, fontSize: smallSize),
      ),
    );
    content.add(pw.SizedBox(height: 4));

    content.add(
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '#',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
          pw.Text(
            'FECHA',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
          pw.Text(
            'DEBE',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
          pw.Text(
            'ESTADO',
            style: pw.TextStyle(font: boldFont, fontSize: smallSize),
          ),
        ],
      ),
    );

    for (final inst in loanDetail.installments) {
      final dueDate = DateTime.fromMillisecondsSinceEpoch(inst.dueDateMs);
      final statusIcon = inst.isPaid
          ? '✓'
          : (inst.isPartial ? '~' : (inst.isOverdue ? '!' : ' '));
      content.add(
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${inst.number}',
              style: pw.TextStyle(font: baseFont, fontSize: smallSize),
            ),
            pw.Text(
              _formatDateShort(dueDate),
              style: pw.TextStyle(font: baseFont, fontSize: smallSize),
            ),
            pw.Text(
              _formatCurrency(inst.remainingAmount),
              style: pw.TextStyle(font: baseFont, fontSize: smallSize),
            ),
            pw.Text(
              statusIcon,
              style: pw.TextStyle(font: boldFont, fontSize: smallSize),
            ),
          ],
        ),
      );
    }

    content.add(separator);

    // === HISTORIAL DE PAGOS ===
    if (loanDetail.payments.isNotEmpty) {
      content.add(
        pw.Text(
          'HISTORIAL DE PAGOS:',
          style: pw.TextStyle(font: boldFont, fontSize: smallSize),
        ),
      );
      content.add(pw.SizedBox(height: 4));

      for (final pay in loanDetail.payments) {
        final payDate = DateTime.fromMillisecondsSinceEpoch(pay.paidAtMs);
        content.add(
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                _formatDateShort(payDate),
                style: pw.TextStyle(font: baseFont, fontSize: smallSize),
              ),
              pw.Text(
                _formatCurrency(pay.amount),
                style: pw.TextStyle(font: baseFont, fontSize: smallSize),
              ),
              pw.Text(
                _translatePaymentMethod(
                  pay.method,
                ).substring(0, 3).toUpperCase(),
                style: pw.TextStyle(font: baseFont, fontSize: smallSize),
              ),
            ],
          ),
        );
      }

      content.add(separator);
    }

    // === ATENDIDO POR ===
    if (cashierName != null && cashierName.isNotEmpty) {
      content.add(
        pw.Text(
          'Impreso por: $cashierName',
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
        ),
      );
    }

    // === FOOTER ===
    content.add(pw.SizedBox(height: 8));
    content.add(
      pw.Center(
        child: pw.Text(
          settings.footerMessage,
          style: pw.TextStyle(font: baseFont, fontSize: smallSize),
          textAlign: pw.TextAlign.center,
        ),
      ),
    );

    if (settings.autoCut == 1) {
      content.add(pw.SizedBox(height: 30));
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          pageWidth,
          double.infinity,
          marginLeft: settings.leftMargin * PdfPageFormat.mm + 2,
          marginRight: settings.rightMargin * PdfPageFormat.mm + 2,
          marginTop: 4,
          marginBottom: 4,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          mainAxisSize: pw.MainAxisSize.min,
          children: content,
        ),
      ),
    );

    return doc;
  }

  // === HELPERS ===
  static pw.Widget _buildRow(
    String label,
    String value,
    pw.Font font,
    double fontSize,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: font, fontSize: fontSize),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(font: font, fontSize: fontSize),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year;
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    final s = date.second.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$min:$s';
  }

  static String _formatDateShort(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year;
    return '$d/$m/$y';
  }

  static String _formatCurrency(double value) {
    return '\$${value.toStringAsFixed(2)}';
  }

  static String _translateLoanType(String type) {
    switch (type) {
      case 'secured':
        return 'Con Garantía';
      case 'unsecured':
        return 'Sin Garantía';
      default:
        return type;
    }
  }

  static String _translateInterestMode(String mode) {
    switch (mode) {
      case 'interest_per_installment':
        return 'Por Cuota';
      case 'fixed_interest':
        return 'Fijo';
      default:
        return mode;
    }
  }

  static String _translateFrequency(String freq) {
    switch (freq) {
      case 'weekly':
        return 'Semanal';
      case 'biweekly':
        return 'Quincenal';
      case 'monthly':
        return 'Mensual';
      case 'single':
        return 'Pago Único';
      default:
        return freq;
    }
  }

  static String _translatePaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Efectivo';
      case 'card':
        return 'Tarjeta';
      case 'transfer':
        return 'Transferencia';
      default:
        return method;
    }
  }

  static String _translateStatus(String status) {
    switch (status) {
      case 'OPEN':
        return 'Activo';
      case 'OVERDUE':
        return 'Vencido';
      case 'PAID':
        return 'Pagado';
      case 'CANCELLED':
        return 'Cancelado';
      default:
        return status;
    }
  }
}
