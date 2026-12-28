package columns;

class LinkColumn<T:table.TableValue> extends LinkColumnBase<T> {
	public var getter:T->WikiLink;
	public var sortOrder:Map<String, Int> = new Map();
	public function new(name, getter) {
		super(name);
		this.getter = getter;
		canSort = true;
	}
	override function compare(a:T, b:T, asc):Int {
		var av = getter(a)?.name ?? "";
		var bv = getter(b)?.name ?? "";
		if (av == bv) return 0;
		var ai = sortOrder[av] ?? -1;
		var bi = sortOrder[bv] ?? -1;
		if (ai != bi) return ai - bi;
		return (av < bv ? -1 : 1);
	}
	override function ready(items:Array<T>) {
		for (item in items) {
			var link = getter(item);
			if (link != null) {
				addKnownValue(link);
			} else hasEmptyValues = true;
		}
		super.ready(items);
	}
	override function getLinks(item:T):Array<WikiLink> {
		var link = getter(item);
		return link != null ? [link] : [];
	}
}