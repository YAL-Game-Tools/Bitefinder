package spellhearts;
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
		
		// Cantrips!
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
		//
		var spells = add(new MultiLinkColumn("Spells", qlx(q -> q.spells)));
		//
		super.initColumns();
	}
}