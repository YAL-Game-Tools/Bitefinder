package columns;

import js.html.TableCellElement;

class SimpleColumn<T:table.TableValue> extends Column<T> {
	public var getter:T->String;
	public function new(name, getter) {
		super(name);
		this.getter = getter;
		canSort = true;
	}
	override function buildValue(td:TableCellElement, q:T) {
		td.append(getter(q));
	}
	override function compare(a:T, b:T, asc:Bool):Int {
		var av = getter(a) ?? "";
		var bv = getter(b) ?? "";
		return av == bv ? 0 : (av < bv ? -1 : 1);
	}
}