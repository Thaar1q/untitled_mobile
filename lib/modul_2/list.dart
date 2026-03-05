import 'dart:io';

void main() {
  List<String> names = ['Aa', 'Bb', 'Cc'];
  print('Nama           : $names');

  // Tambah Data
  names.add('Dd');
  print('Nama (Baru)    : $names');
  print('Status         : SUCCESS - Data added at index ${names.length - 1}');

  // Ambil Data dari Index
  print('Nama 1         : ${names[0]}');
  print('Nama 2         : ${names[1]}');

  // Ubah Data pada Index Tertentu
  String oldValue = names[0];
  names[0] = 'Zz';
  print('Nama (Update)  : $names');
  print('Status         : SUCCESS - Updated index 0 from "$oldValue" to "${names[0]}"');

  // Hapus Data
  bool removed = names.remove('Zz');
  print('Nama (Hapus)   : $names');
  print('Status         : ${removed ? "SUCCESS - Data removed" : "FAILED - Data not found"}');

  // Jumlah Data
  print('Jumlah Nama    : ${names.length}');

  // Tampilkan Semua Data (Looping)
  print('Semua Nama     :');
  for (int i = 0; i < names.length; i++) {
    print('  [$i] ${names[i]}');
  }

  /**
   * List dengan Model Input Data dan Menu
   */

  // Buat List
  print('\n=== INITIALIZING NEW EMPTY LIST ===');
  List<String> dataList = [];

  // Ambil Jumlah Data dari Pengguna
  int count = 0;
  while (count <= 0) {
    stdout.write('INPUT INITIAL LIST SIZE: ');
    String? input = stdin.readLineSync();
    try {
      count = int.parse(input!);
      if (count <= 0) {
        print('ERR_INPUT_TOO_SMALL - Please enter a positive number');
      }
    } catch (e) {
      print('ERR_INPUT_NOT_NUMBER - Please enter a valid number');
    }
  }

  // Masukkan Data ke List (Looping)
  print('\n--- Enter initial data ---');
  for (int i = 0; i < count; i++) {
    stdout.write('DATA ${i + 1}: ');
    String x = stdin.readLineSync()!;
    dataList.add(x);
    print('SUCCESS - Added "$x" at index ${dataList.length - 1}');
  }

  // Tampilkan Data List + Menu
  while (true) {
    print('\n========================================');
    print('CURRENT LIST: $dataList');
    print('SIZE: ${dataList.length}');
    print('========================================');
    print('[1] CREATE DATA');
    print('[2] READ DATA');
    print('[3] UPDATE DATA');
    print('[4] DELETE DATA');
    print('[5] COUNT ALL DATA');
    print('[6] DISPLAY ALL DATA');
    print('[7] CREATE MULTIPLE DATA');
    print('[8] QUIT');
    print('========================================');

    int option = 0;
    while (option <= 0) {
      stdout.write('CHOOSE NUMBER: ');
      String? input = stdin.readLineSync();
      try {
        option = int.parse(input!);
        if (option <= 0 || option > 8) {
          print('ERR_INVALID_INPUT - Please choose 1-8');
          option = 0;
        }
      } catch (e) {
        print('ERR_INPUT_NOT_NUMBER - Please enter a valid number');
      }
    }

    switch (option) {
      case 1: // CREATE DATA
        stdout.write('ENTER NEW DATA: ');
        String? newData = stdin.readLineSync();
        if (newData != null && newData.isNotEmpty) {
          dataList.add(newData);
          print('SUCCESS - Data "$newData" added at index ${dataList.length - 1}');
          print('  New size: ${dataList.length}');
        } else {
          print('FAILED - Empty data not allowed');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 2: // READ DATA
        if (dataList.isEmpty) {
          print('FAILED - List is empty, nothing to read');
        } else {
          stdout.write('ENTER INDEX (0-${dataList.length - 1}): ');
          String? indexInput = stdin.readLineSync();
          try {
            int index = int.parse(indexInput!);
            if (index < 0 || index >= dataList.length) {
              print('FAILED - Index out of bounds (valid range: 0-${dataList.length - 1})');
            } else {
              print('FOUND - Data at index $index: "${dataList[index]}"');
            }
          } catch (e) {
            print('FAILED - Invalid number input');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 3: // UPDATE DATA
        if (dataList.isEmpty) {
          print('FAILED - List is empty, nothing to update');
        } else {
          print('CURRENT LIST: $dataList');
          stdout.write('ENTER INDEX (0-${dataList.length - 1}): ');
          String? indexInput = stdin.readLineSync();
          try {
            int index = int.parse(indexInput!);
            if (index < 0 || index >= dataList.length) {
              print('FAILED - Index out of bounds (valid range: 0-${dataList.length - 1})');
            } else {
              String oldValue = dataList[index];
              stdout.write('ENTER NEW VALUE: ');
              String? newValue = stdin.readLineSync();
              if (newValue != null && newValue.isNotEmpty) {
                dataList[index] = newValue;
                print('SUCCESS - Updated index $index');
                print('  Old value: "$oldValue"');
                print('  New value: "$newValue"');
              } else {
                print('FAILED - Empty value not allowed');
              }
            }
          } catch (e) {
            print('FAILED - Invalid number input');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 4: // DELETE DATA
        if (dataList.isEmpty) {
          print('FAILED - List is empty, nothing to delete');
        } else {
          print('CURRENT LIST: $dataList');
          stdout.write('ENTER INDEX (0-${dataList.length - 1}): ');
          String? indexInput = stdin.readLineSync();
          try {
            int index = int.parse(indexInput!);
            if (index < 0 || index >= dataList.length) {
              print('FAILED - Index out of bounds (valid range: 0-${dataList.length - 1})');
            } else {
              String removedValue = dataList.removeAt(index);
              print('SUCCESS - Removed "$removedValue" from index $index');
              print('  New size: ${dataList.length}');
            }
          } catch (e) {
            print('FAILED - Invalid number input');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 5: // COUNT ALL DATA
        int totalCount = dataList.length;
        print('========================================');
        print('TOTAL DATA COUNT: $totalCount');
        print('========================================');
        if (totalCount == 0) {
          print('List is empty');
        } else if (totalCount == 1) {
          print('List contains 1 element');
        } else {
          print('List contains $totalCount elements');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 6: // DISPLAY ALL DATA
        print('========================================');
        print('ALL DATA IN LIST:');
        print('========================================');
        if (dataList.isEmpty) {
          print('List is empty - no data to display');
        } else {
          for (int i = 0; i < dataList.length; i++) {
            print('  [$i] ${dataList[i]}');
          }
          print('========================================');
          print('Total: ${dataList.length} element(s)');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 7: // CREATE MULTIPLE DATA
        stdout.write('HOW MANY ENTRIES TO ADD? ');
        String? countInput = stdin.readLineSync();
        try {
          int entriesToAdd = int.parse(countInput!);
          if (entriesToAdd <= 0) {
            print('FAILED - Please enter a positive number');
          } else {
            int addedCount = 0;
            for (int i = 0; i < entriesToAdd; i++) {
              print('\n--- Entry ${i + 1} of $entriesToAdd ---');
              stdout.write('DATA: ');
              String data = stdin.readLineSync()!;
              if (data.isNotEmpty) {
                dataList.add(data);
                print('SUCCESS - Added "$data" at index ${dataList.length - 1}');
                addedCount++;
              } else {
                print('WARNING - Empty data skipped');
              }
            }
            print('\n========================================');
            print('BATCH CREATE COMPLETED');
            print('  Added: $addedCount');
            print('  New size: ${dataList.length}');
            print('========================================');
          }
        } catch (e) {
          print('FAILED - Invalid number input');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 8: // QUIT
        print('========================================');
        print('EXITING... Goodbye!');
        print('========================================');
        return;

      default:
        print('ERR_INVALID_OPTION');
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
    }
  }
}
