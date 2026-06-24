import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;

import '../repositories/challan_repository.dart';
import '../repositories/measurement_repository.dart';

class ExcelExportServiceSyncfusion {
  final ChallanRepository _challanRepository =
      ChallanRepository();

  final MeasurementRepository
      _measurementRepository =
      MeasurementRepository();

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

    final measurementData =
        await _measurementRepository
            .loadMeasurementSet(
      challanId,
    );

    final workbook = Workbook();

    final sheet =
        workbook.worksheets[0];
        sheet.getRangeByIndex(1, 1).rowHeight = 28;
sheet.getRangeByIndex(2, 1).rowHeight = 22;
sheet.getRangeByIndex(3, 1).rowHeight = 22;
sheet.getRangeByIndex(4, 1).rowHeight = 22;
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

picture.height = 70;
picture.width = 70;    
    sheet.getRangeByIndex(1, 1, 100, 1).columnWidth = 8;

for (int c = 2; c <= 14; c++) {
  sheet
      .getRangeByIndex(1, c, 100, c)
      .columnWidth = 14;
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

    sheet.getRangeByName('C1:N1').merge();

    sheet
        .getRangeByName('C1')
        .setText(
      'STONEDGE PRIVATE LIMITED',
    );

    final title =
    sheet.getRangeByName('C1');

title.cellStyle.fontSize = 21;
title.cellStyle.bold = true;
title.cellStyle.hAlign =
    HAlignType.left;

    sheet.getRangeByName('C2:N2').merge();

    sheet
        .getRangeByName('C2')
        .setText(
      'First Floor 32-33, Riviera Arcade, 100 Feet Road, Nr Prahladnagar Garden, Satellite, Ahmedabad, Gujarat, 380015',
    );

sheet.getRangeByName('C3:N3').merge();

    sheet
        .getRangeByName('C3')
        .setText(
      'Phone: +91-9714944008 | Email: info@thestonedge.com',
    );

sheet.getRangeByName('C4:N4').merge();

    sheet
        .getRangeByName('C4')
        .setText(
      'Website: https://www.thestonedge.com | GSTIN: 24ABRCS9714Q1ZB',
    );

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
reportTitle.cellStyle.fontSize = 16;
reportTitle.cellStyle.hAlign =
    HAlignType.center;

    // =====================================
    // CHALLAN DETAILS
    // =====================================

    sheet
        .getRangeByName('A8')
        .setText('Challan No');
    sheet
    .getRangeByName('A8')
    .cellStyle
    .backColor =
    '#E6E6E6';

    sheet
        .getRangeByName('B8')
        .setText(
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

    sheet
        .getRangeByName('E9')
        .setText(
      challan.material,
    );

    sheet
        .getRangeByName('A10')
        .setText('Vehicle');
    sheet
    .getRangeByName('A10')
    .cellStyle
    .backColor =
    '#E6E6E6';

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
      'A8:E11',
    );

challanRange
    .cellStyle
    .borders
    .all
    .lineStyle =
    LineStyle.medium;
    challanRange.cellStyle.bold = true;
    // =====================================
    // FIND MAX LESS AREAS
    // =====================================

    int maxLessAreas = 3;

    int row = 14;

  // =====================================
// GROUP HEADER ROW (ROW 14)
// =====================================

sheet.getRangeByName('A14:A15').merge();

sheet.getRangeByName('B14:D14').merge();
sheet.getRangeByName('E14:G14').merge();
sheet.getRangeByName('H14:J14').merge();
sheet.getRangeByName('K14:M14').merge();
sheet.getRangeByName('N14').setText('FINAL');
sheet.getRangeByName('N15').setText('Net SqFt');

sheet.getRangeByName('A14').setText('Sr');

sheet.getRangeByName('B14').setText(
  'GROSS AREA',
);

sheet.getRangeByName('E14').setText(
  'LESS AREA 1',
);

sheet.getRangeByName('H14').setText(
  'LESS AREA 2',
);

sheet.getRangeByName('K14').setText(
  'LESS AREA 3',
);

sheet.getRangeByName('N14').setText(
  'FINAL',
);

// =====================================
// GROUP HEADER COLORS
// =====================================

sheet
    .getRangeByName('B14:D15')
    .cellStyle
    .backColor = '#D9EAD3';

sheet
    .getRangeByName('E14:G15')
    .cellStyle
    .backColor = '#FFF2CC';

sheet
    .getRangeByName('H14:J15')
    .cellStyle
    .backColor = '#D9EAD3';

sheet
    .getRangeByName('K14:M15')
    .cellStyle
    .backColor = '#FCE5CD';

sheet
    .getRangeByName('N14:N15')
    .cellStyle
    .backColor = '#E6E6E6';

// =====================================
// DETAIL HEADER ROW (ROW 15)
// =====================================

sheet.getRangeByName('B15').setText('L');
sheet.getRangeByName('C15').setText('W');
sheet.getRangeByName('D15').setText('SqFt');

sheet.getRangeByName('E15').setText('L');
sheet.getRangeByName('F15').setText('W');
sheet.getRangeByName('G15').setText('SqFt');

sheet.getRangeByName('H15').setText('L');
sheet.getRangeByName('I15').setText('W');
sheet.getRangeByName('J15').setText('SqFt');

sheet.getRangeByName('K15').setText('L');
sheet.getRangeByName('L15').setText('W');
sheet.getRangeByName('M15').setText('SqFt');

sheet.getRangeByName('N15').setText(
  'Net SqFt',
);
    // =====================================
// HEADER STYLING
// =====================================

final headerRange =
    sheet.getRangeByName(
      'A14:N15',
    );

headerRange.cellStyle.bold = true;
headerRange.cellStyle.borders.all.lineStyle =
    LineStyle.medium;
headerRange.cellStyle.hAlign =
    HAlignType.center;


    // =====================================
    // DATA ROWS
    // =====================================

    row = 16;

    double totalGross = 0;
    double totalLess = 0;
    double totalNet = 0;

    int sr = 1;

    for (final item
        in measurementData) {
      final measurement =
          item['measurement']
              as Map<String,
                  dynamic>;

      final lessAreas =
          item['less_areas']
              as List<dynamic>;

      final length =
          (measurement[
                      'gross_length']
                  as num)
              .toDouble();

      final width =
          (measurement[
                      'gross_width']
                  as num)
              .toDouble();

      final gross =
          (length * width) /
              144;

      double less = 0;

      int dataCol = 1;

      sheet
          .getRangeByIndex(
        row,
        dataCol++,
      )
          .setNumber(
        sr.toDouble(),
      );

      sheet
          .getRangeByIndex(
        row,
        dataCol++,
      )
          .setNumber(length);

      sheet
          .getRangeByIndex(
        row,
        dataCol++,
      )
          .setNumber(width);

     final grossCell =
    sheet.getRangeByIndex(
  row,
  dataCol++,
);

grossCell.setNumber(
  double.parse(
    gross.toStringAsFixed(2),
  ),
);
grossCell.numberFormat = '0.00';

 for (
  int i = 0;
  i < maxLessAreas;
  i++
) {
  if (i < lessAreas.length) {
    final area =
        lessAreas[i]
            as Map<String, dynamic>;

    final lessL =
        (area['length'] as num)
            .toDouble();

    final lessW =
        (area['width'] as num)
            .toDouble();

    final lessSq =
        (lessL * lessW) / 144;

    less += lessSq;

    sheet
        .getRangeByIndex(
          row,
          dataCol++,
        )
        .setNumber(lessL);

    sheet
        .getRangeByIndex(
          row,
          dataCol++,
        )
        .setNumber(lessW);

    final lessCell =
        sheet.getRangeByIndex(
      row,
      dataCol++,
    );

    lessCell.setNumber(
      double.parse(
        lessSq.toStringAsFixed(2),
      ),
    );

    lessCell.numberFormat =
        '0.00';
  } else {
    sheet
        .getRangeByIndex(
          row,
          dataCol++,
        )
        .setText('-');

    sheet
        .getRangeByIndex(
          row,
          dataCol++,
        )
        .setText('-');

    sheet
        .getRangeByIndex(
          row,
          dataCol++,
        )
        .setText('-');
  }
}


      final net =
          gross - less;

final netCell =
    sheet.getRangeByIndex(
  row,
  dataCol,
);

netCell.setNumber(
  double.parse(
    net.toStringAsFixed(2),
  ),
);
netCell.numberFormat = '0.00';

      totalGross += gross;
      totalLess += less;
      totalNet += net;

      sr++;
      row++;
 
    }

final dataRange =
    sheet.getRangeByName(
      'A16:N${row - 1}',
    );

dataRange.cellStyle.hAlign =
    HAlignType.center;

dataRange
    .cellStyle
    .borders
    .all
    .lineStyle =
    LineStyle.thin;

    final totalRow = row;
 sheet
    .getRangeByIndex(row, 1)
    .setText('TOTAL');

row++;
// =====================================
// TOTAL ROW BORDER
// =====================================

final totalRange =
    sheet.getRangeByName(
      'A$totalRow:N$totalRow',
    );

totalRange
    .cellStyle
    .borders
    .all
    .lineStyle =
    LineStyle.medium;

totalRange.cellStyle.bold =
    true;
    totalRange.cellStyle.backColor =
    '#F2F2F2';
    // =====================================
    // SUMMARY
    // =====================================

    row += 1;

    sheet
        .getRangeByIndex(
      row,
      1,
    )
        .setText(
      'Total Gross SqFt',
    );
        final grossSummary =
    sheet.getRangeByIndex(
  row,
  2,
);

grossSummary.setNumber(
  double.parse(
    totalGross.toStringAsFixed(2),
  ),
);
grossSummary.numberFormat = '0.00';

    row++;

    sheet
        .getRangeByIndex(
      row,
      1,
    )
        .setText(
      'Total Less SqFt',
    );

final lessSummary =
    sheet.getRangeByIndex(
  row,
  2,
);

lessSummary.setNumber(
  double.parse(
    totalLess.toStringAsFixed(2),
  ),
);
lessSummary.numberFormat = '0.00';

    row++;

    sheet
        .getRangeByIndex(
      row,
      1,
    )
        .setText(
      'Net Final SqFt',
    );

final netSummary =
    sheet.getRangeByIndex(
  row,
  2,
);

netSummary.setNumber(
  double.parse(
    totalNet.toStringAsFixed(2),
  ),
);
netSummary.numberFormat = '0.00';
final summaryStartRow =
    row - 2;

final summaryEndRow =
    row;

final summaryRange =
    sheet.getRangeByName(
      'A$summaryStartRow:B$summaryEndRow',
    );

summaryRange
    .cellStyle
    .borders
    .all
    .lineStyle =
    LineStyle.medium;
summaryRange.cellStyle.bold =
    true;
summaryRange.cellStyle.backColor =
    '#F2F2F2';

row += 2;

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
    HAlignType.left;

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
}