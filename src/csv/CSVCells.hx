package csv;
import haxe.extern.EitherType;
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
	//
	public inline function getColumnIndex(name:String) return this[0].indexOf(name);
	//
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
	public function renameColumn(name:String, newName:String):Bool {
		var x = getColumnIndex(name);
		if (x >= 0) {
			this[0][x] = newName;
			return true;
		} else return false;
	}
	public function removeColumn(name:String):Bool {
		var x = getColumnIndex(name);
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
	public function getAll(name:String) {
		var x = getColumnIndex(name);
		if (x < 0) return null;
		return [for (y in 1 ... rows) this[y][x]];
	}
	public function modEach(name:String,
		mapper:EitherType<(value:String)->String, (value:String, row:Int)->String>
	) {
		var x = getColumnIndex(name);
		if (x < 0) return false;
		for (y in 1 ... rows) {
			var row = this[y];
			row[x] = (mapper:(value:String, row:Int)->String)(row[x], y);
		}
		return true;
	}
	public function modEachWith(name:String, helperName:String,
		mapper:EitherType<
			(value:String, helperValue:String)->String,
			(value:String, helperValue:String, row:Int)->String
		>
	) {
		var x = getColumnIndex(name);
		if (x < 0) return false;
		var x2 = getColumnIndex(helperName);
		if (x2 < 0) return false;
		for (y in 1 ... rows) {
			var row = this[y];
			row[x] = (mapper:(value:String, helperValue:String, row:Int)->String)(row[x], row[x2], y);
		}
		return true;
	}
}
typedef CSVCellsRaw = Array<Array<String>>;