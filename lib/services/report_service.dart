import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:share_plus/share_plus.dart';
import '../models/expense_model.dart';
import '../models/user_model.dart';

class ReportService {
  static Future<void> generateMonthlyExcel({
    required String monthName,
    required List<ExpenseModel> expenses,
    required List<UserModel> users,
  }) async {
    // 1. Create a Excel document
    final xls.Workbook workbook = xls.Workbook();
    final xls.Worksheet sheet = workbook.worksheets[0];
    sheet.name = 'Monthly Report';

    // ── STYLING ──
    final xls.Style headerStyle = workbook.styles.add('headerStyle');
    headerStyle.backColor = '#4B49AC';
    headerStyle.fontColor = '#FFFFFF';
    headerStyle.bold = true;
    headerStyle.hAlign = xls.HAlignType.center;

    final xls.Style titleStyle = workbook.styles.add('titleStyle');
    titleStyle.fontSize = 16;
    titleStyle.bold = true;
    titleStyle.fontColor = '#4B49AC';

    // ── TITLE & SUMMARY ──
    sheet.getRangeByName('A1').text = 'ApnaFlat: $monthName Report';
    sheet.getRangeByName('A1').cellStyle = titleStyle;
    sheet.getRangeByName('A1:E1').merge();

    sheet.getRangeByName('A3').text = 'Summary';
    sheet.getRangeByName('A3').cellStyle.bold = true;

    final totalAmount = expenses.fold(0.0, (sum, e) => sum + e.amount);
    sheet.getRangeByName('A4').text = 'Total Flat Expenses:';
    sheet.getRangeByName('B4').number = totalAmount;

    final perPerson = totalAmount / users.length;
    sheet.getRangeByName('A5').text = 'Per Person Share (${users.length} Members):';
    sheet.getRangeByName('B5').number = perPerson;

    // ── DETAILED LOG ──
    sheet.getRangeByName('A8').text = 'Transaction Details';
    sheet.getRangeByName('A8').cellStyle.bold = true;

    // Table Headers
    sheet.getRangeByIndex(9, 1).text = 'Date';
    sheet.getRangeByIndex(9, 2).text = 'Title';
    sheet.getRangeByIndex(9, 3).text = 'Paid By';
    sheet.getRangeByIndex(9, 4).text = 'Amount';
    sheet.getRangeByIndex(9, 5).text = 'Status';
    sheet.getRangeByName('A9:E9').cellStyle = headerStyle;

    // Table Data
    for (int i = 0; i < expenses.length; i++) {
      final e = expenses[i];
      final rowIndex = 10 + i;
      
      final payer = users.firstWhere((u) => u.id == e.paidByUserId, orElse: () => users.first);

      sheet.getRangeByIndex(rowIndex, 1).text = DateFormat('yyyy-MM-dd').format(e.createdAt);
      sheet.getRangeByIndex(rowIndex, 2).text = e.title;
      sheet.getRangeByIndex(rowIndex, 3).text = payer.name;
      sheet.getRangeByIndex(rowIndex, 4).number = e.amount;
      sheet.getRangeByIndex(rowIndex, 5).text = e.status.name.toUpperCase();
    }

    // Auto-fit columns
    sheet.getRangeByName('A1:E50').autoFitColumns();

    // ── SAVE AND SHARE ──
    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();

    final String path = (await getApplicationSupportDirectory()).path;
    final String fileName = '$path/Rent_Report_$monthName.xlsx';
    final File file = File(fileName);
    await file.writeAsBytes(bytes, flush: true);

    // Share the file
    await Share.shareXFiles([XFile(fileName)], text: 'Monthly Rent Report for $monthName');
  }
}
