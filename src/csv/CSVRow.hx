package csv;

import columns.NumberRangeColumn.NumberRange;
import js.lib.Map;
import table.TableValue;

class CSVRow extends TableValue {
	private var map = new Map<String, Any>();
	public function new(name:String, header:Array<String>, values:Array<String>) {
		super(name);
		for (i => key in header) {
			map.set(key, values[i]);
		}
	}
	public inline function get(key:String):Any {
		return map.get(key);
	}
	public function getString(key:String):String {
		var val = map.get(key);
		if (val == null) return "";
		if (!(val is String)) {
			val = Std.string(val);
			map.set(key, val);
		}
		return val;
	}
	var rangeCache = new Map<String, NumberRange>();
	public function getRange(key:String) {
		if (rangeCache.has(key)) return rangeCache.get(key);
		var str = getString(key);
		var range = NumberRange.parse(str);
		rangeCache.set(key, range);
		return range;
	}
}