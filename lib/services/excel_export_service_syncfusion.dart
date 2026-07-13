import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;

import '../repositories/challan_repository.dart';
import '../repositories/measurement_repository.dart';
import '../repositories/material_repository.dart';

// Result of writing one material section's
// table (group header + data rows + totals +
// mini summary) to the sheet. `nextRow` tells
// the caller where it's safe to start writing
// whatever comes after this section.
class _SectionResult {
  final int nextRow;
  final double totalGross;
  final double totalLess;
  final double totalNet;

  _SectionResult({
    required this.nextRow,
    required this.totalGross,
    required this.totalLess,
    required this.totalNet,
  });
}

class ExcelExportServiceSyncfusion {
  final ChallanRepository _challanRepository =
      ChallanRepository();

  final MeasurementRepository
      _measurementRepository =
      MeasurementRepository();

  final MaterialRepository
      _materialRepository =
      MaterialRepository();

  Future<String> exportChallan(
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

    // A challan may have several material
    // sections (e.g. multiple marble
    // qualities) under one Challan No. Legacy
    // challans have none, and export exactly
    // as before using challan.material.
    final materials =
        await _materialRepository.getByChallan(
      challanId,
    );

    final measurementData =
        await _measurementRepository
            .loadMeasurementSet(
      challanId,
    );

    final isGranite =
        challan.material == 'Granite';

    final workbook = Workbook();

    final sheet =
        workbook.worksheets[0];
    // =====================================
// PAGE SETUP
// =====================================

sheet.pageSetup.paperSize =
    ExcelPaperSize.paperA4;

sheet.pageSetup.orientation =
    ExcelPageOrientation.landscape;

sheet.pageSetup.fitToPagesWide = 1;

sheet.pageSetup.fitToPagesTall = 0;

sheet.pageSetup.isCenterHorizontally = true;

sheet.pageSetup.leftMargin = 0.20;

sheet.pageSetup.rightMargin = 0.20;

sheet.pageSetup.topMargin = 0.30;

sheet.pageSetup.bottomMargin = 0.30;

sheet.pageSetup.headerMargin = 0.20;

sheet.pageSetup.footerMargin = 0.20;

sheet.getRangeByIndex(1, 1).rowHeight = 42;
sheet.getRangeByIndex(2, 1).rowHeight = 26;
sheet.getRangeByIndex(3, 1).rowHeight = 24;
sheet.getRangeByIndex(4, 1).rowHeight = 24;
    // =====================================
// LOGO
// =====================================

final ByteData imageData =
    await rootBundle.load(
      'assets/images/stonedge_logo.png',
    );

final Uint8List imageBytes =
    imageData.buffer.asUint8List();

final picture =
    sheet.pictures.addStream(
      1,
      1,
      imageBytes,
    );

picture.height = 95;
picture.width = 95;
    sheet.getRangeByIndex(1, 1, 100, 1).columnWidth = 8;

for (int c = 2; c <= 14; c++) {
  sheet
      .getRangeByIndex(1, c, 100, c)
      .columnWidth = 11;
}

    final sheetName =
    '${challan.challanNo}-${challan.customerName}'
        .replaceAll('/', '-');

sheet.name =
    sheetName.length > 31
        ? sheetName.substring(0, 31)
        : sheetName;

    // =====================================
    // COMPANY HEADER
    // =====================================

    sheet.getRangeByName('B1:N1').merge();

    sheet
        .getRangeByName('B1')
        .setText(
      'STONEDGE PRIVATE LIMITED',
    );

    final title =
    sheet.getRangeByName('B1');

title.cellStyle.fontSize = 24;
title.cellStyle.bold = true;
title.cellStyle.hAlign =
    HAlignType.center;
title.cellStyle.vAlign =
    VAlignType.center;

    sheet.getRangeByName('B2:N2').merge();

    sheet
        .getRangeByName('B2')
        .setText(
      'First Floor 32-33, Riviera Arcade, 100 Feet Road, Nr Prahladnagar Garden, Satellite, Ahmedabad, Gujarat, 380015',
    );
    sheet
    .getRangeByName('B2')
    .cellStyle
    .hAlign = HAlignType.center;

sheet
    .getRangeByName('B2')
    .cellStyle
    .fontSize = 11;

sheet.getRangeByName('B3:N3').merge();

    sheet
        .getRangeByName('B3')
        .setText(
      'Phone: +91-9714944008 | Email: info@thestonedge.com',
    );
    sheet
    .getRangeByName('B3')
    .cellStyle
    .hAlign = HAlignType.center;

sheet
    .getRangeByName('B3')
    .cellStyle
    .fontSize = 11;

sheet.getRangeByName('B4:N4').merge();

    sheet
        .getRangeByName('B4')
        .setText(
      'Website: https://www.thestonedge.com | GSTIN: 24ABRCS9714Q1ZB',
    );
    sheet
    .getRangeByName('B4')
    .cellStyle
    .hAlign = HAlignType.center;

sheet
    .getRangeByName('B4')
    .cellStyle
    .fontSize = 11;
    sheet
    .getRangeByName('C2')
    .cellStyle
    .fontSize = 11;

sheet
    .getRangeByName('C3')
    .cellStyle
    .fontSize = 11;

sheet
    .getRangeByName('C4')
    .cellStyle
    .fontSize = 11;

    // =====================================
    // TITLE
    // =====================================

    sheet
        .getRangeByName('A6:N6')
        .merge();

    sheet
        .getRangeByName('A6')
        .setText(
      'MEASUREMENT SHEET',
    );
    final reportTitle =
    sheet.getRangeByName('A6');

reportTitle.cellStyle.bold = true;
reportTitle.cellStyle.fontSize = 18;
reportTitle.cellStyle.hAlign =
    HAlignType.center;

    // =====================================
    // CHALLAN DETAILS
    // =====================================

sheet.getRangeByIndex(8,1).rowHeight = 24;
sheet.getRangeByIndex(9,1).rowHeight = 24;
sheet.getRangeByIndex(10,1).rowHeight = 24;
sheet.getRangeByIndex(11,1).rowHeight = 26;

    sheet
        .getRangeByName('A8')
        .setText('Challan No');
    sheet
    .getRangeByName('A8')
    .cellStyle
    .backColor =
    '#E6E6E6';

    sheet.getRangeByName('B8:C8').merge();

    sheet.getRangeByName('B8').setText(
      challan.challanNo,
    );

    sheet
        .getRangeByName('D8')
        .setText('Date');
        sheet
    .getRangeByName('D8')
    .cellStyle
    .backColor =
    '#E6E6E6';

sheet.getRangeByName('E8:F8').merge();
    sheet
        .getRangeByName('E8')
        .setText(
      challan.date,
    );

    sheet
        .getRangeByName('A9')
        .setText('Customer');
    sheet
    .getRangeByName('A9')
    .cellStyle
    .backColor =
    '#E6E6E6';

    sheet.getRangeByName('B9:C9').merge();
    sheet
        .getRangeByName('B9')
        .setText(
      challan.customerName,
    );

    sheet
        .getRangeByName('D9')
        .setText('Material');
    sheet
    .getRangeByName('D9')
    .cellStyle
    .backColor =
    '#E6E6E6';

    sheet.getRangeByName('E9:F9').merge();
    sheet
        .getRangeByName('E9')
        .setText(
      materials.isEmpty
          ? challan.material
          : (materials.length == 1
              ? materials.first.displayLabel
              : '${materials.length} Materials (see below)'),
    );

    sheet
        .getRangeByName('A10')
        .setText('Vehicle');
    sheet
    .getRangeByName('A10')
    .cellStyle
    .backColor =
    '#E6E6E6';

    sheet.getRangeByName('B10:F10').merge();
    sheet
        .getRangeByName('B10')
        .setText(
      challan.vehicleNo,
    );

    sheet
        .getRangeByName('A11')
        .setText('Remarks');
    sheet
    .getRangeByName('A11')
    .cellStyle
    .backColor =
    '#E6E6E6';

    sheet.getRangeByName('B11:F11').merge();
    sheet
        .getRangeByName('B11')
        .setText(
      challan.remarks,
    );

// =====================================
// CHALLAN BLOCK BORDER
// =====================================

final challanRange =
    sheet.getRangeByName(
      'A8:F11',
    );

challanRange
    .cellStyle
    .borders
    .all
    .lineStyle =
    LineStyle.medium;
    challanRange.cellStyle.bold = true;

    // =====================================
    // MEASUREMENT TABLE(S)
    // One table per material section. Legacy
    // challans (no sections) get exactly the
    // single table they always had.
    // =====================================

    int row = 14;
    double grandGross = 0;
    double grandLess = 0;
    double grandNet = 0;

    if (materials.isEmpty) {
      final result = _writeSectionTable(
        sheet: sheet,
        startRow: row,
        measurementData: measurementData,
        isGranite: isGranite,
      );

      row = result.nextRow;
    } else {
      for (final material in materials) {
        final sectionData =
            await _measurementRepository
                .loadMeasurementSet(
          challanId,
          materialId: material.id,
        );

        final result = _writeSectionTable(
          sheet: sheet,
          startRow: row,
          measurementData: sectionData,
          isGranite: material.isGranite,
          sectionLabel:
              material.displayLabel,
        );

        grandGross += result.totalGross;
        grandLess += result.totalLess;
        grandNet += result.totalNet;

        // A gap row between sections.
        row = result.nextRow + 1;
      }

      // =====================================
      // GRAND TOTAL ACROSS ALL SECTIONS
      // =====================================

      sheet
          .getRangeByIndex(row, 1)
          .rowHeight = 26;

      final grandRange =
          sheet.getRangeByName(
        'A$row:N$row',
      );

      grandRange.merge();

      sheet.getRangeByIndex(row, 1).setText(
        'GRAND TOTAL (All Materials)   '
        'Gross: ${grandGross.toStringAsFixed(2)}   '
        'Less: ${grandLess.toStringAsFixed(2)}   '
        'Net: ${grandNet.toStringAsFixed(2)} SqFt',
      );

      grandRange.cellStyle.bold = true;
      grandRange.cellStyle.fontSize = 13;
      grandRange.cellStyle.backColor =
          '#1A3C5E';
      grandRange.cellStyle.fontColor =
          '#FFFFFF';
      grandRange.cellStyle.hAlign =
          HAlignType.center;
      grandRange.cellStyle.vAlign =
          VAlignType.center;

      row += 2;
    }

    // =====================================
    // FOOTER
    // =====================================

sheet
    .getRangeByName(
      'A$row:N$row',
    )
    .merge();

sheet
    .getRangeByIndex(row, 1)
    .setText(
      'Prepared By : Stonedge Team',
    );

sheet
    .getRangeByIndex(row, 1)
    .cellStyle
    .bold = true;

sheet
    .getRangeByIndex(row, 1)
    .cellStyle
    .hAlign =
    HAlignType.right;

row += 1;

sheet
    .getRangeByIndex(row, 1)
    .setText(
      'All dimensions are in Inches',
    );

row++;

sheet
    .getRangeByIndex(row, 1)
    .setText(
      '1 SqFt = 144 SqIn',
    );
    row += 1;

sheet
    .getRangeByName(
      'A$row:N$row',
    )
    .merge();

sheet
    .getRangeByIndex(row, 1)
    .setText(
      'THANK YOU FOR YOUR BUSINESS!',
    );

    sheet
    .getRangeByIndex(row, 1)
    .cellStyle
    .hAlign =
    HAlignType.center;

    final bytes =
        workbook.saveAsStream();

    workbook.dispose();

    final directory =
        await getApplicationDocumentsDirectory();

final safeCustomer =
    challan.customerName
        .replaceAll('/', '-')
        .replaceAll('\\', '-')
        .replaceAll(':', '-');

final file = File(
  '${directory.path}/${challan.challanNo}-$safeCustomer.xlsx',
);

    await file.writeAsBytes(
      bytes,
    );

    return file.path;
  }

