package columns;

import columns.NumberColumnBase.NumberComparison;
import haxe.DynamicAccess;
import js.html.InputElement;
import js.html.SelectElement;
import js.html.Element;
import table.Table;
import js.html.TableCellElement;
import js.Browser.document;
using tools.HtmlTools;

class NumberColumn<T:table.TableValue> extends NumberColumnBase<T, Int> {
	override function compare(a:T, b:T, asc:Bool):Int {
		return getter(a) - getter(b);
	}
	override function compareValue(val:Int, op:NumberComparison, ref:Float):Bool {
		if (val == null) return false;
		return switch (op) {
			case EQ: val == ref;
			case NE: val != ref;
			case LE: val <= ref;
			case GE: val >= ref;
			default: false;
		}
	}
}