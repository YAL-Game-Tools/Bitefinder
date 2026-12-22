package spellhearts;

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
	public var suffix:String;
	public function new() {
		super();
	}
	public function assignRaw(raw:Any) {
		for (key in Reflect.fields(raw)) {
			var val = Reflect.field(raw, key);
			Reflect.setField(this, key, val);
		}
	}
}