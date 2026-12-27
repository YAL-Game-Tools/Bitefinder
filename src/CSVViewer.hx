import js.html.URLSearchParams;
import csv.*;
import csv.modes.*;
import csv.CSVConfig;

class CSVViewer {
	public static var status(get, set):String;
	static var statusLabel = document.getElementById("status-text");
	static inline function get_status() return statusLabel.innerText;
	static inline function set_status(s) return statusLabel.innerText = s;
	//
	public static var mode:String;
	public static var searchParams:URLSearchParams;
	//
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
			return CKText;
		} else return CKAuto;
	}
	public static function parseCSV(raw:Array<Array<String>>, config:CSVConfig) {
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
		return table;
	}
	public static function parseText(csvText:String, config:CSVConfig) {
		var raw = CSVParser.parse(csvText, null);
		parseCSV(raw, config);
	}
	public static function main() {
		searchParams = new URLSearchParams(document.location.search);
		mode = searchParams.get("m");
		switch (mode) {
			case "marty-spells": GMMartysSpellTierList.init();
			case "adventures": TestMode.init();
			default: {
				if (mode != null) {
					status = '"$mode" is not a recognized mode.';
				} else status = 'No mode has been provided via ?m';
			}
		}
	}
}