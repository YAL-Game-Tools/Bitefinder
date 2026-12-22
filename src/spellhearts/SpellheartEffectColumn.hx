package spellhearts;

import js.html.TableCellElement;
import columns.LinkColumn;

class SpellheartEffectColumn extends LinkColumn<Spellheart> {
	public var titleGetter:Spellheart->String;
	public function new(name, shortGetter, titleGetter) {
		super(name, shortGetter);
		this.titleGetter = titleGetter;
	}
	override function buildValue(td:TableCellElement, q:Spellheart) {
		static var defaultLink:WikiLink = null;
		defaultLink ??= "unknown";
		var link = getter(q) ?? defaultLink;
		var title = titleGetter(q);
		link.title = title;
		var a = link.toElement();
		td.append(a);
	}
}