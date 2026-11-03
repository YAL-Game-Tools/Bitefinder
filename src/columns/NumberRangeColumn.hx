package columns;

import columns.NumberColumnBase.NumberComparison;
import table.*;
import js.lib.RegExp;

class NumberRangeColumn<T:TableValue> extends NumberColumnBase<T, NumberRange> {
	override function compareValue(val:NumberRange, op:NumberComparison, ref:Float):Bool {
		if (val == null) return false;
		return switch (op) {
			case EQ: val.min == ref && val.max == ref;
			case NE: !(val.min == ref && val.max == ref);
			case LE: val.max <= ref;
			case GE: val.min >= ref;
			default: false;
		}
	}
	override function compare(a:T, b:T, asc:Bool):Int {
		var av = getter(a);
		var bv = getter(b);
		var d = asc ? av.min - bv.min : av.max - bv.max;
		return d < 0 ? -1 : (d > 0 ? 1 : 0);
	}
}
class NumberRange {
	public var min:Float;
	public var max:Float;
	public function new(min:Float, max:Float) {
		if (min <= max) {
			this.min = min;
			this.max = max;
		} else {
			this.min = max;
			this.max = min;
		}
	}
	@:keep public function toString() {
		if (min == max) return "" + min;
		return '$min-$max';
	}
	static var rxRange = {
		var rsNumber = "-?" + "\\d+" + "(?:" + "\\." + "\\d*" + ")?";
		new RegExp(
			"^\\s*"
			+ '($rsNumber)'
			+ "(?:"
				+ "\\s*-\\s*"
				+ '($rsNumber)'
			+ ")?"
		);
	};
	public static inline function canParse(s:String) {
		return rxRange.test(s);
	}
	public static function parse(s:String) {
		var mt = rxRange.exec(s);
		if (mt == null) return null;
		var min = Std.parseFloat(mt[1]);
		var max = mt[2] != null ? Std.parseFloat(mt[2]) : min;
		return new NumberRange(min, max);
	}
}