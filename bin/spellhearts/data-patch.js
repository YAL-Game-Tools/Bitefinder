(() => {
//
var tmp = "⌛";
var minute = "⏰";
var oneOff = "1️⃣";
var freeAction = "◇";
function shortDamageType(type) {
	if (type.startsWith("p.")) {
		return "p." + shortDamageType(type.substring(2));
	}
	switch (type) {
		case "Bludgeoning": return "B";
		case "Piercing": return "P";
		case "Slashing": return "S";
		default: return type;
	}
}
function shortDamageTypes(snip) {
	var parts = snip.split("/");
	if (parts.length >= 3) return "Multiple"
	return parts.map(shortDamageType)
}
//
function saveBonus(against) {
	return {
		kind: "Saving Throw Bonus",
		saveBonusType: against,
		short: "+i/" + against,
	}
}
function tempDamage(damageType) {
	return {
		kind: "Temporary Damage Bonus",
		short: "🗡️" + damageType,
		tempDamageType: damageType,
	}
}
//
function resist(against) {
	return {
		kind: "Passive Resistance",
		short: "⛊" + shortDamageTypes(against),
		passiveResistance: against.split("/"),
	}
}
function tempResist(against) {
	return {
		kind: "Temporary Resistance",
		short: "⌛⛊" + shortDamageTypes(against),
		tempResistance: against.split("/"),
	}
}
function minuteResist(against) {
	return {
		kind: "Minute-long Resistance",
		short: "⏰⛊ " + shortDamageTypes(against),
		minuteResistance: against.split("/"),
	}
}
//
function once(short, action) {
	return {
		kind: "One-off",
		oneOffEffect: action ?? short,
		short: oneOff + short,
	}
}
function critEffect(short, long) {
	return {
		kind: "Crit. effect",
		short: "⦻ " + short,
		critEffect: long,
	}
}
function tempRune(rune) {
	return {
		kind: "Temporary Rune",
		short: tmp + rune,
		tempRune: rune,
	}
}
//
function passive(short, long) {
	return {
		kind: "Passive Effect",
		short,
		passiveEffect: long ?? short,
	}
}
function tempEffect(short, long) {
	return {
		kind: "Temporary Effect",
		short: tmp + short,
		tempEffect: long ?? short,
	}
}
function minuteEffect(short, long) {
	return {
		kind: "Minute-long Effect",
		short: minute + short,
		minuteEffect: long ?? short,
	}
}
//
window.dataPatch = {
	"Cheery Chime": {
		armor: saveBonus("Emotion"),
		weapon: tempDamage("Mental"),
	},
	"Helping Hand": {
		armor: passive("+Bulk", "Bulk Limits"),
		weapon: passive("+i:Aid", "Item bonus to Aid"),
	},
	"All-Seeing Eye": {
		armor: resist("Illusion"),
		weapon: tempEffect("khFC", "Fortune on Hidden/Concealed checks"),
	},
	"Deathbane Crescent": {
		armor: tempResist("Undead"),
		weapon: tempDamage("Vitality"),
	},
	"Thirsty Chalice": {
		armor: tempEffect("Concealed"),
		weapon: tempDamage("Void"),
	},
	"Flaming Star": {
		armor: resist("Fire"),
		weapon: tempDamage("Fire"),
	},
	"Grim Sandglass": {
		armor: resist("Void"),
		weapon: tempDamage("Void"),
	},
	"Perfect Droplet": {
		armor: resist("Void"),
		weapon: once("Phase", "Move through enemies"),
	},
	"Foxglove Token": {
		armor: resist("Poison"),
		weapon: tempDamage("Poison"),
	},
	"Clay Sphere": {
		armor: resist("Precision"),
		weapon: minuteEffect("Versatile", "Versatile B/P/S"),
	},
	"Rime Crystal": {
		armor: resist("Cold"),
		weapon: tempDamage("Cold"),
	},
	"Polished Demon Horn": {
		armor: resist("Unholy"),
		weapon: tempDamage("Mental"),
	},
	"Heartmoss": {
		armor: resist("Mental"),
		weapon: minuteEffect("Nonlethal")
	},
	"Jolt Coil": {
		armor: resist("Electricity"),
		weapon: tempDamage("Electricity"),
	},
	"Cerebral Barbell": {
		armor: resist("Force"),
		weapon: tempDamage("Force"),
	},
	"Trinity Geode": {
		armor: tempResist("Physical"),
		weapon: tempDamage("Bludgeoning"),
	},
	"Pickled Demon Tongue": {
		armor: resist("Acid/Demon"),
		weapon: tempDamage("Acid"),
	},
	"Five-Feather Wreath": {
		armor: resist("Falling"),
		weapon: once("Fly", "Fly"),
	},
	"Spiny Lodestone": {
		armor: passive("+i:Athletics"),
		weapon: tempDamage("Piercing")
	},
	"Devilwing Badge": {
		armor: resist("Fire/Unholy"),
		weapon: tempDamage("Spirit"),
	},
	"Thorn Triad": {
		armor: tempResist("Bludgeoning/Piercing"),
		weapon: tempDamage("Bleed"),
	},
	"Resonating Fork": {
		armor: resist("Sonic"),
		weapon: once("Deafen", "Deafening strike"),
	},
	"Jester's Bell": {
		armor: resist("Mental"),
		weapon: once("Irate", "Irate Strike"),
	},
	"Beastmaster's Sigil": {
		armor: saveBonus("Poison"),
		weapon: critEffect("Bleed*", "1d6 bleed (conditional)"),
	},
	"Phantasmal Doorknob": {
		armor: passive("+i:Pick Lock"),
		weapon: critEffect("Dazzle", "Dazzled"),
	},
	"Enigma Mirror": {
		armor: tempEffect("Concealed"),
		weapon: tempEffect("+2s Deception", "Thicket of Knives"),
	},
	"Warding Statuette": {
		armor: resist("Ranged"),
		weapon: once("+1s AC", "Status bonus to AC"),
	},
	"Hydrating Pinwheel": {
		armor: resist("p.Acid/p.Fire"),
		weapon: tempDamage("p.Cold"),
	},
	"Energizing Vial": {
		armor: tempEffect(freeAction + "Step"),
		weapon: tempDamage("p.Electricity"),
	},
	"Silver Tongue": {
		armor: saveBonus("Linguistic"),
		weapon: tempEffect("+i:Demoralize", "Temporary item bonus to Demoralize"),
	},
	"Brightbloom Posy": {
		armor: passive("Flower Speak", "Speak with Flowers"),
		weapon: once("Sicken", "Sickening Strike"),
	},
	"Desolation Locket": {
		armor: saveBonus("Emotion"),
		weapon: once("Slow", "Slowing Aura"),
	},
	"Lightweave Scarf": {
		armor: saveBonus("Illusion"),
		weapon: once("Confused", "Confusing Strike"),
	},
	"Vigilant Eye": {
		armor: passive("!Off-guard*"),
		weapon: passive("+1 FC", "Concealed/Hidden flat check DC decrease"),
	},
	"Sanguine Fang": {
		armor: resist("Bleed"),
		weapon: tempDamage("Bleed"),
	},
	"Saurian Spike": {
		armor: passive("Scent"),
		weapon: once("Frighten", "Frighten on polymorph"),
	},
	"Jyoti's Feather": {
		armor: saveBonus("Death/Void"),
		weapon: passive("Vitalizing"),
	},
	"Judgment Thurible": {
		armor: once("Protection"),
		weapon: tempRune("(un)Holy"),
	},
	"Wyrm Spindle": {
		armor: minuteResist("Fire/Force/Mental/Spirit"),
		weapon: once("Dragon Breath"),
	},
	"Ghostcaller's Planchette": {
		armor: tempResist("Physical"),
		weapon: tempRune("Ghost Touch"),
	},
	"Radiant Prism": {
		armor: tempEffect("Concealed"),
		weapon: tempRune("Brilliant"),
	},
};
})();