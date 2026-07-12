import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../repositories/challan_repository.dart';
import '../repositories/company_settings_repository.dart';
import '../repositories/measurement_repository.dart';
import '../repositories/material_repository.dart';

// Result of building one material section's
// table (group header + data rows) as PDF
// widgets, plus its totals so the caller can
// roll them up into a grand total across all
// sections.
class _PdfSectionResult {
  final List<pw.Widget> widgets;
  final double totalGross;
  final double totalLess;
  final double totalNet;

  _PdfSectionResult({
    required this.widgets,
    required this.totalGross,
    required this.totalLess,
    required this.totalNet,
  });
}

class PdfExportService {
  final ChallanRepository _challanRepository =
      ChallanRepository();

  final MeasurementRepository _measurementRepository =
      MeasurementRepository();

  final CompanySettingsRepository
      _companyRepository =
      CompanySettingsRepository();

  final MaterialRepository _materialRepository =
      MaterialRepository();

  Future<String> exportChallanPdf(
    int challanId,
  ) async {
    final challan =
        await _challanRepository.getById(
      challanId,
    );

    if (challan == null) {
      throw Exception(
        'Challan not found',
      );
    }

    final settings =
        await _companyRepository
            .getSettings();

    // A challan may have several material
    // sections (e.g. multiple marble
    // qualities) under one Challan No. Legacy
    // challans have none, and export exactly
    // as before using challan.material.
    final materials =
        await _materialRepository.getByChallan(
      challanId,
    );

    final isGranite =
        challan.material == 'Granite';

    pw.MemoryImage? logo;

final logoFile = File(
  settings.logoPath,
);


if (settings.logoPath.isNotEmpty &&
    await logoFile.exists()) {
      final bytes =
          await File(
        settings.logoPath,
      ).readAsBytes();

      logo =
          pw.MemoryImage(
        Uint8List.fromList(bytes),
      );
    }

    final pdf = pw.Document();

    // Build every material section's table
    // (just one, for legacy single-material
    // challans) and roll their totals up into
    // a grand total.
    final sectionWidgets = <pw.Widget>[];

    double totalGross = 0;
    double totalLess = 0;
    double totalNet = 0;

    if (materials.isEmpty) {
      final measurements =
          await _measurementRepository
              .loadMeasurementSet(
        challanId,
      );

      final result = _buildSectionTable(
        measurements,
        isGranite: isGranite,
      );

      sectionWidgets.addAll(result.widgets);
      totalGross = result.totalGross;
      totalLess = result.totalLess;
      totalNet = result.totalNet;
    } else {
      for (final material in materials) {
        final sectionData =
            await _measurementRepository
                .loadMeasurementSet(
          challanId,
          materialId: material.id,
        );

        final result = _buildSectionTable(
          sectionData,
          isGranite: material.isGranite,
          sectionLabel:
              material.displayLabel,
        );

        sectionWidgets.addAll(result.widgets);

        totalGross += result.totalGross;
        totalLess += result.totalLess;
        totalNet += result.totalNet;
      }
    }

    final materialDisplay = materials.isEmpty
        ? challan.material
        : (materials.length == 1
            ? materials.first.displayLabel
            : '${materials.length} Materials (see below)');

    final summaryTitle = materials.isEmpty
        ? 'Summary'
        : 'Grand Total (All Materials)';

    pdf.addPage(
  pw.MultiPage(
    // Tighter margins than the default free up
    // more usable width so the wider (14
    // column) table has room to fit A4 without
    // needing to be shrunk at print time.
    pageFormat:
        PdfPageFormat.a4.landscape.copyWith(
      marginLeft: 20,
      marginRight: 20,
      marginTop: 24,
      marginBottom: 24,
    ),
        build: (context) => [
          pw.Container(
            padding:
                const pw.EdgeInsets.all(
                    12),
            decoration:
                pw.BoxDecoration(
              border:
                  pw.Border.all(),
            ),
            child: pw.Row(
  crossAxisAlignment:
      pw.CrossAxisAlignment
          .center,
  children: [
                if (logo != null)
  pw.Container(
    width: 80,
    height: 80,
    alignment:
        pw.Alignment.center,
    child:
        pw.Image(logo),
  ),

                if (logo != null)
                  pw.SizedBox(
                    width: 20,
                  ),

                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment:
                        pw.CrossAxisAlignment
                            .start,
                    children: [
                      pw.Text(
  settings.companyName,
  style: pw.TextStyle(
    fontSize: 20,
    fontWeight:
        pw.FontWeight.bold,
  ),
),

pw.Text(
  settings.address,
),

pw.SizedBox(height: 4),

pw.Row(
  children: [
    pw.Text(
      'Phone : ',
      style: pw.TextStyle(
        fontWeight:
            pw.FontWeight.bold,
      ),
    ),
    pw.Text(
      settings.phone,
    ),
  ],
),

pw.Row(
  children: [
    pw.Text(
      'Email : ',
      style: pw.TextStyle(
        fontWeight:
            pw.FontWeight.bold,
      ),
    ),
    pw.Text(
      settings.email,
    ),
  ],
),

pw.Row(
  children: [
    pw.Text(
      'Web : ',
      style: pw.TextStyle(
        fontWeight:
            pw.FontWeight.bold,
      ),
    ),
    pw.Text(
      settings.website,
    ),
  ],
),

pw.Row(
  children: [
    pw.Text(
      'GSTIN : ',
      style: pw.TextStyle(
        fontWeight:
            pw.FontWeight.bold,
      ),
    ),
    pw.Text(
      settings.gstin,
    ),
  ],
),

pw.SizedBox(height: 4),

                    ],
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Center(
            child: pw.Text(
              'MEASUREMENT SHEET',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight:
                    pw.FontWeight.bold,
              ),
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Container(
            width: double.infinity,
            padding:
                const pw.EdgeInsets.all(
                    10),
            decoration:
                pw.BoxDecoration(
              border:
                  pw.Border.all(),
            ),
            child: pw.Column(
              crossAxisAlignment:
                  pw.CrossAxisAlignment
                      .start,
              children: [
                pw.Text(
                  'Challan Details',
                  style:
                      pw.TextStyle(
                    fontWeight:
                        pw.FontWeight
                            .bold,
                  ),
                ),

                pw.SizedBox(
                  height: 8,
                ),

pw.Row(
  crossAxisAlignment:
      pw.CrossAxisAlignment.start,
  children: [

    pw.Expanded(
      child: pw.Column(
        children: [

          _detailRow(
            'Challan No',
            challan.challanNo,
          ),

          _detailRow(
            'Customer',
            challan.customerName,
          ),

          _detailRow(
            'Vehicle No',
            challan.vehicleNo,
          ),
        ],
      ),
    ),

    pw.SizedBox(width: 60),

    pw.Expanded(
      child: pw.Column(
        children: [

          _detailRow(
            'Date',
            challan.date,
          ),

          _detailRow(
            'Material',
            materialDisplay,
          ),

          _detailRow(
            'Remarks',
            challan.remarks,
          ),
        ],
      ),
    ),
  ],
),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          ...sectionWidgets,

        pw.Row(
  crossAxisAlignment:
      pw.CrossAxisAlignment.start,
  children: [
          pw.Container(
            width: 400,
            padding:
                const pw.EdgeInsets.all(
                    10),
            decoration:
                pw.BoxDecoration(
              border:
                  pw.Border.all(),
            ),
            child: pw.Column(
              crossAxisAlignment:
                  pw.CrossAxisAlignment
                      .start,
              children: [
                pw.Center(
  child: pw.Text(
    summaryTitle,
    style: pw.TextStyle(
      fontWeight:
          pw.FontWeight.bold,
    ),
  ),
),

                pw.SizedBox(
                  height: 8,
                ),

pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [
    pw.Text(
      'Total Gross SqFt :',
    ),
    pw.Text(
      totalGross.toStringAsFixed(2),
    ),
  ],
),
                    if (totalLess > 0)
                      pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [
    pw.Text(
      'Total Less SqFt :',
    ),
    pw.Text(
      totalLess.toStringAsFixed(2),
    ),
  ],
),

                    pw.Row(
  mainAxisAlignment:
      pw.MainAxisAlignment.spaceBetween,
  children: [
    pw.Text(
      'Total Net SqFt :',
    ),
    pw.Text(
      totalNet.toStringAsFixed(2),
    ),
  ],
),
              ],
            ),
          ),

pw.SizedBox(width: 20),
pw.Container(
  width: 260,
  padding:
      const pw.EdgeInsets.all(8),
  decoration:
      pw.BoxDecoration(
    border:
        pw.Border.all(),
  ),
  child: pw.Row(
    mainAxisAlignment:
        pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(
        'Prepared By',
        style: pw.TextStyle(
          fontWeight:
              pw.FontWeight.bold,
        ),
      ),
      pw.Text(
        'Stonedge Team',
      ),
    ],
  ),
),
],
),
pw.SizedBox(height: 8),

pw.Text(
  'All dimensions are in Inches',
),

pw.Text(
  '1 SqFt = 144 SqIn',
),

pw.SizedBox(height: 20),
          pw.SizedBox(height: 40),

          pw.Row(
            mainAxisAlignment:
                pw.MainAxisAlignment
                    .spaceBetween,
            children: [
              pw.Column(
                children: [
                  pw.Container(
                    width: 180,
                    child:
                        pw.Divider(),
                  ),
                  pw.Text(
                    'Customer Signature',
                  ),
                ],
              ),

              pw.Column(
                children: [
                  pw.Container(
                    width: 180,
                    child:
                        pw.Divider(),
                  ),
                  pw.Text(
                    'Authorized Signature',
                  ),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),


pw.Center(
  child: pw.Text(
    'THANK YOU FOR YOUR BUSINESS!',
    style: pw.TextStyle(
      fontSize: 14,
      fontWeight:
          pw.FontWeight.bold,
    ),
  ),
),

pw.SizedBox(height: 10),
          pw.Divider(),

          pw.Text(
            'Generated by Stonedge Measurement System',
            style:
                const pw.TextStyle(
              fontSize: 10,
            ),
                    ),
        ],
      ),
    );
    final directory =
        await getApplicationDocumentsDirectory();

    final safeCustomer =
        challan.customerName.replaceAll(
      RegExp(r'[\\/:*?"<>|]'),
      '_',
    );

    final safeDate =
        challan.date.replaceAll(
      '/',
      '-',
    );

    final file = File(
      '${directory.path}/${challan.challanNo}_${safeCustomer}_$safeDate.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file.path;
  }

  // Builds one material section's group
  // header + data-row table as a list of PDF
  // widgets (an optional title bar above the
  // table, the table itself, then a small
  // right-aligned subtotal line), along with
  // that section's totals. `sectionLabel` is
  // left null for legacy single-material
  // challans, which get exactly the original
  // (title-less) layout.
  static _PdfSectionResult _buildSectionTable(
    List<Map<String, dynamic>> measurementData, {
    required bool isGranite,
    String? sectionLabel,
  }) {
    // Only show as many "Less Area" column
    // groups as are actually used across this
    // section's rows (capped at 3, the max the
    // template supports). Granite never has
    // Less Areas at all.
    final visibleLessGroups = isGranite
        ? 0
        : _computeMaxLessAreas(measurementData);

    double totalGross = 0;
    double totalLess = 0;
    double totalNet = 0;

final tableRows = <pw.TableRow>[

  // GROUP HEADER
  pw.TableRow(
  decoration: pw.BoxDecoration(
    color: PdfColor(
      0.75,
      0.75,
      0.75,
    ),
  ),
    children: [
      _groupHeaderCell('', showLeftBorder: true),

      ..._mergedGroupHeader('GROSS'),

      if (visibleLessGroups >= 1)
        ..._mergedGroupHeader('LESS-1'),

      if (visibleLessGroups >= 2)
        ..._mergedGroupHeader('LESS-2'),

      if (visibleLessGroups >= 3)
        ..._mergedGroupHeader('LESS-3'),

      _groupHeaderCell(
        'NET',
        showLeftBorder: true,
      ),
    ],
  ),

  // COLUMN HEADER ROW
  pw.TableRow(
    children: [
      _headerCell('Sr'),

      _headerCell('L'),
      _headerCell('W'),
      _coloredHeaderCell(
  'Gross SqFt',
  PdfColor(0.72,0.88,0.67),
),

      if (visibleLessGroups >= 1) ...[
        _headerCell('L'),
        _headerCell('W'),
        _coloredHeaderCell(
    'SqFt',
    PdfColor(1.00,0.88,0.55),
  ),
      ],

      if (visibleLessGroups >= 2) ...[
        _headerCell('L'),
        _headerCell('W'),
        _coloredHeaderCell(
    'SqFt',
    PdfColor(0.72,0.88,0.67),
  ),
      ],

      if (visibleLessGroups >= 3) ...[
        _headerCell('L'),
        _headerCell('W'),
        _coloredHeaderCell(
    'SqFt',
    PdfColor(0.98,0.75,0.42),
  ),
      ],

      _headerCell('Net SqFt'),
    ],
  ),
];

    int sr = 1;

    for (final item in measurementData) {
      final measurement =
          item['measurement']
              as Map<String, dynamic>;

      final lessAreas =
          item['less_areas']
              as List<dynamic>;

      final length =
          (measurement['gross_length']
                  as num)
              .toDouble();

      final width =
          (measurement['gross_width']
                  as num)
              .toDouble();

      final gross =
          (length * width) / 144;

      double less = 0;
      double l1L = 0;
double l1W = 0;
double l1Sq = 0;

double l2L = 0;
double l2W = 0;
double l2Sq = 0;

double l3L = 0;
double l3W = 0;
double l3Sq = 0;

 for (
  int i = 0;
  i < lessAreas.length;
  i++
) {
  final area =
      lessAreas[i]
          as Map<String, dynamic>;

  final l =
      (area['length'] as num)
          .toDouble();

  final w =
      (area['width'] as num)
          .toDouble();

  final sq =
      (l * w) / 144;

  less += sq;

  if (i == 0) {
    l1L = l;
    l1W = w;
    l1Sq = sq;
  } else if (i == 1) {
    l2L = l;
    l2W = w;
    l2Sq = sq;
  } else if (i == 2) {
    l3L = l;
    l3W = w;
    l3Sq = sq;
  }
}

      final net = gross - less;

      totalGross += gross;
      totalLess += less;
      totalNet += net;

      tableRows.add(
  pw.TableRow(
    children: [
      _coloredCell(
  '$sr',
  PdfColor(
    0.95,
    0.95,
    0.95,
  ),
),

 _coloredCell(
  length.toStringAsFixed(2),
  PdfColor(0.90,0.96,0.88),   // Light Green
),

_coloredCell(
  width.toStringAsFixed(2),
  PdfColor(0.90,0.96,0.88),   // Light Green
),

_coloredCell(
  gross.toStringAsFixed(2),
  PdfColor(0.72,0.88,0.67),   // Dark Green
),

      if (visibleLessGroups >= 1) ...[
        _coloredCell(l1L == 0 ? '-' : l1L.toStringAsFixed(2), PdfColor(1.00,0.97,0.86),),
        _coloredCell(l1W == 0 ? '-' : l1W.toStringAsFixed(2), PdfColor(1.00,0.97,0.86),),
        _coloredCell(l1Sq == 0 ? '-' : l1Sq.toStringAsFixed(2), PdfColor(1.00,0.88,0.55),),
      ],

      if (visibleLessGroups >= 2) ...[
        _coloredCell(l2L == 0 ? '-' : l2L.toStringAsFixed(2),PdfColor(0.90,0.96,0.88),),
        _coloredCell(l2W == 0 ? '-' : l2W.toStringAsFixed(2),PdfColor(0.90,0.96,0.88),),
        _coloredCell(l2Sq == 0 ? '-' : l2Sq.toStringAsFixed(2),PdfColor(0.72,0.88,0.67),),
      ],

      if (visibleLessGroups >= 3) ...[
        _coloredCell(l3L == 0 ? '-' : l3L.toStringAsFixed(2),PdfColor(0.99,0.93,0.84),),
        _coloredCell(l3W == 0 ? '-' : l3W.toStringAsFixed(2),PdfColor(0.99,0.93,0.84),),
        _coloredCell(l3Sq == 0 ? '-' : l3Sq.toStringAsFixed(2),PdfColor(0.98,0.75,0.42),),
      ],

      _coloredCell(net.toStringAsFixed(2),PdfColor(0.90,0.90,0.90),),
    ],
  ),
);

      sr++;
    }

    final widgets = <pw.Widget>[];

    if (sectionLabel != null &&
        sectionLabel.trim().isNotEmpty) {
      widgets.add(
        pw.Container(
          width: double.infinity,
          margin:
              const pw.EdgeInsets.only(
            bottom: 8,
          ),
          padding:
              const pw.EdgeInsets.symmetric(
            vertical: 6,
            horizontal: 10,
          ),
          decoration: pw.BoxDecoration(
            color: PdfColor(
              0.102,
              0.235,
              0.369,
            ),
          ),
          child: pw.Text(
            'Material : $sectionLabel',
            style: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    widgets.add(
      pw.Table(
        // Proportional widths guarantee the
        // table always fills exactly the
        // printable page width, however many
        // Less Area groups are visible.
        columnWidths: _buildColumnWidths(
          visibleLessGroups,
        ),
        border: pw.TableBorder(
          top: pw.BorderSide(width: 1.5),
          bottom: pw.BorderSide(width: 1.5),
          left: pw.BorderSide(width: 1.5),
          right: pw.BorderSide(width: 1.5),
          horizontalInside:
              pw.BorderSide(width: 1.0),
          // No verticalInside here: vertical
          // column dividers are drawn per-cell
          // instead, which lets the
          // GROSS/LESS-N group header cells
          // selectively omit their internal
          // dividers so they render as one
          // merged box.
        ),
        children: tableRows,
      ),
    );

    widgets.add(
      pw.SizedBox(height: 6),
    );

    widgets.add(
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          visibleLessGroups > 0
              ? 'Gross: ${totalGross.toStringAsFixed(2)}   Less: ${totalLess.toStringAsFixed(2)}   Net: ${totalNet.toStringAsFixed(2)} SqFt'
              : 'Gross: ${totalGross.toStringAsFixed(2)}   Net: ${totalNet.toStringAsFixed(2)} SqFt',
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );

    widgets.add(
      pw.SizedBox(height: 18),
    );

    return _PdfSectionResult(
      widgets: widgets,
      totalGross: totalGross,
      totalLess: totalLess,
      totalNet: totalNet,
    );
  }

// Builds proportional (Flex) column widths for
// the measurement table so it always stretches
// to exactly fill the printable page width, no
// matter how many Less Area groups (0-3) are
// shown. Because the widths are relative, not
// fixed, the table can never overflow the A4
// page and needs no manual "fit to page"
// adjustment when printing.
static Map<int, pw.TableColumnWidth>
    _buildColumnWidths(
  int visibleLessGroups,
) {
  final widths = <int, pw.TableColumnWidth>{};
  int col = 0;

  widths[col++] =
      const pw.FlexColumnWidth(0.7); // Sr

  widths[col++] =
      const pw.FlexColumnWidth(1); // Gross L
  widths[col++] =
      const pw.FlexColumnWidth(1); // Gross W
  widths[col++] =
      const pw.FlexColumnWidth(
    1.3,
  ); // Gross SqFt

  for (
    int i = 0;
    i < visibleLessGroups;
    i++
  ) {
    widths[col++] =
        const pw.FlexColumnWidth(1); // L
    widths[col++] =
        const pw.FlexColumnWidth(1); // W
    widths[col++] =
        const pw.FlexColumnWidth(1.3); // SqFt
  }

  widths[col++] =
      const pw.FlexColumnWidth(1.3); // Net SqFt

  return widths;
}

// Finds the highest number of Less Areas
// used by any single measurement row, capped
// at 3 (the max the export template supports).
static int _computeMaxLessAreas(
  List<Map<String, dynamic>> measurements,
) {
  int maxCount = 0;

  for (final item in measurements) {
    final lessAreas =
        item['less_areas'] as List<dynamic>;

    if (lessAreas.length > maxCount) {
      maxCount = lessAreas.length;
    }
  }

  return maxCount > 3 ? 3 : maxCount;
}

static pw.Widget _detailRow(
  String label,
  String value,
) {
  return pw.Padding(
    padding:
        const pw.EdgeInsets.only(
      bottom: 4,
    ),
    child: pw.Row(
      children: [
        pw.SizedBox(
          width: 110,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight:
                  pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Text(':'),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Text(value),
        ),
      ],
    ),
  );
}

static pw.Widget _coloredCell(
  String value,
  PdfColor bg,
) {
 return pw.Container(

  decoration: pw.BoxDecoration(
    color: bg,
    border: const pw.Border(
      left: pw.BorderSide(width: 1.0),
    ),
  ),
  alignment: pw.Alignment.center,
  padding: const pw.EdgeInsets.symmetric(
    vertical: 6,
    horizontal: 3,
  ),
  child: pw.Text(
    value,
    textAlign: pw.TextAlign.center,
    style: const pw.TextStyle(fontSize: 8.5),
  ),
);
}

// Builds one cell of the group header row
// (e.g. the "GROSS" / "LESS-1" bands). Setting
// showLeftBorder to false omits that cell's
// left divider so a run of cells (dash, label,
// dash) reads as a single seamless merged box
// spanning the L/W/SqFt columns beneath it —
// the pdf package has no real column-span, so
// this is how the merge is simulated.
static pw.Widget _groupHeaderCell(
  String value, {
  bool showLeftBorder = true,
}) {
  return pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(
      vertical: 8,
    ),
    decoration: pw.BoxDecoration(
      border: pw.Border(
        left: showLeftBorder
            ? const pw.BorderSide(width: 1.2)
            : pw.BorderSide.none,
      ),
    ),
    child: pw.Text(
      value,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
        letterSpacing: 1.2,
      ),
    ),
  );
}

// The 3 cells (blank, label, blank) that
// together render as one merged group-header
// box over a Gross/Less area's L, W, SqFt
// columns.
static List<pw.Widget> _mergedGroupHeader(
  String label,
) {
  return [
    _groupHeaderCell('', showLeftBorder: true),
    _groupHeaderCell(
      label,
      showLeftBorder: false,
    ),
    _groupHeaderCell('', showLeftBorder: false),
  ];
}

static pw.Widget _headerCell(
  String value,
) {
  PdfColor bg =
      PdfColors.white;

  if (value.startsWith('Gross')) {
    bg = PdfColor(
      0.85,
      0.93,
      0.83,
    );
  } else if (
      value.startsWith('L1')) {
    bg = PdfColor(
      1.0,
      0.95,
      0.80,
    );
  } else if (
      value.startsWith('L2')) {
    bg = PdfColor(
      0.85,
      0.93,
      0.83,
    );
  } else if (
      value.startsWith('L3')) {
    bg = PdfColor(
      0.98,
      0.90,
      0.80,
    );
  } else if (
      value.contains('Net')) {
    bg = PdfColor(
      0.90,
      0.90,
      0.90,
    );
  }

  return pw.Container(
  decoration: pw.BoxDecoration(
    color: bg,
    border: const pw.Border(
      left: pw.BorderSide(width: 1.2),
    ),
  ),
  alignment: pw.Alignment.center,
  padding: const pw.EdgeInsets.symmetric(
    vertical: 6,
    horizontal: 3,
  ),
  child: pw.Text(
    value,
    textAlign: pw.TextAlign.center,
    style: pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
      fontSize: 9,
    ),
  ),
);
}

static pw.Widget _coloredHeaderCell(
  String value,
  PdfColor bgColor,
) {
  return pw.Container(
    alignment: pw.Alignment.center,
    decoration: pw.BoxDecoration(
      color: bgColor,
      border: const pw.Border(
        left: pw.BorderSide(width: 1.2),
      ),
    ),
    padding: const pw.EdgeInsets.symmetric(
      vertical: 6,
      horizontal: 3,
    ),
    child: pw.Text(
      value,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 9,
      ),
    ),
  );
}
}
