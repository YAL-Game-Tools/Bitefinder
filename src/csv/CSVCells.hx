package csv;
using StringTools;

@:forward(length)
abstract CSVCells(CSVCellsRaw) from CSVCellsRaw to CSVCellsRaw {
	public var columns(get, never):Int;
	inline function get_columns() return this[0].length;
	//
	public var rows(get, never):Int;
	inline function get_rows() return this.length;
	//
	@:arrayAccess inline function getRow(y:Int) return this[y];
	@:arrayAccess inline function setRow(y:Int, row:Array<String>) return this[y] = row;
	public function trimRight() {
		for (_ in 0 ... columns) {
			var x = columns - 1;
			var empty = true;
			for (y in 0 ... rows) {
				if (this[y][x].trim() != "") {
					empty = false;
					break;
				}
			}
			if (!empty) return;
			for (y in 0 ... rows) {
				this[y].pop();
			}
		}
	}
	public function removeColumn(name:String):Bool {
		var x = this[0].indexOf(name);
		if (x < 0) return false;
		for (y in 0 ... this.length) {
			this[y].splice(x, 1);
		}
		return true;
	}
	public function insertColumn(at:Int, name:String, getter:(row:Int)->String) {
		this[0].insert(at, name);
		for (y in 1 ... rows) {
			this[y].insert(at, getter(y) ?? "");
		}
	}
	public function addColumn(name:String, getter:(row:Int)->String) {
		this[0].push(name);
		for (y in 1 ... rows) {
			this[y].push(getter(y) ?? "");
		}
	}
	public function map(name:String, mapper:(row:Int, value:String)->String) {
		var x = this[0].indexOf(name);
		if (x < 0) return false;
		for (y in 1 ... rows) {
			var row = this[y];
			row[x] = mapper(y, row[x]);
		}
		return true;
	}
}
typedef CSVCellsRaw = Array<Array<String>>;