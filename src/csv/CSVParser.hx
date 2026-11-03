package csv;

import js.html.File;

@:native("CSV")
extern class CSVParser {
	static function parse(snip:String, dialect:CSVDialect):Array<Array<String>>;
}
typedef CSVDialect = {
	csvddfVersion:Float,
	delimiter:String,
	doubleQuote:Bool,
	lineTerminator:String,
	quoteChar:String,
	skipInitialSpace:Bool,
	header:Bool,
	commentChar:String
};