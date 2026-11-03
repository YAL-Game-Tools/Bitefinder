import csv.*;
import csv.CSVConfig;

class CSVViewer {
	public static var table:CSVTable;
	static function isUnique(values:Array<String>) {
		for (i => value in values) {
			if (values.indexOf(value, i + 1) >= 0) return false;
		}
		return true;
	}
	static function getAutoType(name:String, rows:Array<CSVRow>):CSVConfigColumnKind {
		var values = rows.map(row -> row.getString(name));
		if (isUnique(values)) {
			return Text;
		} else return Auto;
	}
	static function parse(csvText:String, config:CSVConfig) {
		var raw = CSVParser.parse(csvText, null);
		if (config.startCell != null) {
			for (i => row in raw) {
				if (row.contains(config.startCell)) {
					config.startRow = i;
					break;
				}
			}
		}
		if (config.endRow != null) {
			var n = raw.length - config.endRow;
			if (n > 0) raw.splice(config.endRow, n);
		}
		if (config.startRow != null) {
			raw.splice(0, config.startRow);
		}
		var header = raw.shift();
		//
		var rows = raw.map(row -> new CSVRow(row[0], header, row));
		//
		var baseColumns = config.columns;
		config.columns = [];
		for (name in header) {
			if (name == null) continue;
			var col = baseColumns.find(q -> q.name == name);
			col ??= { name: name };
			col.kind ??= getAutoType(name, rows);
			config.columns.push(col);
		}
		//
		table = new CSVTable(
			config,
			document.querySelectorAuto("#table"),
			rows,
			document.querySelectorAuto("#filters"),
			document.querySelectorAuto("#match-count"),
			document.querySelectorAuto("#reset-order"),
		);
	}
	static function ready(csvText:String) {
		// https://docs.google.com/spreadsheets/d/1HeNvfR6OIzDswoThEsNHJhRso4kngc6PFR3PYymOHgU/edit?gid=0#gid=0
		var config:CSVConfig = {
			startCell: "Adventure (Links to Store)",
			columns: [
				{ name: "Adventure (Links to Store)", short: "Adventure" },
				{ name: "Level Span", short: "Level", kind: Range },
				{ name: "Foundry Support", short: "Fv" },
				{ name: "Remaster Compatible", short: "Re" },
			]
		};
		parse(csvText, config);
	}
	public static function main() {
		window.fetch("adventures.csv").then((r) -> {
			r.text().then(ready);
		});
	}
}