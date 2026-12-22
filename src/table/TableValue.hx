package table;
import js.html.TableRowElement;

class TableValue {
	public var row:TableRowElement;
	
	public function new() {
		init();
	}
	public function init() {
		row = js.Browser.document.createTableRowElement();
		(cast row).tableValue = this;
	}
}