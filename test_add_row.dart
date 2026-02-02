void main() {
  // Simulate the data structure
  final _data = <String, dynamic>{
    "columns": [
      {"id": "id", "label": "ID", "type": "number"},
      {"id": "name", "label": "Name", "type": "string"},
      {"id": "age", "label": "Age", "type": "number"}
    ],
    "rows": [
      {"id": 1, "name": "Alice", "age": 25},
      {"id": 2, "name": "Bob", "age": 30}
    ]
  };

  print('Initial rows: ${(_data["rows"] as List).length}');

  // Simulate addRow
  final columns = _data["columns"] as List<dynamic>;
  print('Columns found: ${columns.length}');

  final newRow = <String, dynamic>{};
  for (var column in columns) {
    final columnId = column["id"] as String;
    final columnType = column["type"] as String;

    if (columnType == "number") {
      newRow[columnId] = 0;
    } else {
      newRow[columnId] = "";
    }
  }

  print('New row created: $newRow');

  final rows = _data["rows"] as List<dynamic>;
  rows.add(newRow);

  print('After addRow: ${(_data["rows"] as List).length}');
  print('Final data: $_data');
}
