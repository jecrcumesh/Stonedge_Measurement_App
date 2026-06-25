import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../repositories/challan_repository.dart';
import '../repositories/company_settings_repository.dart';
import '../repositories/measurement_repository.dart';

class PdfExportService {
  final ChallanRepository _challanRepository =
      ChallanRepository();

  final MeasurementRepository _measurementRepository =
      MeasurementRepository();

  final CompanySettingsRepository
      _companyRepository =
      CompanySettingsRepository();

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

    final measurements =
        await _measurementRepository
            .loadMeasurementSet(
      challanId,
    );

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
      _blankGroupHeader(),

      _groupHeader('-----'),
      _groupHeader('GROSS'),
      _groupHeader('-----'),

      _groupHeader('-----'),
      _groupHeader('LESS-1'),
      _groupHeader('-----'),

      _groupHeader('-----'),
      _groupHeader('LESS-2'),
      _groupHeader('-----'),

      _groupHeader('-----'),
      _groupHeader('LESS-3'),
      _groupHeader('-----'),

      _groupHeader('NET'),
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

      _headerCell('L'),
      _headerCell('W'),
      _coloredHeaderCell(
  'SqFt',
  PdfColor(1.00,0.88,0.55),
),

      _headerCell('L'),
      _headerCell('W'),
      _coloredHeaderCell(
  'SqFt',
  PdfColor(0.72,0.88,0.67),
),

      _headerCell('L'),
      _headerCell('W'),
      _coloredHeaderCell(
  'SqFt',
  PdfColor(0.98,0.75,0.42),
),

      _headerCell('Net SqFt'),
    ],
  ),
];

    int sr = 1;

    for (final item in measurements) {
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

      _coloredCell(l1L == 0 ? '-' : l1L.toStringAsFixed(2), PdfColor(1.00,0.97,0.86),),
      _coloredCell(l1W == 0 ? '-' : l1W.toStringAsFixed(2), PdfColor(1.00,0.97,0.86),),
      _coloredCell(l1Sq == 0 ? '-' : l1Sq.toStringAsFixed(2), PdfColor(1.00,0.88,0.55),),

      _coloredCell(l2L == 0 ? '-' : l2L.toStringAsFixed(2),PdfColor(0.90,0.96,0.88),),
      _coloredCell(l2W == 0 ? '-' : l2W.toStringAsFixed(2),PdfColor(0.90,0.96,0.88),),
      _coloredCell(l2Sq == 0 ? '-' : l2Sq.toStringAsFixed(2),PdfColor(0.72,0.88,0.67),),

      _coloredCell(l3L == 0 ? '-' : l3L.toStringAsFixed(2),PdfColor(0.99,0.93,0.84),),
      _coloredCell(l3W == 0 ? '-' : l3W.toStringAsFixed(2),PdfColor(0.99,0.93,0.84),),
      _coloredCell(l3Sq == 0 ? '-' : l3Sq.toStringAsFixed(2),PdfColor(0.98,0.75,0.42),),

      _coloredCell(net.toStringAsFixed(2),PdfColor(0.90,0.90,0.90),),
    ],
  ),
);

      sr++;
    }

    pdf.addPage(
  pw.MultiPage(
    pageFormat:
        PdfPageFormat.a4.landscape,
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
            challan.material,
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


pw.SizedBox(height: 1),


  pw.Table(
  border: pw.TableBorder(
    top: pw.BorderSide(
      width: 1.5,
    ),
    bottom: pw.BorderSide(
      width: 1.5,
    ),
    left: pw.BorderSide(
      width: 1.5,
    ),
    right: pw.BorderSide(
      width: 1.5,
    ),
    horizontalInside:
        pw.BorderSide(
      width: 1.0,
    ),
    verticalInside:
        pw.BorderSide(
      width: 1.2,
    ),
  ),
            children: tableRows,
          ),

          pw.SizedBox(height: 20),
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
    'Summary',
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
      '${directory.path}/${challan.challanNo}_${safeCustomer}_${safeDate}.pdf',
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

    return file.path;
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
  ),
  alignment: pw.Alignment.center,
  padding: const pw.EdgeInsets.symmetric(
    vertical: 7,
    horizontal: 4,
  ),
  child: pw.Text(
    value,
    textAlign: pw.TextAlign.center,
  ),
);
}

static pw.Widget _groupHeader(
  String value,
) {
  return pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(
      vertical: 8,
    ),
    child: pw.Text(
      value,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 11,
        letterSpacing: 1.5,
      ),
    ),
  );
}
static pw.Widget _blankGroupHeader() {
  return pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(
      vertical: 8,
    ),
  );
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
  ),
  alignment: pw.Alignment.center,
  padding: const pw.EdgeInsets.symmetric(
    vertical: 8,
    horizontal: 4,
  ),
  child: pw.Text(
    value,
    textAlign: pw.TextAlign.center,
    style: pw.TextStyle(
      fontWeight: pw.FontWeight.bold,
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
    ),
    padding: const pw.EdgeInsets.symmetric(
      vertical: 8,
      horizontal: 4,
    ),
    child: pw.Text(
      value,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );
}
}