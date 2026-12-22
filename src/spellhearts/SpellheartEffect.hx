package spellhearts;

typedef SpellheartEffect = {
	kind:String,
	short:String,
	saveBonusType:String,
	tempDamageType:String,
	oneOffEffect:String,
	critEffect:String,
	passiveEffect:String,
	tempRune:String,
	tempEffect:String,
	minuteEffect:String,
	//
	passiveResistance:Array<String>,
	tempResistance:Array<String>,
	minuteResistance:Array<String>,
	//
}