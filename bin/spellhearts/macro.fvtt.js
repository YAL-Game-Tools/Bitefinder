let items = window.yalSpellheartItems;
if (!items) {
  let packs = game.packs.filter(p => {
    if (p.metadata.type != "Item") return false;
    let name = p.metadata.name;
    if (name.startsWith("AC-")) return false;
    if (name.startsWith("specific-familiars-")) return false;
    if (name.startsWith("kingmaker")) return false;
    if (name.startsWith("bestiary-")) return false;
    if (name.startsWith("adventure")) return false;
    if (name == "spells-srd") return false;
    return true;
  });
  //
  let ignoreTypes = {};
  for (let t of ["campaignFeature", "condition"]) ignoreTypes[t] = true;
  //
  console.log("Getting items...");
  items = [];
  for (let pack of packs) {
    console.log(`${pack.metadata.name}...`);
    let packItems = await pack.getDocuments({ type__ne: "action" });
    for (let item of packItems) {
      if (ignoreTypes[item.type]) continue;
      if (!item.traits || !item.traits.has("spellheart")) continue;
      items.push(item);
    }
  }
  console.log("Done!", items);
  window.yalSpellheartItems = items;
}
let outItems = [];
//
const coinTypes = "csgp".split("").map((prefix, index) => {
  return {
    key: prefix + "p",
    mult: Math.pow(10, index),
  };
});
//
function mt1(str, rx) {
  let mt = rx.exec(str);
  return mt ? mt[1] : null;
}
function makeEffectRx(term, global) {
  return new RegExp(
    "<li>"
    + "(?:<p>)?"
    + "(?:<strong>)?"
    + term
    + "(?:</strong>)?"
    + "\\s*(.+?)"
    + "</(?:li|p)>"
  , global ? "gi" : "i");
}
const rxWeapon = makeEffectRx("Weapon");
const rxRangedWeapon = makeEffectRx("Ranged Weapon"); // for Beastmaster's Sigil specifically
const rxArmor = makeEffectRx("Armor");
const rxEffect = new RegExp(
  "Effect"
  + "(?:</strong>)?"
  + "(.+?)"
  + "</(?:li|p)>"
, "gi");
//
console.log("Processing...");
const {keys, values} = Object;
const outSpells = {};
const cachedSpells = {};
function parseDistance(dist) {
  if (!dist) return 0;
  dist = dist.replace(/ feet$/, "");
  if (dist == "" || dist == "touch") return 0;
  return parseInt(dist);
}
function addKnown(obj, key) {
  if (key) obj[key] = true;
}
//
async function getSpell(uuid) {
  let c = cachedSpells[uuid];
  if (c) return c.isSpell ? c : null;
  const spell = await fromUuid(uuid);
  if (!spell || spell.type != "spell") {
    cachedSpells[uuid] = {
      isSpell: false,
    };
    return null;
  }
  //
  const {name} = spell;
  let inf = {
    isSpell: true,
    isCantrip: spell.traits.has("cantrip"),
    name
  };
  cachedSpells[uuid] = inf;
  if (!inf.isCantrip) return inf;
  //
  let range = -1;
  let damageTypes = {};
  let saves = {};
  let actions = {};
  let areaTypes = {};
  let areaSizes = {};
  //
  let systems = [spell.system];
  for (let overlay of values(spell.system.overlays ?? {})) {
    let system = overlay.system;
    if (system) systems.push(system);
  }
  //
  for (let system of systems) {
    range = Math.max(range, parseDistance(system.range?.value));
    if (system.damage) for (let damage of values(system.damage)) {
      let dt = damage.type;
      if (dt && dt != "untyped") addKnown(damageTypes, dt);
    }
    addKnown(saves, system.defense?.save?.statistic ?? system.defense?.passive?.statistic);
    addKnown(actions, system.time?.value);
    addKnown(areaTypes, system.area?.type);
    addKnown(areaSizes, system.area?.value);
  }
  //
  outSpells[name] = {
    range,
    traditions: [...spell.traditions],
    damageTypes: keys(damageTypes),
    saves: keys(saves),
    actions: keys(actions),
    areaTypes: keys(areaTypes),
    areaSizes: keys(areaSizes),
  }
  return inf;
}
//
for (let item of items) {
  let {name, system, level, rarity} = item;
  //
  let priceObj = item.price.value;
  let price = 0;
  for (let coinType of coinTypes) {
    price += (priceObj[coinType.key] ?? 0) * coinType.mult;
  }
  price *= 0.01;
  //
  let desc = system.description.value;
  let cantrip = null;
  let spells = [];
  for (let emt of desc.matchAll(rxEffect)) {
    for (let mt of emt[1].matchAll(/@UUID\[(.+?)\]/g)) {
      let inf = await getSpell(mt[1]);
      if (!inf) continue;
      if (inf.isCantrip) {
        cantrip = inf.name;
      } else spells.push(inf.name);
    }
  }
  //
  outItems.push({
    name,
    level,
    rarity,
    traits: [...item.traits].filter(t => t != "spellheart"),
    price,
    cantrip,
    spells,
    weapon: mt1(desc, rxWeapon) ?? mt1(desc, rxRangedWeapon),
    armor: mt1(desc, rxArmor),
    publication: system.publication?.title,
  });
}
//
console.log("Cantrips", window.yalCantrips = outSpells);
console.log("Spellhearts", window.yalSpellhearts = outItems);