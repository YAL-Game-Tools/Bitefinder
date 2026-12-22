import WikiLink;
import js.lib.RegExp;
import js.lib.Set;
import haxe.DynamicAccess;
import spellhearts.*;
using StringTools;

class Heartfinder {
	public static var table:SpellheartTable;
	public static var cantrips:DynamicAccess<Cantrip>;
	static function loadAON(source:String, ?found:Array<WikiLink>) {
		for (line in source.replace("\r", "").split("\n")) {
			line = line.trim();
			if (line == "") continue;
			if (line.startsWith("#")) continue;
			if (line.startsWith("-")) line = line.substring(1).ltrim();
			for (link in WikiLink.parse(line)) {
				var name = link.name;
				WikiLinkImpl.commonLinks[name] = link.url;
				if (found != null) found.push(link);
			}
		}
	}
	public static function main() {
		loadAON((cast window).aonSpells);
		var aonShArray = [];
		var aonShSource:String = (cast window).aonSpellhearts;
		aonShSource = aonShSource.replace("Judgement", "Judgment");
		loadAON(aonShSource, aonShArray);
		WikiLinkImpl.checkCommon = true;
		//
		var hearts:Array<Spellheart> = (cast window).dataItems;
		hearts = hearts.filter(h -> !h.name.contains("Wyrm Claw")); // premaster!
		//
		cantrips = (cast window).dataCantrips;
		for (ct in cantrips) {
			for (i => save in ct.saves) {
				if (save == "ac") ct.saves[i] = "AC";
			}
		}
		//
		var patches:DynamicAccess<{ weapon: SpellheartEffect, armor: SpellheartEffect }> = (cast window).dataPatch;
		// case sensitivity my beloved
		var aonShMapLQ = new Map();
		for (link in aonShArray) {
			aonShMapLQ[link.name.toLowerCase()] = link.url;
		}
		var rxSuffix = new RegExp("^(.+?)\\s+" + "\\(" + "(.+?)" + "\\)\\s*$");
		for (heart in hearts) {
			if (WikiLinkImpl.commonLinks.exists(heart.name)) continue;
			var nameLQ = heart.name.toLowerCase();
			var url = aonShMapLQ[nameLQ];
			if (url != null) {
				WikiLinkImpl.commonLinks[heart.name] = url;
			} else {
				var mt = rxSuffix.exec(nameLQ);
				if (mt != null) {
					var otherName = mt[2] + " " + mt[1];
					url = aonShMapLQ[otherName];
					if (url != null) {
						WikiLinkImpl.commonLinks[heart.name] = url;
					}
				}
			}
		}
		//
		hearts = hearts.map(raw -> {
			var s = new Spellheart();
			s.assignRaw(raw);
			//
			for (i => spell in s.spells) {
				if (spell == "Spiritual Weapon") s.spells[i] = "Spiritual Armament";
			}
			//
			var mt = rxSuffix.exec(s.name);
			s.suffix = mt != null ? mt[2] : "None";
			var name = mt != null ? mt[1] : s.name;
			//
			var patch = patches[name];
			if (patch != null) {
				s.weaponEffect = patch.weapon;
				s.armorEffect = patch.armor;
			}
			return s;
		});
		hearts.sort((a, b) -> {
			var d = a.level - b.level;
			if (d != 0) return d;
			d = a.price - b.price;
			if (d != 0) return d;
			return a.name < b.name ? -1 : 1;
		});
		(cast window).yalSpellhearts = hearts;
		//
		var allSpells = new Set();
		for (heart in hearts) {
			allSpells.add(heart.cantrip);
			for (spell in heart.spells) allSpells.add(spell);
		}
		(cast window).allSpells = allSpells;
		//
		table = new SpellheartTable(
			document.querySelectorAuto("#table"),
			hearts,
			document.querySelectorAuto("#filters"),
			document.querySelectorAuto("#match-count"),
			document.querySelectorAuto("#reset-order"),
		);
	}
}