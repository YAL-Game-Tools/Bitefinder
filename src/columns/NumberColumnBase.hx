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
	function syncSecondaryFieldVisibility(ctr:Element) {
		var op = getOpSelectValue(ctr);
		var wantAlt = op.isRange();
		var f1 = getValueField(ctr);
		f1.placeholder = wantAlt ? "min" : "0";
		var f2 = getAltValueField(ctr);
		f2.style.display = wantAlt ? "" : "none";
		f2.placeholder = "max";
	}
	override function buildFilter(ctr:Element, table:Table<T>) {
		var controls = document.createDivElement();
		controls.classList.add("controls");
		//
		var opSelect = document.createSelectElement();
		inline function addOp(label, op:NumberComparison) {
			opSelect.appendOption(label, op);
		}
		addOp("Is in range", IN);
		addOp("Is not in range", OUT);
		addOp("Is at least", GE);
		addOp("Is at most", LE);
		addOp("Is exactly", EQ);
		addOp("Is not", NE);
		opSelect.selectedIndex = 0;
		opSelect.classList.add("op");
		table.updateFiltersOn(opSelect);
		//
		var fdNumber = document.createInputElement();
		fdNumber.type = "number";
		fdNumber.classList.add("value");
		table.updateFiltersOn(fdNumber);
		//
		var fdNumber2 = document.createInputElement();
		fdNumber2.type = "number";
		fdNumber2.classList.add("alt-value");
		table.updateFiltersOn(fdNumber2);
		//
		opSelect.addEventListener("change", _ -> {
			syncSecondaryFieldVisibility(ctr);
		});
		//
		controls.appendMixed(opSelect, fdNumber, fdNumber2);
		ctr.append(controls);
	}
	inline function getOpSelect(ctr:Element) {
		return ctr.querySelectorAuto("& > .controls > select.op", SelectElement);
	}
	inline function getOpSelectValue(ctr:Element):NumberComparison {
		return cast getOpSelect(ctr).value;
	}
	inline function getValueField(ctr:Element) {
		return ctr.querySelectorAuto("& > .controls > input.value", InputElement);
	}
	inline function getAltValueField(ctr:Element) {
		return ctr.querySelectorAuto("& > .controls > input.alt-value", InputElement);
	}
	override function matchesFilter(ctr:Element, table:Table<T>, item:T):Bool {
		var op:NumberComparison = cast getOpSelect(ctr).value;
		var useRange = op.isRange();
		var v1 = getValueField(ctr).valueAsNumber;
		var v2 = useRange ? getAltValueField(ctr).valueAsNumber : 0;
		var itemValue = getter(item);
		if (useRange) {
			var not = op == OUT;
			if (Math.isFinite(v1)) {
				if (compareValue(itemValue, GE, v1) == not) return false;
			}
			if (Math.isFinite(v2)) {
				if (compareValue(itemValue, LE, v2) == not) return false;
			}
			return true;
		} else {
			if (!Math.isFinite(v1)) return true;
			return compareValue(itemValue, op, v1);
		}
	}
	override function saveFilter(ctr:Element, table:Table<T>):DynamicAccess<Any> {
		var q = createFilterObject(ctr);
		var op = getOpSelectValue(ctr);
		q["op"] = op;
		q["value"] = getValueField(ctr).value;
		if (op.isRange()) q["alt"] = getAltValueField(ctr).value;
		return q;
	}
	override function loadFilter(ctr:Element, table:Table<T>, q:DynamicAccess<Any>) {
		super.loadFilter(ctr, table, q);
		getOpSelect(ctr).value = q["op"];
		getValueField(ctr).value = q["value"];
		if (q.exists("alt")) {
			getAltValueField(ctr).value = q["alt"];
		}
		syncSecondaryFieldVisibility(ctr);
	}
}
enum abstract NumberComparison(String) to String {
	var IN;
	var OUT;
	var EQ;
	var NE;
	var GE;
	var LE;
	public inline function isRange() {
		return this == IN || this == OUT;
	}
}