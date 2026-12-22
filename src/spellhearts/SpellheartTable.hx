package spellhearts;
import WikiLink.WikiLinkImpl;
import columns.*;
import table.*;

class SpellheartTable extends PersistentTable<Spellheart> {
	override function initColumns() {
		storageKey = "yal.pf2e.pike.filters";
		basePath = 'https://yal.cc/game-tools/pf2e/spellhearts/';
		function add<T:Column<Spellheart>>(c:T):T {
			columns.push(c);
			return c;
		}
		function hidden<T:Column<Spellheart>>(c:T):T {
			c.show = false;
			columns.push(c);
			return c;
		}
		//
		function ql(getter:Spellheart->String):Spellheart->WikiLink {
			return (q) -> getter(q);
		}
		function qlx(getter:Spellheart->Array<String>):Spellheart->Array<WikiLink> {
			return (q) -> getter(q).map(s -> (s:WikiLink));
		}
		inline function qv<T>(getter:Spellheart->T) return getter;
		//
		var rarity = new LinkColumn("R", ql(w -> w.rarity));
		rarity.fullName = "Rarity";
		rarity.addValueAbbr("Common", "C", ["rarity", "common"]);
		rarity.addValueAbbr("Uncommon", "U", ["rarity", "uncommon"]);
		rarity.addValueAbbr("Rare", "R", ["rarity", "rare"]);
		columns.push(rarity);
		//
		var name = add(new LinkColumn("Name", ql(q -> q.name)));
		//
		var suffix = add(new LinkColumn("Suffix", ql(q -> q.suffix)));
		suffix.show = false;
		//
		var level = add(new NumberColumn("Level", qv(q -> q.level)));
		//
		var price = add(new NumberColumn("Price", qv(q -> q.price)));
		price.fullName = "Price (gp)";
		
		// Effects! (oh no)
		var effectPairs = [{
			name: "Armor",
			titleGetter: (q:Spellheart)->q.armor,
			effectGetter: (q:Spellheart)->q.armorEffect,
		}, {
			name: "Weapon",
			titleGetter: (q:Spellheart)->q.weapon,
			effectGetter: (q:Spellheart)->q.weaponEffect,
		}];
		for (pairInd => pair in effectPairs) {
			var term = pair.name;
			var titleGetter = pair.titleGetter;
			var effectGetter = pair.effectGetter;
			var isArmor = pairInd == 0;
			inline function e(s:Spellheart) return effectGetter(s);
			function el(getter:SpellheartEffect->String):Spellheart->WikiLink {
				return (q) -> getter(effectGetter(q));
			}
			function elx(getter:SpellheartEffect->Array<String>):Spellheart->Array<WikiLink> {
				return (q) -> (getter(effectGetter(q)) ?? []).map(s -> (s:WikiLink));
			}
			var effect = add(new SpellheartEffectColumn(pair.name, el(e -> e?.short), qv(q -> titleGetter(q))));
			effect.fullName = term;
			effect.canFilter = false;
			//
			var effectKind = hidden(new LinkColumn('$term: Type', el(e -> e?.kind)));
			//var passive = hidden(new LinkColumn('$term: Passive', el(e -> e?.passiveEffect)));
			//var oneOff = hidden(new LinkColumn('$term: One-off', el(e -> e?.oneOffEffect)));
			if (isArmor) {
				var resist = hidden(new MultiLinkColumn('$term: Resist', elx(e -> e?.passiveResistance)));
				var tempResist = hidden(new MultiLinkColumn('$term: Temp Resist', elx(e -> e?.tempResistance)));
				//var minuteResist = hidden(new MultiLinkColumn('$term: Minute Resist', elx(e -> e?.minuteResistance)));
			} else {
				var tempDamage = hidden(new LinkColumn('$term: Temp Damage', el(e -> e?.tempDamageType)));
				//var critEffect = hidden(new LinkColumn('$term: Crit Effect', el(e -> e?.critEffect)));
				//var tempRune = hidden(new LinkColumn('$term: Temp Rune', el(e -> e?.tempRune)));
			}
		}
		
		{ // Cantrips!
			inline function ct(q:Spellheart):Cantrip {
				return Heartfinder.cantrips[q.cantrip];
			}
			function ctv<T>(getter:Cantrip->T):Spellheart->T {
				return q -> getter(ct(q));
			}
			function ctlx(getter:Cantrip->Array<String>):Spellheart->Array<WikiLink> {
				return q -> getter(ct(q)).map(s -> (s:WikiLink));
			}
			var ctName = add(new LinkColumn("Cantrip", ql(q -> q.cantrip)));
			//
			var ctRange = add(new NumberColumn("R#", qv(q -> ct(q).range)));
			ctRange.fullName = "Range";
			ctRange.hideWhen = n -> n == 0;
			//
			var ctActions = add(new MultiLinkColumn("#", ctlx(ct -> ct.actions)));
			ctActions.fullName = "Cantrip: Actions";
			//
			var ctAreaType = add(new MultiLinkColumn("A?", ctlx(ct -> ct.areaTypes)));
			ctAreaType.fullName = "Cantrip: Area Type";
			ctAreaType.addValueAbbr("Emanation", "Em");
			//
			var ctAreaSize = add(new MultiLinkColumn("A#", ctlx(ct -> ct.areaSizes)));
			ctAreaSize.fullName = "Cantrip: Area Size";
			//
			var ctDamageType = add(new MultiLinkColumn("Damage", ctlx(ct -> ct.damageTypes)));
			ctDamageType.fullName = "Cantrip: Damage Types";
			ctDamageType.addValueAbbr("Bludgeoning", "B");
			ctDamageType.addValueAbbr("Piercing", "P");
			ctDamageType.addValueAbbr("Slashing", "S");
			//
			var ctSave = add(new MultiLinkColumn("Save", ctlx(ct -> ct.saves)));
			ctSave.fullName = "Cantrip: Saving Throw";
			ctSave.addValueAbbr("Fortitude", "Fort");
			//
			var ctTraditions = add(new MultiLinkColumn("Tr", ctlx(ct -> ct.traditions)));
			ctTraditions.fullName = "Cantrip: Traditions";
			ctTraditions.show = false;
		} // end Cantrips
		//
		var spells = add(new MultiLinkColumn("Spells", qlx(q -> q.spells)));
		//
		var publication = hidden(new LinkColumn("Publication", ql(q -> q.publication)));
		var isAP = hidden(new LinkColumn("Is from an AP", ql(q -> "" + q.publicationIsAP)));
		//
		super.initColumns();
	}
}