package csv;

import haxe.DynamicAccess;
import columns.*;
import table.*;

class CSVTable extends PersistentTable<CSVRow> {
	var config:CSVConfig;
	override function getShareURL(base:String, params:String):String {
		var p = ["m=" + CSVViewer.mode];
		p = p.concat(config.shareParams ?? []);
		p.push(params);
		return '$base?' + p.join("&");
	}
	override function getDefaultFilters():Array<DynamicAccess<Any>> {
		return config.defaultFilters ?? [];
	}
	override function initColumns() {
		storageKey = config.storageKey ?? storageKey;
		basePath = "https://yal.cc/game-tools/pf2e/csv/";
		inline function rv<T>(getter:CSVRow->T) return getter;
		function rl(getter:CSVRow->String) {
			return function(row) {
				var str = getter(row);
				return str != "" ? new WikiLink(str) : null;
			}
		}
		//
		for (cc in config.columns) {
			if (cc.skip) continue;
			var name = cc.name;
			var short = cc.short ?? name;
			var linkCol:LinkColumnBase<CSVRow> = null;
			var col:Column<CSVRow>;
			col = switch (cc.kind) {
				case CKInt: {
					var nc = new NumberColumn(short, rv(row -> row.getInt(name)));
					if (cc.hideWhenValueIs != null) {
						var set = new js.lib.Set(cc.hideWhenValueIs);
						nc.hideWhen = i -> set.has(i);
					}
					nc;
				};
				//case CKFloat: new NumberColumn(short, rv(row -> row.getNumber(name)));
				case CKRange: new NumberRangeColumn(short, rv(row -> row.getRange(name)));
				case CKText: {
					var urlCol = cc.urlColumn;
					if (urlCol != null) {
						new StringLinkColumn(short,
							rv(row -> row.getString(name)),
							rv(row -> {
								var text = row.getString(name);
								var url = row.getString(urlCol);
								new WikiLink(text, url != "" ? url : null);
							})
						);
					} else new StringColumn(short, rv(row -> row.getString(name)));
				};
				case CKFlags: {
					var split = cc.split ?? ",";
					linkCol = new MultiLinkColumn(short, rv((row) -> {
						return row.getFlags(name, split).map(s -> (s:WikiLink));
					}));
					if (cc.sep != null) linkCol.valueMultiSep = cc.sep;
					linkCol;
				};
				default: {
					var urlCol = cc.urlColumn;
					var singleLinkColumn;
					if (urlCol != null) {
						singleLinkColumn = new LinkColumn(short, rv((row) -> {
							var url = row.getString(urlCol);
							new WikiLink(row.getString(name), url != "" ? url : null);
						}));
					} else singleLinkColumn = new LinkColumn(short, rl((row) -> row.getString(name)));
					if (cc.sortOrder != null) {
						for (i => s in cc.sortOrder) {
							singleLinkColumn.sortOrder[s] = i;
						}
					}
					(linkCol = singleLinkColumn);
				};
			}
			if (linkCol != null) {
				if (cc.abbreviations != null) {
					for (abbr in cc.abbreviations) {
						linkCol.addValueAbbr(abbr.long, abbr.short, abbr.classNames, abbr.title);
					}
				}
			}
			if (cc.canFilter != null) col.canFilter = cc.canFilter;
			if (cc.show != null) col.show = cc.show;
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
