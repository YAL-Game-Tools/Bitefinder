package csv;

import columns.NumberRangeColumn.NumberRange;
import js.lib.Map;
import table.TableValue;
using StringTools;
using tools.NativeString;

class CSVRow extends TableValue {
	private var map = new Map<String, Any>();
	public var name:String;
	public function new(name:String, header:Array<String>, values:Array<String>) {
		this.name = name;
		super();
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
	public function getInt(key:String, defValue = 0):Int {
		return Std.parseInt(map.get(key) ?? "") ?? defValue;
	}
	public function getNumber(key:String, defValue = 0.0):Float {
		var f = Std.parseFloat(map.get(key) ?? "");
		if (Math.isFinite(f)) return f;
		return defValue;
	}
	var rangeCache = new Map<String, NumberRange>();
	public function getRange(key:String) {
		if (rangeCache.has(key)) return rangeCache.get(key);
		var str = getString(key);
		var range = NumberRange.parse(str);
		rangeCache.set(key, range);
		return range;
	}
	var flagsCache = new Map<String, Array<String>>();
	public function getFlags(key:String, sep:String) {
		var flags = flagsCache.get(key);
		if (flags != null) return flags;
		var val = getString(key).trim();
		if (val == "") {
			flags = [];
		} else flags = val.split(sep).map(s -> {
			return s.trim().capitalize();
		});
		flagsCache.set(key, flags);
		return flags;
	}
}