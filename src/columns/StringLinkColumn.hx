package columns;

import js.html.TableCellElement;
import haxe.extern.EitherType;

/**
	Uses string filters but value can link somewhere
	(e.g. for AoN names without adding them to commonLinks)
**/
class StringLinkColumn<T:TableValue> extends StringColumn<T> {
	public var printer:T->EitherType<String, WikiLink>;
	public function new(name, getter, printer) {
		super(name, getter);
		this.printer = printer;
	}
	override function buildValue(td:TableCellElement, q:T) {
		var either = printer(q);
		if (either == null) {
			// OK!
		} else if (either is String) {
			td.append(either);
		} else {
			var link:WikiLink = either;
			td.append(link.toElement());
		}
	}
}