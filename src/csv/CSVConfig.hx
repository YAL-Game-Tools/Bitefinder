package csv;

import js.lib.Set;
import haxe.DynamicAccess;

typedef CSVConfig = {
	?storageKey:String,
	?basePath:String,
	?startRow:Int,
	?startCell:String,
	?endRow:Int,
	?defaultFilters:Array<DynamicAccess<Any>>,
	?shareParams:Array<String>,
	columns:Array<CSVColumnConfig>
};
typedef CSVColumnConfig = {
	name:String,
	?skip:Bool,
	?show:Bool,
	?canFilter:Bool,
	?short:String,
	?kind:CSVConfigColumnKind,
	// LinkColumnBase
	?abbreviations:Array<{ long:String, short:String, ?classNames:Array<String>, ?title:String }>,
	// Set/Text
	?urlColumn:String,
	// Set (LinkColumn)
	?synonyms:DynamicAccess<String>,
	?sortOrder:Array<String>,
	// Flags (MultiLinkColumn)
	?split:String,
	?sep:String,
	// Int
	?hideWhenValueIs:Array<Any>,
	//
	?knownValues:Set<String>,
}
enum abstract CSVConfigColumnKind(String) to String {
	var CKAuto = "auto";
	var CKText = "text";
	var CKRange = "range";
	var CKInt = "int";
	var CKFloat = "float";
	var CKSet = "set";
	var CKFlags = "flags";
}