import 'package:flutter/material.dart';

/// Controller for managing dynamic table data
class DynamicTableController extends ChangeNotifier {
  late Map<String, dynamic> _data;

  DynamicTableController({Map<String, dynamic>? initialData}) {
    _data = initialData ??
        {
          "columns": [],
          "rows": [],
        };
  }

  /// Get the current table data in JSON format
  Map<String, dynamic> get data => _data;

  /// Add a new row with empty values
  void addRow() {
    final columns = _data["columns"] as List;
    if (columns.isEmpty) {
      return;
    }

    final newRow = <String, dynamic>{};
    for (var column in columns) {
      final columnId = column["id"] as String;
      final columnType = column["type"] as String;

      // Initialize with default values based on type
      if (columnType == "number") {
        newRow[columnId] = 0;
      } else {
        newRow[columnId] = "";
      }
    }

    final rows = _data["rows"] as List;
    rows.add(newRow);
    notifyListeners();
  }

  /// Remove a row by index
  void removeRow(int index) {
    final rows = _data["rows"] as List;
    if (index >= 0 && index < rows.length) {
      rows.removeAt(index);
      notifyListeners();
    }
  }

  /// Add a new column
  void addColumn({required String label, required String type}) {
    final columns = _data["columns"] as List;

    // Generate column ID from label
    final id = label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

    columns.add({
      "id": id,
      "label": label,
      "type": type,
    });

    // Add default value to existing rows
    final rows = _data["rows"] as List;
    for (var row in rows) {
      if (type == "number") {
        (row as Map<String, dynamic>)[id] = 0;
      } else {
        (row as Map<String, dynamic>)[id] = "";
      }
    }

    notifyListeners();
  }

  /// Remove a column by index
  void removeColumn(int index) {
    final columns = _data["columns"] as List;
    if (index >= 0 && index < columns.length) {
      final columnId = columns[index]["id"];
      columns.removeAt(index);

      // Remove column data from all rows
      final rows = _data["rows"] as List;
      for (var row in rows) {
        (row as Map<String, dynamic>).remove(columnId);
      }

      notifyListeners();
    }
  }

  /// Update a cell value
  void updateCell(int rowIndex, String columnId, dynamic value) {
    final rows = _data["rows"] as List;
    if (rowIndex >= 0 && rowIndex < rows.length) {
      final row = rows[rowIndex] as Map<String, dynamic>;
      row[columnId] = value;
      notifyListeners();
    }
  }

  /// Clear all data
  void clear() {
    _data = {
      "columns": [],
      "rows": [],
    };
    notifyListeners();
  }

  /// Load data from JSON
  void loadFromJson(Map<String, dynamic> jsonData) {
    _data = jsonData;
    notifyListeners();
  }
}

/// Dynamic table widget that displays and manages table data
class DynamicTable extends StatelessWidget {
  final DynamicTableController controller;

  const DynamicTable({
    Key? key,
    required this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final columns = controller.data["columns"] as List;
        final rows = controller.data["rows"] as List;

        if (columns.isEmpty) {
          return Center(
            child: Text(
              'No columns added yet.\nClick "Add Column" to get started.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: DataTable(
                      columnSpacing: 20,
                      columns: [
                        // Action column
                        const DataColumn(
                          label: Text('Action'),
                        ),
                        // Data columns
                        ...columns.map((column) {
                          final label = column["label"] as String;
                          return DataColumn(label: Text(label));
                        }).toList(),
                      ],
                      rows: [
                        ...List.generate(rows.length, (index) {
                          final row = rows[index] as Map<String, dynamic>;
                          return DataRow(
                            cells: [
                              // Action cell
                              DataCell(
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 18),
                                  onPressed: () {
                                    controller.removeRow(index);
                                  },
                                ),
                              ),
                              // Data cells
                              ...columns.map((column) {
                                final columnId = column["id"] as String;
                                final columnType = column["type"] as String;

                                return DataCell(
                                  SizedBox(
                                    width: 120,
                                    child: TextFormField(
                                      initialValue: row[columnId].toString(),
                                      keyboardType: columnType == "number"
                                          ? TextInputType.number
                                          : TextInputType.text,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        contentPadding: const EdgeInsets.all(8),
                                      ),
                                      onChanged: (value) {
                                        final parsedValue =
                                            columnType == "number"
                                                ? (int.tryParse(value) ?? 0)
                                                : value;
                                        controller.updateCell(
                                          index,
                                          columnId,
                                          parsedValue,
                                        );
                                      },
                                    ),
                                  ),
                                );
                              }).toList(),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No rows added yet.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
