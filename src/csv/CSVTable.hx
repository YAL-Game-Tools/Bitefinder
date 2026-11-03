package csv;

import columns.*;
import table.*;

class CSVTable extends Table<CSVRow> {
	var config:CSVConfig;
	override function initColumns() {
		inline function rv<T>(getter:CSVRow->T) return getter;
		function rl(getter:CSVRow->String) {
			return function(row) {
				var str = getter(row);
				return new WikiLink(str);
			}
		}
		//
		for (cc in config.columns) {
			var name = cc.name;
			var short = cc.short ?? name;
			var col:Column<CSVRow>;
			switch (cc.kind) {
				case Range: {
					col = new NumberRangeColumn(short, rv(row -> row.getRange(name)));
				};
				case Text: {
					col = new SimpleColumn(short, rv(row -> row.getString(name)));
				}
				default: {
					col = new LinkColumn(short, rl((row) -> row.getString(name)));
				}
			}
			if (cc.short != null) col.fullName = cc.name;
			columns.push(col);
		}
		super.initColumns();
	}
	public function new(config, table, items, filterContainer, counterElement, resetOrderElement) {
		this.config = config;
		super(table, items, filterContainer, counterElement, resetOrderElement);
	}
}