  // Writes one material section's group
  // header, data rows, totals row, and mini
  // summary starting at `startRow`. If
  // `sectionLabel` is given, a title bar is
  // printed above the table (used for
  // multi-material challans); legacy
  // single-section challans pass null and get
  // exactly the original layout.
  _SectionResult _writeSectionTable({
    required Worksheet sheet,
    required int startRow,
    required List<Map<String, dynamic>>
        measurementData,
    required bool isGranite,
    String? sectionLabel,
  }) {
    // Only show as many "Less Area" column
    // groups as are actually used across this
    // section's rows (capped at 3). Granite
    // never has Less Areas at all.
    final maxLessAreas = isGranite
        ? 0
        : _computeMaxLessAreas(measurementData);

    const int grossStartCol = 2;
    const int grossEndCol = 4;

    // Work out this section's final column
    // up-front (independent of row position)
    // so a section-title bar can span exactly
    // the right width.
    int probeCol = grossEndCol + 1;
    for (int i = 0; i < maxLessAreas; i++) {
      probeCol += 3;
    }
    final finalCol = probeCol;
    final finalLetter = _colLetter(finalCol);

    int row = startRow;

    if (sectionLabel != null &&
        sectionLabel.trim().isNotEmpty) {
      sheet.getRangeByIndex(row, 1).rowHeight =
          24;

      final labelRange = sheet.getRangeByName(
        'A$row:$finalLetter$row',
      );

      labelRange.merge();

      sheet
          .getRangeByIndex(row, 1)
          .setText('Material : $sectionLabel');

      labelRange.cellStyle.bold = true;
      labelRange.cellStyle.fontSize = 13;
      labelRange.cellStyle.backColor =
          '#1A3C5E';
      labelRange.cellStyle.fontColor =
          '#FFFFFF';
      labelRange.cellStyle.hAlign =
          HAlignType.left;
      labelRange.cellStyle.vAlign =
          VAlignType.center;

      row += 1;
    }

    // =====================================
    // GROUP HEADER ROW
    // =====================================

    final groupHeaderRow = row;
    final detailHeaderRow = row + 1;

    sheet
        .getRangeByName(
          'A$groupHeaderRow:A$detailHeaderRow',
        )
        .merge();
    sheet
        .getRangeByIndex(groupHeaderRow, 1)
        .setText('Sr');

    sheet
        .getRangeByName(
          'B$groupHeaderRow:D$groupHeaderRow',
        )
        .merge();
    sheet
        .getRangeByIndex(
          groupHeaderRow,
          grossStartCol,
        )
        .setText('GROSS AREA');

    sheet
        .getRangeByIndex(
          detailHeaderRow,
          grossStartCol,
        )
        .setText('L');
    sheet
        .getRangeByIndex(
          detailHeaderRow,
          grossStartCol + 1,
        )
        .setText('W');
    sheet
        .getRangeByIndex(
          detailHeaderRow,
          grossEndCol,
        )
        .setText('SqFt');

    sheet
        .getRangeByName(
          'B$groupHeaderRow:D$detailHeaderRow',
        )
        .cellStyle
        .backColor = '#D9EAD3';

    const lessColors = [
      '#FFF2CC',
      '#D9EAD3',
      '#FCE5CD',
    ];

    // Column letters of each Less Area's SqFt
    // cell, in order. Reused below to build the
    // Net SqFt formula for every data row and
    // the "Total Less SqFt" SUM formula.
    final lessSqFtLetters = <String>[];

    int currentCol = grossEndCol + 1;

    for (int i = 0; i < maxLessAreas; i++) {
      final sCol = currentCol;
      final eCol = currentCol + 2;

      final sLetter = _colLetter(sCol);
      final eLetter = _colLetter(eCol);

      lessSqFtLetters.add(eLetter);

      sheet
          .getRangeByName(
            '$sLetter$groupHeaderRow:$eLetter$groupHeaderRow',
          )
          .merge();

      sheet
          .getRangeByIndex(
            groupHeaderRow,
            sCol,
          )
          .setText('LESS AREA ${i + 1}');

      sheet
          .getRangeByIndex(
            detailHeaderRow,
            sCol,
          )
          .setText('L');
      sheet
          .getRangeByIndex(
            detailHeaderRow,
            sCol + 1,
          )
          .setText('W');
      sheet
          .getRangeByIndex(
            detailHeaderRow,
            eCol,
          )
          .setText('SqFt');

      sheet
          .getRangeByName(
            '$sLetter$groupHeaderRow:$eLetter$detailHeaderRow',
          )
          .cellStyle
          .backColor = lessColors[i];

      currentCol = eCol + 1;
    }

    sheet
        .getRangeByName(
          '$finalLetter$groupHeaderRow:$finalLetter$detailHeaderRow',
        )
        .merge();

    sheet
        .getRangeByIndex(
          groupHeaderRow,
          finalCol,
        )
        .setText('FINAL');

    sheet
        .getRangeByIndex(
          detailHeaderRow,
          finalCol,
        )
        .setText('Net SqFt');

    sheet
        .getRangeByName(
          '$finalLetter$groupHeaderRow:$finalLetter$detailHeaderRow',
        )
        .cellStyle
        .backColor = '#E6E6E6';

    final headerRange = sheet.getRangeByName(
      'A$groupHeaderRow:$finalLetter$detailHeaderRow',
    );

    headerRange.cellStyle.bold = true;
    headerRange.cellStyle.borders.all
        .lineStyle = LineStyle.medium;
    headerRange.cellStyle.hAlign =
        HAlignType.center;

    // =====================================
    // DATA ROWS
    // Gross/Less/Net cells hold live Excel
    // formulas (not pre-computed literals), so
    // editing a Length or Width cell after
    // export automatically recalculates every
    // dependent cell below it, including the
    // Total row and mini summary.
    // =====================================

    row = detailHeaderRow + 1;
    final firstDataRow = row;

    double totalGross = 0;
    double totalLess = 0;
    double totalNet = 0;

    int sr = 1;

    final lengthColLetter =
        _colLetter(grossStartCol);
    final widthColLetter =
        _colLetter(grossStartCol + 1);
    final grossColLetter =
        _colLetter(grossEndCol);

    for (final item in measurementData) {
      sheet.getRangeByIndex(row, 1).rowHeight =
          24;

      final measurement =
          item['measurement']
              as Map<String, dynamic>;

      final lessAreas =
          item['less_areas']
              as List<dynamic>;

      final length =
          (measurement['gross_length'] as num)
              .toDouble();

      final width =
          (measurement['gross_width'] as num)
              .toDouble();

      final gross = (length * width) / 144;

      double less = 0;
      int dataCol = 1;

      sheet
          .getRangeByIndex(row, dataCol++)
          .setNumber(sr.toDouble());

      sheet
          .getRangeByIndex(row, dataCol++)
          .setNumber(length);

      sheet
          .getRangeByIndex(row, dataCol++)
          .setNumber(width);

      final grossCell =
          sheet.getRangeByIndex(row, dataCol++);

      grossCell.setFormula(
        '$lengthColLetter$row*$widthColLetter$row/144',
      );
      grossCell.numberFormat = '0.00';

      for (int i = 0; i < maxLessAreas; i++) {
        if (i < lessAreas.length) {
          final area = lessAreas[i]
              as Map<String, dynamic>;

          final lessL =
              (area['length'] as num)
                  .toDouble();

          final lessW =
              (area['width'] as num)
                  .toDouble();

          final lessSq = (lessL * lessW) / 144;

          less += lessSq;

          final lCol = dataCol;
          sheet
              .getRangeByIndex(row, dataCol++)
              .setNumber(lessL);

          final wCol = dataCol;
          sheet
              .getRangeByIndex(row, dataCol++)
              .setNumber(lessW);

          final lessCell = sheet.getRangeByIndex(
            row,
            dataCol++,
          );

          lessCell.setFormula(
            '${_colLetter(lCol)}$row*${_colLetter(wCol)}$row/144',
          );

          lessCell.numberFormat = '0.00';
        } else {
          sheet
              .getRangeByIndex(row, dataCol++)
              .setText('-');

          sheet
              .getRangeByIndex(row, dataCol++)
              .setText('-');

          sheet
              .getRangeByIndex(row, dataCol++)
              .setText('-');
        }
      }

      final net = gross - less;

      final netCell =
          sheet.getRangeByIndex(row, dataCol);

      if (lessSqFtLetters.isEmpty) {
        netCell.setFormula(
          '$grossColLetter$row',
        );
      } else {
        final refs = lessSqFtLetters
            .map((l) => '$l$row')
            .join(',');

        netCell.setFormula(
          '$grossColLetter$row-SUM($refs)',
        );
      }
      netCell.numberFormat = '0.00';

      totalGross += gross;
      totalLess += less;
      totalNet += net;

      sr++;
      row++;
    }

    final hasData = measurementData.isNotEmpty;

    if (hasData) {
      final dataRange = sheet.getRangeByName(
        'A$firstDataRow:$finalLetter${row - 1}',
      );

      dataRange.cellStyle.hAlign =
          HAlignType.center;

      dataRange.cellStyle.borders.all
          .lineStyle = LineStyle.thin;
    }

    // =====================================
    // TOTAL ROW
    // =====================================

    final totalRow = row;
    final lastDataRow = row - 1;

    sheet
        .getRangeByIndex(row, 1)
        .setText('TOTAL');

    final totalGrossCell = sheet.getRangeByIndex(
      totalRow,
      grossEndCol,
    );

    if (hasData) {
      totalGrossCell.setFormula(
        'SUM($grossColLetter$firstDataRow:$grossColLetter$lastDataRow)',
      );
    } else {
      totalGrossCell.setNumber(0);
    }
    totalGrossCell.numberFormat = '0.00';

    final totalNetCell = sheet.getRangeByIndex(
      totalRow,
      finalCol,
    );

    if (hasData) {
      totalNetCell.setFormula(
        'SUM($finalLetter$firstDataRow:$finalLetter$lastDataRow)',
      );
    } else {
      totalNetCell.setNumber(0);
    }
    totalNetCell.numberFormat = '0.00';

    row++;

    final totalRange = sheet.getRangeByName(
      'A$totalRow:$finalLetter$totalRow',
    );

    totalRange.cellStyle.borders.all.lineStyle =
        LineStyle.medium;
    totalRange.cellStyle.bold = true;
    totalRange.cellStyle.fontSize = 12;

    sheet.getRangeByIndex(totalRow, 1).rowHeight =
        28;

    totalRange.cellStyle.backColor = '#F2F2F2';

    // =====================================
    // MINI SUMMARY
    // "Total Less SqFt" is omitted for
    // Granite / when this section has no
    // Less Areas at all.
    // =====================================

    row += 1;

    final summaryStartRow = row;

    sheet
        .getRangeByIndex(row, 1)
        .setText('Total Gross SqFt');

    final grossSummary =
        sheet.getRangeByIndex(row, grossEndCol);

    // References the Total row's cell directly,
    // so it always matches it and stays live.
    grossSummary.setFormula(
      '$grossColLetter$totalRow',
    );
    grossSummary.numberFormat = '0.00';

    row++;

    if (maxLessAreas > 0) {
      sheet
          .getRangeByIndex(row, 1)
          .setText('Total Less SqFt');

      final lessSummary = sheet.getRangeByIndex(
        row,
        grossEndCol,
      );

      if (hasData) {
        final lessRanges = lessSqFtLetters
            .map(
              (l) =>
                  '$l$firstDataRow:$l$lastDataRow',
            )
            .join(',');

        lessSummary.setFormula(
          'SUM($lessRanges)',
        );
      } else {
        lessSummary.setNumber(0);
      }
      lessSummary.numberFormat = '0.00';

      row++;
    }

    sheet
        .getRangeByIndex(row, 1)
        .setText('Net Final SqFt');

    final netSummary =
        sheet.getRangeByIndex(row, grossEndCol);

    netSummary.setFormula(
      '$finalLetter$totalRow',
    );
    netSummary.numberFormat = '0.00';

    final summaryEndRow = row;

    final summaryRange = sheet.getRangeByName(
      'A$summaryStartRow:E$summaryEndRow',
    );

    sheet
        .getRangeByName(
          'D$summaryStartRow:E$summaryEndRow',
        )
        .cellStyle
        .hAlign = HAlignType.right;

    summaryRange.cellStyle.borders.all.lineStyle =
        LineStyle.medium;

    for (
      int r = summaryStartRow;
      r <= summaryEndRow;
      r++
    ) {
      sheet.getRangeByName('A$r:C$r').merge();
    }

    summaryRange.cellStyle.bold = true;
    summaryRange.cellStyle.fontSize = 12;
    summaryRange.cellStyle.backColor = '#F2F2F2';
    summaryRange.cellStyle.vAlign =
        VAlignType.center;

    return _SectionResult(
      nextRow: summaryEndRow + 1,
      totalGross: totalGross,
      totalLess: totalLess,
      totalNet: totalNet,
    );
  }

  // Converts a 1-based column number to its
  // Excel column letter (1 -> A, 5 -> E, 14 -> N).
  static String _colLetter(int col) {
    return String.fromCharCode(64 + col);
  }

  // Finds the highest number of Less Areas
  // used by any single measurement row, capped
  // at 3 (the max the export template supports).
  static int _computeMaxLessAreas(
    List<Map<String, dynamic>> measurementData,
  ) {
    int maxCount = 0;

    for (final item in measurementData) {
      final lessAreas =
          item['less_areas'] as List<dynamic>;

      if (lessAreas.length > maxCount) {
        maxCount = lessAreas.length;
      }
    }

    return maxCount > 3 ? 3 : maxCount;
  }
}
