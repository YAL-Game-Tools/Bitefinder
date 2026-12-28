package csv.modes;

import js.html.Element;
import js.lib.Set;
import js.lib.RegExp;
import csv.CSVConfig;
using StringTools;

class GMMartysSpellTierList {
	static var ru = true;
	//
	static inline var dir = "mode/marty-spells";
	static inline var yeah = "✔";
	static function ready(csvText:String, foundryArray:Array<FoundrySpellInfo>) {
		var foundryMap = new Map();
		for (spell in foundryArray) foundryMap[spell.name.toLowerCase()] = spell;
		
		// parse and clean up the extra columns:
		var raw = CSVParser.parse(csvText, null);
		raw.trimRight();
		for (step in 0 ... 3) raw.removeColumn("");
		
		// localize...
		function csvColumn(ruName:String, enName:String) {
			if (!ru) {
				raw.renameColumn(ruName, enName);
				return enName;
			} else return ruName;
		}
		var coName = csvColumn("Название (en)", "Name");
		var coNameRu = csvColumn("Название (ru)", "Name (ru)");
		var aonColumn = "Ссылка на описание";
		var tcColumn = "Ссылка с таймкодом";
		var coRank = csvColumn("Ранг", "Rank");
		var coTraditions = csvColumn("Традиции", "Traditions");
		var coRating = csvColumn("Оценка", "Rating");
		var coSilverBullet = csvColumn("Серебряная пуля?", "Silver Bullet?");
		
		// store names for the Foundry macro:
		var names = [];
		raw.modEach(coName, (name) -> {
			name = name.trim();
			name = name.replaceAll("’", "'"); // >:c
			names.push(name);
			return name;
		});
		(cast window).spellsForFoundry = names;
		//Console.log(names);
		
		// strip tradition columns (we have flags):
		for (tradition in ["Arcane", "Divine", "Occult", "Primal"]) raw.removeColumn(tradition);
		
		// combine cantrips into Rank:
		raw.modEachWith(coRank, "Cantrip", (rank, ct) -> {
			return ct == "TRUE" ? "0" : rank;
		});
		raw.modEach("Cantrip", (val, _) -> val == "TRUE" ? yeah : "");
		
		// cleanup:
		var ruAt = raw.getColumnIndex(coNameRu);
		raw.modEach(coNameRu, (val, row) -> {
			if (val == "") val = raw[row][ruAt - 1];
			return val;
		});
		raw.modEach(coSilverBullet, (val, _) -> val == "TRUE" ? yeah : "");
		
		var columnConfigs = [];
		// add Foundry data:
		function insertColumn(at:Int, name:String,
			getter:FoundrySpellInfo->String,
			?cfg:CSVColumnConfig->Void, gatherKnownValues = false
		) {
			var nameCol = raw.getColumnIndex(coName);
			var knownValues = gatherKnownValues ? new Set() : null;
			raw.insertColumn(at, name, row -> {
				var name = raw[row][nameCol];
				var fs = foundryMap[name.toLowerCase()];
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
		insertColumn(0, ru ? "Редкость" : "Rarity", fs -> {
			return (fs?.rarity ?? "").capitalize();
		}, cc -> {
			cc.short = ru ? "Р" : "R";
			cc.abbreviations = [
				abbr("Common", "C", ["rarity", "common"]),
				abbr("Uncommon", "U", ["rarity", "uncommon"]),
				abbr("Rare", "R", ["rarity", "rare"]),
				abbr("Unique", "U", ["rarity", "unique"]),
			];
		});
		addColumn(ru ? "Признаки" : "Traits", fs -> (fs?.traits ?? []).join(","), cc -> {
			cc.kind = CKFlags;
			cc.show = false;
		});
		addColumn(ru ? "Дальность (фт)" : "Range (ft)", fs -> {
			var r = fs?.range;
			if (r == null || r == "") return "";
			static var rxExtras = new RegExp("[;(].+", "g");
			r = r.replaceAll(rxExtras, "");
			static var rxFeet = new RegExp("\\s*feet", "g");
			r = r.replaceAll(rxFeet, "");
			if (r == "touch" || r == "Touch") return "1";
			return r;
		}, cc -> {
			cc.short = "🏹";
			cc.kind = CKInt;
			cc.hideWhenValueIs = [0];
		});
		addColumn(ru ? "Сотв." : "Cast", fs -> {
			var t = fs?.time;
			if (t == null) return t;
			if (t == "reaction") return "Reaction";
			return t;
		}, cc -> {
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
		//
		addColumn(ru ? "Тип Области" : "Area Type", fs -> fs?.area?.type ?? "", cc -> {
			cc.short = ru ? "Обл." : "Area";
			cc.abbreviations = [
				{ long: "emanation", short: "em" },
			];
		});
		addColumn(ru ? "Размер Области" : "Area Size", fs -> {
			var val = fs?.area?.value;
			return val != null && val != 0 ? "" + val : "";
		}, cc -> {
			cc.short = ru ? "Разм." : "Size";
			cc.kind = CKInt;
			cc.hideWhenValueIs = [0];
		});
		//
		raw.modEach(coTraditions, (snip) -> {
			var arr = snip.split(",").map(s -> s.trim().capitalize());
			arr.sort((a, b) -> (a < b ? -1 : 1));
			return arr.join(",");
		});
		addColumn(ru ? "Длительность" : "Duration", fs -> {
			if (fs == null) return "";
			var d = fs.duration;
			if (fs.sustained) {
				if (d != null && d != "") {
					if (!jr(~/sustained/i).test(d)) {
						d = "Sustained up to " + d;
					}
				} else d = "Sustained";
			} else d = (d ?? "").capitalize();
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
			if (ru) cc.short = "Длит.";
			var till = "…";
			var sustained = "S";
			cc.abbreviations = [
				abbr("Varies", "~"),
				abbr("Unlimited", "∞"),
				abbr("Sustained", sustained),
				abbr("Until your next daily preparations", till + "day"),
				abbr("Until the target's next daily preparations", till + "tDay"),
				abbr("Until full tribute is paid", till + "tribute"),
				abbr("Until the end of your turn", till + "et"),
				abbr("Until the end of your next turn", till + "ent"),
				abbr("Until the start of your next turn", till + "snt"),
				abbr("Until the end of the target's next turn", till + "tent"),
			];
			var knownValues = cc.knownValues;
			for (long in knownValues) {
				var s = long;
				s = s.replaceAll("Up to ", "≤");
				s = s.replaceAll(" or more", "+");
				s = s.replaceAll(" (see text)", "*");
				s = s.replaceAll(" (see below)", "*");
				s = s.replaceAll("or until expended", "/e");
				s = s.replaceAll(jr(~/sustained up to /gi), sustained + "≤");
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
		//
		#if 0 // unnecessary?
		var tc = raw[0].indexOf(tcColumn);
		raw.addColumn("Есть в видео", row -> {
			return raw[row][tc] != "" ? yeah : "";
		});
		columnConfigs.push({
			name: "Есть в видео",
			show: false,
		});
		#end
		//
		columnConfigs.push({
			name: coRank,
			kind: CKInt,
			hideWhenValueIs: [0],
		});
		columnConfigs.push({
			name: "Cantrip",
			short: "CT",
			show: false,
		});
		columnConfigs.push({
			name: coTraditions,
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
			name: coSilverBullet,
			short: "🌠"
		});
		//
		var ratings = [
			"🖕",
			"Норм/Ситуативно",
			"👍",
			"ВАУ!",
			"Темная лошадка",
		];
		if (!ru) {
			var enRatings = [
				ratings[0],
				"OK/Situational",
				ratings[2],
				"WOW!",
				"Dark horse",
			];
			var mappings = new Map();
			for (i => ruRating in ratings) {
				mappings[ruRating] = enRatings[i];
			}
			raw.modEach(coRating, val -> {
				return mappings[val] ?? val;
			});
			ratings = enRatings;
		}
		columnConfigs.push({
			name: coRating,
			short: "📝",
			sortOrder: ratings,
			abbreviations: [
				abbr(ratings[0], "🔴", ["no-underline"]),
				abbr(ratings[1], "🟡", ["no-underline"]),
				abbr(ratings[2], "🟢", ["no-underline"]),
				abbr(ratings[3], "⭐", ["no-underline"]),
				abbr(ratings[4], "🐎", ["no-underline"]),
			]
		});
		//
		columnConfigs.push({
			name: coName,
			short: "Name/Nethys",
			kind: CKText,
			urlColumn: aonColumn,
		});
		columnConfigs.push({
			name: coNameRu,
			short: "Название/Timestamp",
			kind: CKText,
			urlColumn: tcColumn
		});
		columnConfigs.push({ name: aonColumn, skip: true });
		columnConfigs.push({ name: tcColumn, skip: true });
		var config:CSVConfig = {
			storageKey: "gmmarty-spell-tierlist-" + (ru ? "ru" : "en"),
			shareParams: ru ? [] : ["en"],
			defaultFilters: [
				{
					"$type": ru ? "Ранг" : "Rank",
					"$enable": true,
					"op": "IN",
					"value": "",
					"alt": ""
				},
				{
					"$type": ru ? "Традиции" : "Traditions",
					"$enable": true,
					"mode": "any",
					"values": []
				},
				{
					"$type": "📝",
					"$enable": true,
					"mode": "any",
					"values": []
				}
			],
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
	static function printInfo() {
		var baseURL = document.location.origin + document.location.pathname + "?m=" + CSVViewer.mode;
		function e(tagName, html) {
			var r = document.createElement(tagName);
			r.innerHTML = html;
			return r;
		}
		inline function p(html) return e("p", html);
		function details(summary) {
			var r = document.createDetailsElement();
			r.append(e("summary", summary));
			return r;
		}
		function addLI(ul:Element, html) ul.append(e("li", html));
		var orig = "https://docs.google.com/spreadsheets/d/1G8S1yZkrriC9HfoMY--Th8w4noXEAgMBQn2JSsWsFnQ/edit?usp=sharing";
		var blocks = [
			p('<b>Language</b>: <a href="$baseURL&en">English</a> · <a href="$baseURL">Russian</a>'),
			p(ru
				? 'Это расширенная версия <a href="$orig">таблички Cratone</a>!'
				: 'This is an expanded version of <a href="$orig">Cratone\'s sheet</a>!'
			),
		];
		//
		var notes = details(ru ? "Примечания" : "Notes");
		var ul = document.createUListElement();
		addLI(ul, '<a href="https://www.youtube.com/watch?v=LmFa0EV8V9Q&t=443s">'
			+ (ru
				? 'Боевые Формы и то, почему они в Темных Лошадках'
				: 'Battle Forms and why they\'re Dark Horses'
			)
		+ '</a>');
		addLI(ul, ru
			? 'Заклинания с дальностью "касание" имеют дальность "1", чтобы их было легче фильтровать.'
			: 'Touch-range spells have range "1" so that they\'re easier to filter.'
		);
		addLI(ul, ru
			? 'Cantrip-ы помечены как ранг 0, чтобы их было легче отделять от заклинаний'
			: 'Cantrips are marked as rank 0 so that they\'re easier to filter.'
		);
		notes.append(ul);
		blocks.push(notes);
		//
		var statusDiv = document.getElementById("status");
		(cast statusDiv.after:js.lib.Function).apply(statusDiv, blocks);
	}
	public static function init() {
		var params = CSVViewer.searchParams;
		ru = !params.has("en");
		//
		printInfo();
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
		if (isLocalHost || params.has("ng")) {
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