import 'dart:io';

void main() {
  Set<String> names = {'Aa', 'Bb', 'Cc'};
  print('Nama           : $names');

  // Tambah Data (unique)
  bool added = names.add('Dd');
  print('Nama (Baru)    : $names');
  print('Status         : ${added ? "SUCCESS - Data added" : "FAILED - Duplicate data"}');

  // Coba Tambah Data Duplikat
  bool duplicate = names.add('Bb');
  print('Tambah Duplikat: $names');
  print('Status         : ${duplicate ? "SUCCESS - Data added" : "FAILED - Duplicate data not added"}');

  // Cek Keberadaan Data
  bool exists = names.contains('Cc');
  print('Cek "Cc"       : ${exists ? "FOUND" : "NOT FOUND"}');

  // Hapus Data
  bool removed = names.remove('Aa');
  print('Nama (Hapus)   : $names');
  print('Status         : ${removed ? "SUCCESS - Data removed" : "FAILED - Data not found"}');

  // Jumlah Data
  print('Jumlah Nama    : ${names.length}');

  // Tampilkan Semua (Looping)
  print('Semua Nama     :');
  for (String name in names) {
    print('  - $name');
  }

  /**
   * Set dengan Model Input Data dan Menu
   */

  // Buat Set
  print('\n=== INITIALIZING NEW EMPTY SET ===');
  Set<String> dataSet = {};

  // Ambil Jumlah Data dari Pengguna
  int count = 0;
  while (count <= 0) {
    stdout.write('INPUT INITIAL SET SIZE: ');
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

  // Masukkan Data ke Set (Looping)
  print('\n--- Enter initial data ---');
  for (int i = 0; i < count; i++) {
    stdout.write('DATA ${i + 1}: ');
    String x = stdin.readLineSync()!;
    bool added = dataSet.add(x);
    if (!added) {
      print('WARNING - Duplicate data "$x" not added to set');
      i--; // Retry untuk input yang sama
      count--;
    } else {
      print('SUCCESS - Data "$x" added to set');
    }
  }

  // Tampilkan Data Set + Menu
  while (true) {
    print('\n========================================');
    print('CURRENT SET: $dataSet');
    print('SIZE: ${dataSet.length}');
    print('========================================');
    print('[1] CREATE DATA');
    print('[2] CREATE DUPLICATE DATA (Test)');
    print('[3] DELETE DATA');
    print('[4] CHECK IF DATA EXISTS');
    print('[5] COUNT ALL DATA');
    print('[6] DISPLAY ALL DATA');
    print('[7] QUIT');
    print('========================================');

    int option = 0;
    while (option <= 0) {
      stdout.write('CHOOSE NUMBER: ');
      String? input = stdin.readLineSync();
      try {
        option = int.parse(input!);
        if (option <= 0 || option > 7) {
          print('ERR_INVALID_INPUT - Please choose 1-7');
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
          bool added = dataSet.add(newData);
          if (added) {
            print('SUCCESS - Data "$newData" added to set');
            print('  New size: ${dataSet.length}');
          } else {
            print('FAILED - Data "$newData" already exists in set (duplicates not allowed)');
            print('  Size unchanged: ${dataSet.length}');
          }
        } else {
          print('FAILED - Empty data not allowed');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 2: // CREATE DUPLICATE DATA (Test)
        if (dataSet.isEmpty) {
          print('FAILED - Set is empty, no data to duplicate');
        } else {
          print('CURRENT SET: $dataSet');
          stdout.write('ENTER DATA TO DUPLICATE: ');
          String? dupData = stdin.readLineSync();
          if (dupData != null && dupData.isNotEmpty) {
            bool added = dataSet.add(dupData);
            if (added) {
              print('SUCCESS - Data "$dupData" added (it was not a duplicate)');
              print('  New size: ${dataSet.length}');
            } else {
              print('FAILED - Data "$dupData" is a duplicate and was NOT added');
              print('  Sets automatically reject duplicates');
              print('  Size unchanged: ${dataSet.length}');
            }
          } else {
            print('FAILED - Empty data not allowed');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 3: // DELETE DATA
        if (dataSet.isEmpty) {
          print('FAILED - Set is empty, nothing to delete');
        } else {
          print('CURRENT SET: $dataSet');
          stdout.write('ENTER DATA TO DELETE: ');
          String? deleteData = stdin.readLineSync();
          if (deleteData != null && deleteData.isNotEmpty) {
            bool removed = dataSet.remove(deleteData);
            if (removed) {
              print('SUCCESS - Data "$deleteData" removed from set');
              print('  New size: ${dataSet.length}');
            } else {
              print('FAILED - Data "$deleteData" not found in set');
              print('  Size unchanged: ${dataSet.length}');
            }
          } else {
            print('FAILED - Empty input');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 4: // CHECK IF DATA EXISTS
        if (dataSet.isEmpty) {
          print('WARNING - Set is empty');
        }
        stdout.write('ENTER DATA TO CHECK: ');
        String? checkData = stdin.readLineSync();
        if (checkData != null && checkData.isNotEmpty) {
          bool exists = dataSet.contains(checkData);
          if (exists) {
            print('FOUND - Data "$checkData" exists in the set');
          } else {
            print('NOT FOUND - Data "$checkData" does not exist in the set');
          }
        } else {
          print('FAILED - Empty input');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 5: // COUNT ALL DATA
        int totalCount = dataSet.length;
        print('========================================');
        print('TOTAL DATA COUNT: $totalCount');
        print('========================================');
        if (totalCount == 0) {
          print('Set is empty');
        } else if (totalCount == 1) {
          print('Set contains 1 element');
        } else {
          print('Set contains $totalCount elements');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 6: // DISPLAY ALL DATA
        print('========================================');
        print('ALL DATA IN SET:');
        print('========================================');
        if (dataSet.isEmpty) {
          print('Set is empty - no data to display');
        } else {
          int counter = 1;
          for (String data in dataSet) {
            print('  $counter. $data');
            counter++;
          }
          print('========================================');
          print('Total: ${dataSet.length} element(s)');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 7: // QUIT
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
