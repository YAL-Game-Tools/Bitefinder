package spellhearts;

import js.lib.RegExp;
using tools.NativeString;
using StringTools;

class Spellheart extends table.TableValue {
	public var name:String;
	public var level:Int;
	public var rarity:String;
	public var traits:Array<String>;
	public var price:Int;
	public var cantrip:String;
	public var spells:Array<String>;
	public var weapon:String;
	public var armor:String;
	public var publication:String;
	//
	public var weaponEffect:SpellheartEffect;
	public var armorEffect:SpellheartEffect;
	public var suffix:String;
	public var publicationIsAP:Bool;
	//
	public function new() {
		super();
	}
	public function assignRaw(raw:Any) {
		for (key in Reflect.fields(raw)) {
			var val = Reflect.field(raw, key);
			Reflect.setField(this, key, val);
		}
		weapon = FoundryDetagger.run(weapon);
		armor = FoundryDetagger.run(armor);
		// pubs = new Set(); for (s of dataItems) pubs.add(s.publication); pubs;
		static var rxAP = new RegExp("#\\d+");
		publicationIsAP = publication.contains("Adventure Path") || rxAP.test(publication);
	}
}