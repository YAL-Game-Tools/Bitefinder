package tools;
import haxe.extern.EitherType;
import haxe.Constraints.Function;
import js.lib.HaxeIterator;
import js.lib.RegExp;
import js.lib.Iterator;

class NativeString {
	public static function matchAll(s:String, rx:RegExp) {
		var jsIter:Iterator<Array<String>> = (cast s).matchAll(rx);
		var hxIter = new HaxeIterator(jsIter);
		return [for (m in hxIter) m];
	}
	public static inline function mapRegExp(s:String, rx:RegExp, fn:Function) {
		return (cast s).replaceAll(rx, fn);
	}
	public static inline function replaceAll(s:String, what:EitherType<String, RegExp>, by:EitherType<Function, String>) {
		return (cast s).replaceAll(what, by);
	}
	public static function capitalize(s:String) {
		return s.charAt(0).toUpperCase() + s.substring(1);
	}
}