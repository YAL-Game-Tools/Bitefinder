package csv;

import haxe.DynamicAccess;

typedef CSVConfig = {
	?startRow:Int,
	?startCell:String,
	?endRow:Int,
	columns:Array<CSVColumnConfig>
};
typedef CSVColumnConfig = {
	name:String,
	?short:String,
	?kind:CSVConfigColumnKind,
	?sep:String,
	// Set (LinkColumn)
	?synonyms:DynamicAccess<String>,
}
enum abstract CSVConfigColumnKind(String) to String {
	var Auto = "auto";
	var Text = "text";
	var Range = "range";
	var Set = "set";
}