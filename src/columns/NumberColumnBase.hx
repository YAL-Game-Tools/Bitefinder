package columns;

import haxe.DynamicAccess;
import js.html.InputElement;
import js.html.SelectElement;
import js.html.Element;
import table.Table;
import js.html.TableCellElement;
import js.Browser.document;
using tools.HtmlTools;

class NumberColumnBase<T:table.TableValue, N> extends Column<T> {
	public var getter:T->N;
	public var prefix = "";
	public var suffix = "";
	public var hideWhen:N->Bool = null;
	public function new(name, getter) {
		super(name);
		this.getter = getter;
		canSort = true;
		canFilter = true;
	}
	override function compare(a:T, b:T, asc:Bool) {
		throw "TODO!";
		return 0;
	}
	public function compareValue(val:N, op:NumberComparison, ref:Float):Bool {
		throw "TODO!";
	}
	override function buildValue(td:TableCellElement, q:T) {
		var value = getter(q);
		if (value == null) return;
		if (hideWhen != null && hideWhen(value)) return;
		td.append(prefix + value + suffix);
	}
	override function buildFilter(ctr:Element, table:Table<T>) {
		var opSelect = document.createSelectElement();
		function addOp(label, op:NumberComparison) {
			opSelect.appendOption("Is at least", op);
		}
		addOp("Is at least", GE);
		addOp("Is at most", LE);
		addOp("Is exactly", EQ);
		addOp("Is not", NE);
		opSelect.classList.add("op");
		table.updateFiltersOn(opSelect);
		//
		var fdNumber = document.createInputElement();
		fdNumber.type = "number";
		fdNumber.classList.add("value");
		table.updateFiltersOn(fdNumber);
		//
		ctr.appendMixed(opSelect, " ", fdNumber);
	}
	inline function getOpSelect(ctr:Element) {
		return ctr.querySelectorAuto("& > select.op", SelectElement);
	}
	inline function getValueField(ctr:Element) {
		return ctr.querySelectorAuto("& > input.value", InputElement);
	}
	override function matchesFilter(ctr:Element, table:Table<T>, item:T):Bool {
		var op:NumberComparison = cast getOpSelect(ctr).value;
		var filterValue = getValueField(ctr).valueAsNumber;
		var itemValue = getter(item);
		if (!Math.isFinite(filterValue)) return true;
		return compareValue(itemValue, op, filterValue);
	}
	override function saveFilter(ctr:Element, table:Table<T>):DynamicAccess<Any> {
		var q = createFilterObject(ctr);
		q["op"] = getOpSelect(ctr).value;
		q["value"] = getValueField(ctr).value;
		return q;
	}
	override function loadFilter(ctr:Element, table:Table<T>, q:DynamicAccess<Any>) {
		super.loadFilter(ctr, table, q);
		getOpSelect(ctr).value = q["op"];
		getValueField(ctr).value = q["value"];
	}
}
enum abstract NumberComparison(String) to String {
	var EQ;
	var NE;
	var GE;
	var LE;
}