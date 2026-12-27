package csv.modes;

import js.lib.Set;
import js.lib.RegExp;
import csv.CSVConfig;
using StringTools;

class GMMartysSpellTierList {
	static inline var dir = "mode/marty-spells";
	static inline var yeah = "✔";
	static function ready(csvText:String, foundryArray:Array<FoundrySpellInfo>) {
		var foundryMap = new Map();
		for (spell in foundryArray) foundryMap[spell.name.toLowerCase()] = spell;
		
		var nameEn = "Название (en)";
		var nameRu = "Название (ru)";
		var aonColumn = "Ссылка на описание";
		var ytColumn = "Ссылка с таймкодом";
		
		// parse and clean up the extra columns:
		var raw = CSVParser.parse(csvText, null);
		raw.trimRight();
		for (step in 0 ... 3) raw.removeColumn("");
		
		// store names for the Foundry macro:
		var names = [];
		raw.modEach(nameEn, (name) -> {
			name = name.trim();
			name = name.replaceAll("’", "'"); // >:c
			names.push(name);
			return name;
		});
		(cast window).spellsForFoundry = names;
		//Console.log(names);
		
		// tradition columns:
		for (tradition in ["Arcane", "Divine", "Occult", "Primal"]) raw.removeColumn(tradition);
		
		// cleanup:
		var ruAt = raw[0].indexOf("Название (ru)");
		raw.map("Название (ru)", (row, val) -> {
			if (val == "") val = raw[row][ruAt - 1];
			return val;
		});
		raw.map("Cantrip", (_, val) -> val == "TRUE" ? yeah : "");
		raw.map("Серебряная пуля?", (_, val) -> val == "TRUE" ? yeah : "");
		
		// add Foundry data:
		var columnConfigs = [];
		function insertColumn(at:Int, name:String,
			getter:FoundrySpellInfo->String,
			?cfg:CSVColumnConfig->Void, gatherKnownValues = false
		) {
			var nameCol = raw[0].indexOf("Название (en)");
			var knownValues = gatherKnownValues ? new Set() : null;
			raw.insertColumn(at, name, row -> {
				var name = raw[row][nameCol];
				var fs = foundryMap[name];
				var val = getter(fs);
				if (gatherKnownValues) knownValues.add(val);
				return val;
			});
			if (cfg != null) {
				var cc:CSVColumnConfig = { name: name };
				if (gatherKnownValues) cc.knownValues = knownValues;
				cfg(cc);
				columnConfigs.push(cc);
			}
		}
		inline function addColumn(name:String, getter, ?cfg, gatherKnownValues = false) {
			insertColumn(raw.columns, name, getter, cfg, gatherKnownValues);
		}
		inline function abbr(long:String, short:String, ?classNames:Array<String>, ?title:String) {
			return osh(long, short, classNames, title);
		}
		insertColumn(0, "Rarity", fs -> {
			return (fs?.rarity ?? "").capitalize();
		}, cc -> {
			cc.short = "R";
			cc.abbreviations = [
				abbr("Common", "C", ["rarity", "common"]),
				abbr("Uncommon", "U", ["rarity", "uncommon"]),
				abbr("Rare", "R", ["rarity", "rare"]),
				abbr("Unique", "R", ["rarity", "unique"]),
			];
		});
		addColumn("Traits", fs -> (fs?.traits ?? []).join(","), cc -> {
			cc.kind = CKFlags;
		});
		addColumn("Range", fs -> {
			var r = fs?.range;
			if (r == null || r == "") return "";
			static var rxExtras = new RegExp("[;(].+", "g");
			r = r.replaceAll(rxExtras, "");
			static var rxFeet = new RegExp("\\s*feet", "g");
			r = r.replaceAll(rxFeet, "");
			if (r == "touch" || r == "Touch") return "1";
			return r;
		}, cc -> {
			cc.short = "SR";
			cc.kind = CKInt;
			cc.hideWhenValueIs = [0];
		});
		addColumn("Cast", fs -> {
			var t = fs?.time;
			if (t == null) return t;
			if (t == "reaction") return "Reaction";
			return t;
		}, cc -> {
			cc.short = "Cast";
			var ag = ["action-glyph"];
			cc.abbreviations = [
				abbr("1 or 2", "1-2", ag),
				abbr("2 or 3", "2-3", ag),
				abbr("1 to 3", "1-3", ag),
				abbr("2 to 2 rounds", "2+", ag),
				abbr("Reaction", "r", ag),
				abbr("1 minute", "1m"),
				abbr("5 minutes", "5m"),
				abbr("10 minutes", "10m"),
				abbr("30 minutes", "30m"),
				abbr("1 hour", "1h"),
			];
			for (i in 1 ... 4) cc.abbreviations.push(abbr('$i', '$i', ag));
		});
		addColumn("Area Type", fs -> fs?.area?.type ?? "", cc -> {
			cc.short = "Area";
			cc.abbreviations = [
				{ long: "emanation", short: "em" },
			];
		});
		addColumn("Area", fs -> {
			var val = fs?.area?.value;
			return val != null && val != 0 ? "" + val : "";
		}, cc -> {
			cc.short = "A#";
			cc.kind = CKInt;
			cc.hideWhenValueIs = [0];
		});
		raw.map("Традиции", (_, snip) -> {
			var arr = snip.split(",").map(s -> s.trim().capitalize());
			arr.sort((a, b) -> (a < b ? -1 : 1));
			return arr.join(",");
		});
		addColumn("Duration", fs -> {
			var d = fs?.duration;
			d = (d ?? "").capitalize();
			return switch (d) {
				case "1 minute or until used (see text)": "1 minute or until expended";
				case "10 Minutes": "10 minutes";
				case "See below": "Varies";
				case "See text": "Varies";
				case "Until the next time you make your daily preparations"
					|"Until you next make your daily preparations": "Until your next daily preparations";
				default: d;
			};
		}, cc -> {
			cc.short = "Dur";
			cc.abbreviations = [
				abbr("Until your next daily preparations", "›day"),
				abbr("Until the target's next daily preparations", "›tDay"),
				abbr("Varies", "~"),
				abbr("Unlimited", "∞"),
				abbr("Until full tribute is paid", "›tribute"),
				abbr("Until the end of your turn", "›et"),
				abbr("Until the end of your next turn", "›ent"),
				abbr("Until the start of your next turn", "›snt"),
				abbr("Until the end of the target's next turn", "›tent"),
			];
			var knownValues = cc.knownValues;
			for (long in knownValues) {
				var s = long;
				s = s.replaceAll("Up to ", "≤");
				s = s.replaceAll(" or more", "+");
				s = s.replaceAll(" (see text)", "*");
				s = s.replaceAll(" (see below)", "*");
				s = s.replaceAll("or until expended", "/e");
				s = s.replaceAll(jr(~/sustained up to /gi), "s≤");
				//
				s = s.replaceAll(jr(~/([\d+]+)\s+rounds?/g), (_, d) -> d + "r");
				s = s.replaceAll(jr(~/(\d+)\s+minutes?/g), (_, d) -> d + "m");
				s = s.replaceAll(jr(~/(\d+)\s+hours?/g), (_, d) -> d + "h");
				//
				s = s.replaceAll(jr(~/(\d+)\s+days?/g), (_, d) -> d + "D");
				s = s.replaceAll(jr(~/(\d+)\s+weeks?/g), (_, d) -> d + "W");
				s = s.replaceAll(jr(~/(\d+)\s+months?/g), (_, d) -> d + "M");
				s = s.replaceAll(jr(~/(\d+)\s+years?/g), (_, d) -> d + "Y");
				//
				s = s.replaceAll(jr(~/\s+or\s+/g), "/");
				if (s != long) cc.abbreviations.push(abbr(long, s));
			}
			#if 0 // troubleshoot abbreviations
			for (abbr in cc.abbreviations) {
				knownValues.delete(abbr.long);
			}
			Console.log(knownValues);
			Console.log(cc.abbreviations);
			#end
		}, true);
		addColumn("Sustained", fs -> fs?.sustained ? yeah : "", cc -> {
			cc.short = "Sus";
		});
		//
		var tc = raw[0].indexOf(ytColumn);
		raw.addColumn("Есть в видео", row -> {
			return raw[row][tc] != "" ? yeah : "";
		});
		columnConfigs.push({
			name: "Есть в видео",
			show: false,
		});
		//
		columnConfigs.push({
			name: "Ранг",
			short: "r#",
			kind: CKInt,
		});
		columnConfigs.push({
			name: "Традиции",
			kind: CKFlags,
			abbreviations: [
				abbr("Arcane", "A", ["tradition", "arcane"]),
				abbr("Divine", "D", ["tradition", "divine"]),
				abbr("Primal", "P", ["tradition", "primal"]),
				abbr("Occult", "O", ["tradition", "occult"]),
			],
			sep: "",
		});
		columnConfigs.push({
			name: "Серебряная пуля?",
			short: "🌠"
		});
		columnConfigs.push({
			name: "Оценка",
			short: "📝",
			abbreviations: [
				abbr("Норм/Ситуативно", "🟡", ["no-underline"]),
				abbr("🖕", "🔴", ["no-underline"]),
				abbr("👍", "🟢", ["no-underline"]),
				abbr("ВАУ!", "⭐", ["no-underline"]),
				abbr("Темная лошадка", "🐎", ["no-underline"]),
			]
		});
		columnConfigs.push({
			name: "Название (en)",
			short: "Name/AoN",
			urlColumn: aonColumn,
		});
		columnConfigs.push({
			name: "Название (ru)",
			short: "Название/YT",
			urlColumn: ytColumn
		});
		columnConfigs.push({ name: aonColumn, skip: true });
		columnConfigs.push({ name: ytColumn, skip: true });
		columnConfigs.push({
			name: "Cantrip",
			short: "CT",
		});
		var config:CSVConfig = {
			storageKey: "gmmarty-spell-tierlist",
			columns: columnConfigs,
		};
		//Console.log(raw, config);
		CSVViewer.parseCSV(raw, config);
		CSVViewer.status = "Loaded the " + (isFallback ? "fallback" : "Google Sheet") + " table!";
	}
	static function csvReady(csvText:String) {
		window.fetch('$dir/foundry.json').then((r) -> {
			r.json().then((json) -> {
				ready(csvText, json);
			});
		});
	}
	static var isFallback = false;
	public static function init() {
		//
		var style = document.createLinkElement();
		style.rel = "stylesheet";
		style.href = '$dir/style.css';
		document.head.append(style);
		//
		var isLocalHost = document.location.hostname == "localhost";
		var googleURL = "https://docs.google.com/spreadsheets/d/1G8S1yZkrriC9HfoMY--Th8w4noXEAgMBQn2JSsWsFnQ/gviz/tq?tqx=out:csv";
		var localURL = '$dir/debug.csv';
		function fetchLocal() {
			window.fetch(localURL).then(r -> {
				r.text().then((str) -> {
					isFallback = true;
					csvReady(str);
				}).catchError(e -> {
					CSVViewer.status = "Failed to decode the CSV!";
				});
			}).catchError(e -> {
				CSVViewer.status = "Failed to fetch the CSV!";
			});
		}
		//
		if (isLocalHost) {
			CSVViewer.status = "Fetching the local CSV...";
			fetchLocal();
		} else {
			CSVViewer.status = "Fetching the Google Sheet CSV...";
			window.fetch(googleURL).then(r -> {
				r.text().then((str) -> {
					csvReady(str);
				}).catchError(e -> {
					CSVViewer.status = "Failed to decode the Google Sheet, fetching fallback...";
					fetchLocal();
				});
			}).catchError(e -> {
				CSVViewer.status = "Failed to fetch the Google Sheet, fetching fallback...";
				fetchLocal();
			});
		}
		//
	}
}
private typedef FoundrySpellInfo = {
	name:String,
	rarity:String,
	traits:Array<String>,
	duration:String,
	sustained:Bool,
	area:{
		type:String,
		value:Int
	},
	time:String,
	range:String,
};