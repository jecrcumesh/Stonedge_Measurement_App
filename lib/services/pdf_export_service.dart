import 'dart:io';
import 'dart:typed_data';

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

    if (settings.logoPath.isNotEmpty &&
        await File(
          settings.logoPath,
        ).exists()) {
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
      pw.TableRow(
        children: [
          _headerCell('Sr No'),
          _headerCell('Length'),
          _headerCell('Width'),
          _headerCell('Gross'),
          _headerCell('Less'),
          _headerCell('Net'),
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

      for (final area in lessAreas) {
        less +=
            (((area['length'] as num)
                        .toDouble()) *
                    ((area['width']
                            as num)
                        .toDouble())) /
                144;
      }

      final net = gross - less;

      totalGross += gross;
      totalLess += less;
      totalNet += net;

      tableRows.add(
        pw.TableRow(
          children: [
            _cell('$sr'),
            _cell(
              length.toStringAsFixed(2),
            ),
            _cell(
              width.toStringAsFixed(2),
            ),
            _cell(
              gross.toStringAsFixed(2),
            ),
            _cell(
              less.toStringAsFixed(2),
            ),
            _cell(
              net.toStringAsFixed(2),
            ),
          ],
        ),
      );

      sr++;
    }

    pdf.addPage(
      pw.MultiPage(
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
    width: 100,
    height: 100,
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

_detailRow(
  'Challan No',
  challan.challanNo,
),

_detailRow(
  'Date',
  challan.date,
),

_detailRow(
  'Customer',
  challan.customerName,
),

_detailRow(
  'Material',
  challan.material,
),

_detailRow(
  'Vehicle No',
  challan.vehicleNo,
),

_detailRow(
  'Remarks',
  challan.remarks,
),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Table(
            border:
                pw.TableBorder.all(),
            children: tableRows,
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
                  'Summary',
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

                pw.Text(
                    'Total Gross SqFt : ${totalGross.toStringAsFixed(2)}'),

                pw.Text(
                    'Total Less SqFt : ${totalLess.toStringAsFixed(2)}'),

                pw.Text(
                    'Total Net SqFt : ${totalNet.toStringAsFixed(2)}'),
              ],
            ),
          ),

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
          width: 90,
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

  static pw.Widget _cell(
    String value,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.all(4),
      child: pw.Text(value),
    );
  }

  static pw.Widget _headerCell(
    String value,
  ) {
    return pw.Padding(
      padding:
          const pw.EdgeInsets.all(4),
      child: pw.Text(
        value,
        style: pw.TextStyle(
          fontWeight:
              pw.FontWeight.bold,
        ),
      ),
    );
  }
}