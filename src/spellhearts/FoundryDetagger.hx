package spellhearts;

import js.lib.RegExp;
using StringTools;
using tools.NativeString;

/**
	Replaces Foundry-specific @tags with plaintext
**/
class FoundryDetagger {
	public static function run(text:String) {
		if (text == null) return null;
		//
		static var rxTraits = new RegExp('^(?:' + '\\(' + '[^)]+?' + '\\)' + ')+', "g");
		text = text.replaceAll(rxTraits, "");
		//
		static var rxUUID = new RegExp('@UUID' + '\\[' + '[^\\]]+?' + '\\]'
			+ '\\{' + '([^\\}]+?)' + '\\}'
		, "g");
		text = text.replaceAll(rxUUID, "$1");
		//
		static var rxTag = new RegExp('</?\\w+>', "g");
		text = text.replaceAll(rxTag, "");
		//
		static var rxTemplate = new RegExp('@Template\\[(.+?)\\]', "g");
		text = text.mapRegExp(rxTemplate, function(_, inner:String) {
			var parts = inner.split("|");
			var kind = parts.shift();
			var distancePart = parts.find(p -> p.startsWith("distance:"));
			if (distancePart == null) return kind;
			var distStr = distancePart.substring("distance:".length);
			return distStr + 'ft $kind';
		});
		//
		static var rxCheck = new RegExp("@Check\\[(.+?)\\]", "g");
		text = text.mapRegExp(rxCheck, function(_, inner:String) {
			var parts = inner.split("|").map(p -> p.toLowerCase());
			var save = "?";
			for (maybeSave in ["Fortitude", "Reflex", "Will"]) {
				if (parts.contains(maybeSave.toLowerCase())) {
					save = maybeSave;
					break;
				}
			}
			//
			var dcPart = parts.find(p -> p.startsWith("dc:"));
			var dc = Std.parseInt(dcPart.substring(3));
			if (dc != null) {
				return 'DC $dc $save';
			} else return '$save';
		});
		//
		static var rxDamage = new RegExp('@Damage\\['
			+ '(.+?)'
			+ '\\[(.+?)\\]'
			+ '.*?'
			+ '\\]'
			+ '(?:'
				+ '\\{' + '(.+?)' + '\\}'
			+ ')?'
		, "g");
		return text.mapRegExp(rxDamage, function(_, damage:String, type:String, label:String) {
			return label ?? (damage + " " + type.replaceAll(",", " "));
		});
		//
		return text;
	}
}