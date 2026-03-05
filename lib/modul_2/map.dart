import 'dart:io';

void main() {
  Map<String, String> data = {
    'Aa': 'qwertyuiop',
    'Bb': 'asdfghjkl',
    'Cc': 'zxcvbnm'
  };
  print('Data           : $data');

  // Tambah Data (Create/Update)
  data['Dd'] = 'QWERTYUIOP';
  print('Data (Baru)    : $data');

  // Ambil Data (Read)
  print('Data Aa        : ${data['Aa']}');

  // Update Data
  data['Aa'] = 'UPDATED_VALUE';
  print('Data (Update)  : $data');

  // Cek Keberadaan Key
  bool hasKey = data.containsKey('Bb');
  print('Punya Key "Bb" : ${hasKey ? "FOUND" : "NOT FOUND"}');

  // Cek Keberadaan Value
  bool hasValue = data.containsValue('zxcvbnm');
  print('Punya Value    : ${hasValue ? "FOUND" : "NOT FOUND"}');

  // Hapus Data
  String? removed = data.remove('Dd');
  print('Data (Hapus)   : $data');
  print('Status         : ${removed != null ? "SUCCESS - Removed value: $removed" : "FAILED - Key not found"}');

  // Jumlah Data
  print('Jumlah Data    : ${data.length}');

  // Tampilkan Semua Keys
  print('Semua Keys     : ${data.keys.toList()}');

  // Tampilkan Semua Values
  print('Semua Values   : ${data.values.toList()}');

  /**
   * Map dengan Model Input Data dan Menu
   */

  // Buat Map
  print('\n=== INITIALIZING NEW EMPTY MAP ===');
  Map<String, String> dataMap = {};

  // Ambil Jumlah Data dari Pengguna
  int count = 0;
  while (count <= 0) {
    stdout.write('INPUT INITIAL MAP SIZE: ');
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

  // Masukkan Data ke Map (Looping)
  print('\n--- Enter initial data ---');
  for (int i = 0; i < count; i++) {
    stdout.write('KEY ${i + 1}: ');
    String key = stdin.readLineSync()!;
    
    if (dataMap.containsKey(key)) {
      print('WARNING - Key "$key" already exists, skipping');
      i--;
      continue;
    }
    
    stdout.write('VALUE ${i + 1}: ');
    String value = stdin.readLineSync()!;
    dataMap[key] = value;
    print('SUCCESS - Added "$key" => "$value"');
  }

  // Tampilkan Data Map + Menu
  while (true) {
    print('\n========================================');
    print('CURRENT MAP: $dataMap');
    print('SIZE: ${dataMap.length}');
    print('========================================');
    print('[1] CREATE DATA');
    print('[2] READ DATA');
    print('[3] UPDATE DATA');
    print('[4] DELETE DATA');
    print('[5] COUNT ALL DATA');
    print('[6] DISPLAY ALL DATA');
    print('[7] SHOW ALL KEYS');
    print('[8] SHOW ALL VALUES');
    print('[9] CREATE MULTIPLE DATA');
    print('[10] QUIT');
    print('========================================');

    int option = 0;
    while (option <= 0) {
      stdout.write('CHOOSE NUMBER: ');
      String? input = stdin.readLineSync();
      try {
        option = int.parse(input!);
        if (option <= 0 || option > 10) {
          print('ERR_INVALID_INPUT - Please choose 1-10');
          option = 0;
        }
      } catch (e) {
        print('ERR_INPUT_NOT_NUMBER - Please enter a valid number');
      }
    }

    switch (option) {
      case 1: // CREATE DATA
        stdout.write('ENTER KEY: ');
        String? key = stdin.readLineSync();
        if (key != null && key.isNotEmpty) {
          if (dataMap.containsKey(key)) {
            print('FAILED - Key "$key" already exists');
            print('  Use UPDATE (option 3) to modify existing keys');
            print('  Size unchanged: ${dataMap.length}');
          } else {
            stdout.write('ENTER VALUE: ');
            String? value = stdin.readLineSync();
            if (value != null) {
              dataMap[key] = value;
              print('SUCCESS - Created "$key" => "$value"');
              print('  New size: ${dataMap.length}');
            } else {
              print('FAILED - Empty value not allowed');
            }
          }
        } else {
          print('FAILED - Empty key not allowed');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 2: // READ DATA
        if (dataMap.isEmpty) {
          print('FAILED - Map is empty, nothing to read');
        } else {
          stdout.write('ENTER KEY TO READ: ');
          String? key = stdin.readLineSync();
          if (key != null && key.isNotEmpty) {
            if (dataMap.containsKey(key)) {
              print('FOUND - "$key" => "${dataMap[key]}"');
            } else {
              print('NOT FOUND - Key "$key" does not exist in map');
            }
          } else {
            print('FAILED - Empty key');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 3: // UPDATE DATA
        if (dataMap.isEmpty) {
          print('FAILED - Map is empty, nothing to update');
        } else {
          print('CURRENT KEYS: ${dataMap.keys.toList()}');
          stdout.write('ENTER KEY TO UPDATE: ');
          String? key = stdin.readLineSync();
          if (key != null && key.isNotEmpty) {
            if (dataMap.containsKey(key)) {
              String oldValue = dataMap[key]!;
              stdout.write('ENTER NEW VALUE: ');
              String? newValue = stdin.readLineSync();
              if (newValue != null) {
                dataMap[key] = newValue;
                print('SUCCESS - Updated "$key"');
                print('  Old value: "$oldValue"');
                print('  New value: "$newValue"');
              } else {
                print('FAILED - Empty value not allowed');
              }
            } else {
              print('FAILED - Key "$key" not found in map');
              print('  Use CREATE (option 1) to add new keys');
            }
          } else {
            print('FAILED - Empty key');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 4: // DELETE DATA
        if (dataMap.isEmpty) {
          print('FAILED - Map is empty, nothing to delete');
        } else {
          print('CURRENT KEYS: ${dataMap.keys.toList()}');
          stdout.write('ENTER KEY TO DELETE: ');
          String? key = stdin.readLineSync();
          if (key != null && key.isNotEmpty) {
            String? removedValue = dataMap.remove(key);
            if (removedValue != null) {
              print('SUCCESS - Deleted "$key" => "$removedValue"');
              print('  New size: ${dataMap.length}');
            } else {
              print('FAILED - Key "$key" not found in map');
              print('  Size unchanged: ${dataMap.length}');
            }
          } else {
            print('FAILED - Empty key');
          }
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 5: // COUNT ALL DATA
        int totalCount = dataMap.length;
        print('========================================');
        print('TOTAL DATA COUNT: $totalCount');
        print('========================================');
        if (totalCount == 0) {
          print('Map is empty');
        } else if (totalCount == 1) {
          print('Map contains 1 key-value pair');
        } else {
          print('Map contains $totalCount key-value pairs');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 6: // DISPLAY ALL DATA
        print('========================================');
        print('ALL DATA IN MAP:');
        print('========================================');
        if (dataMap.isEmpty) {
          print('Map is empty - no data to display');
        } else {
          int counter = 1;
          dataMap.forEach((key, value) {
            print('  $counter. "$key" => "$value"');
            counter++;
          });
          print('========================================');
          print('Total: ${dataMap.length} pair(s)');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 7: // SHOW ALL KEYS
        print('========================================');
        print('ALL KEYS IN MAP:');
        print('========================================');
        if (dataMap.isEmpty) {
          print('Map is empty - no keys to display');
        } else {
          List<String> keys = dataMap.keys.toList();
          for (int i = 0; i < keys.length; i++) {
            print('  ${i + 1}. ${keys[i]}');
          }
          print('========================================');
          print('Total: ${keys.length} key(s)');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 8: // SHOW ALL VALUES
        print('========================================');
        print('ALL VALUES IN MAP:');
        print('========================================');
        if (dataMap.isEmpty) {
          print('Map is empty - no values to display');
        } else {
          List<String> values = dataMap.values.toList();
          for (int i = 0; i < values.length; i++) {
            print('  ${i + 1}. ${values[i]}');
          }
          print('========================================');
          print('Total: ${values.length} value(s)');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 9: // CREATE MULTIPLE DATA
        stdout.write('HOW MANY ENTRIES TO ADD? ');
        String? countInput = stdin.readLineSync();
        try {
          int entriesToAdd = int.parse(countInput!);
          if (entriesToAdd <= 0) {
            print('FAILED - Please enter a positive number');
          } else {
            int addedCount = 0;
            int skippedCount = 0;
            for (int i = 0; i < entriesToAdd; i++) {
              print('\n--- Entry ${i + 1} of $entriesToAdd ---');
              stdout.write('KEY: ');
              String key = stdin.readLineSync()!;
              
              if (dataMap.containsKey(key)) {
                print('WARNING - Key "$key" already exists, skipped');
                skippedCount++;
                continue;
              }
              
              stdout.write('VALUE: ');
              String value = stdin.readLineSync()!;
              dataMap[key] = value;
              print('SUCCESS - Added "$key" => "$value"');
              addedCount++;
            }
            print('\n========================================');
            print('BATCH CREATE COMPLETED');
            print('  Added: $addedCount');
            print('  Skipped: $skippedCount');
            print('  New size: ${dataMap.length}');
            print('========================================');
          }
        } catch (e) {
          print('FAILED - Invalid number input');
        }
        stdout.write('\nPress ENTER to continue...');
        stdin.readLineSync();
        break;

      case 10: // QUIT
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
