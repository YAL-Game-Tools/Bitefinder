/* do
window.martySpells = <pasted value>
*/
let spells = window.martySpellsCached;
if (spells == null) {
  console.log("Getting spells!");
  let packs = game.packs.filter(p => {
    if (p.metadata.type != "Item") return false;
    let name = p.metadata.name;
    if (name.startsWith("AC-")) return false;
    if (name.startsWith("specific-familiars-")) return false;
    if (name.startsWith("kingmaker")) return false;
    if (name.startsWith("bestiary-")) return false;
    if (name.startsWith("adventure")) return false;
    return true;
  });
  spells = [];
  for (let pack of packs) {
    console.log(pack.metadata.name + "...");
    let items = await pack.getDocuments({});
    for (let item of items) {
      if (item.type == "spell") spells.push(item);
    }
  }
  window.martySpellsCached = spells;
}
let want = new Set(window.martySpells.map(s => s.toLowerCase()));
let out = [];
for (let spell of spells) {
  let { name, rarity, system } = spell;
  name = name.replace("’", "'"); // >:c
  if (!want.has(name.toLowerCase())) continue;
  out.push({
    name,
    rarity,
    traits: system.traits.value,
    duration: system.duration.value,
    sustained: system.duration.sustained,
    area: system.area,
    time: system.time.value,
    range: system.range?.value,
  });
}
out.sort((a, b) => a.name < b.name ? -1 : 1);
console.log(window.martySpellsOut = out);