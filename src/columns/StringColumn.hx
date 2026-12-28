package columns;

import js.lib.RegExp;
import js.html.InputElement;
import js.html.SelectElement;
import js.html.Element;

class StringColumn<T:TableValue> extends SimpleColumn<T> {
	public function new(name, getter) {
		super(name, getter);
		canFilter = true;
	}
	//
	inline function getOpSelect(ctr:Element) {
		return ctr.querySelectorAuto("& > .controls > select.op", SelectElement);
	}
	inline function getOp(ctr:Element):StringComparison {
		return cast getOpSelect(ctr).value;
	}
	inline function getValueField(ctr:Element) {
		return ctr.querySelectorAuto("& > .controls > input.value", InputElement);
	}
	inline function getValue(ctr:Element):String {
		return getValueField(ctr).value;
	}
	//
	var cachedRegExps:Array<RegExp> = null;
	var cachedNeedle:String = null;
	var cachedMode:StringComparison = null;
	function getRegExp(ctr:Element, op:StringComparison) {
		var val = getValue(ctr);
		if (val != cachedNeedle || op != cachedMode) {
			var rs = val.replaceAll(jr(~/([.*+?^${}()|[\]\/\\])/g), "\\$1");
			cachedRegExps = switch (op) {
				case StartsWith: [new RegExp('^$rs', "i")];
				case Contains: [new RegExp(rs.replaceAll(jr(~/ /g), ".+?"), "i")];
				case NoContains: rs.split(" ").filter(s -> s != "").map(s -> new RegExp(s, "i"));
				default: [];
			}
			cachedNeedle = val;
			cachedMode = op;
			//Console.log(cachedNeedle, cachedRegExps);
		}
		return cachedRegExps;
	}
	//
	override function buildFilter(ctr:Element, table:Table<T>) {
		var controls = document.createDivElement();
		controls.classList.add("controls");
		//
		var opSelect = document.createSelectElement();
		inline function addOp(label, op:StringComparison) {
			opSelect.appendOption(label, op);
		}
		addOp("Contains", Contains);
		addOp("Does not contain", NoContains);
		addOp("Starts with", StartsWith);
		opSelect.selectedIndex = 0;
		opSelect.classList.add("op");
		table.updateFiltersOn(opSelect);
		//
		var fdSnip = document.createInputElement();
		fdSnip.type = "text";
		fdSnip.classList.add("value");
		table.updateFiltersOn(fdSnip);
		//
		controls.appendMixed(opSelect, fdSnip);
		ctr.append(controls);
	}
	override function matchesFilter(ctr:Element, table:Table<T>, item:T):Bool {
		var op = getOp(ctr);
		var rxs = getRegExp(ctr, op);
		var val = getter(item);
		switch (op) {
			case Contains, StartsWith:
				for (rx in rxs) {
					if (!rx.test(val)) return false;
				}
				return true;
			case NoContains:
				for (rx in rxs) {
					if (rx.test(val)) return false;
				}
				return true;
			default: return true;
		}
	}
}
enum abstract StringComparison(String) to String {
	var Contains = "C";
	var NoContains = "NC";
	var StartsWith = "SW";
}