package csv.modes;

class TestMode {
	static function ready(csvText:String) {
		// https://docs.google.com/spreadsheets/d/1HeNvfR6OIzDswoThEsNHJhRso4kngc6PFR3PYymOHgU/edit?gid=0#gid=0
		var config:CSVConfig = {
			startCell: "Adventure (Links to Store)",
			columns: [
				{ name: "Adventure (Links to Store)", short: "Adventure" },
				{ name: "Level Span", short: "Level", kind: CKRange },
				{ name: "Foundry Support", short: "Fv" },
				{ name: "Remaster Compatible", short: "Re" },
			]
		};
		CSVViewer.parseText(csvText, config);
	}
	public static function init() {
		window.fetch("adventures.csv").then((r) -> {
			r.text().then(ready);
		});
	}
}