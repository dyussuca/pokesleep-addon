// Template driver for nitoyon/pokesleep-tool
// Place this inside your cloned pokesleep-tool/ directory (or drivers/ subfolder, adjusting import paths),
// then bundle and run:
//   npx esbuild driver_example.ts --bundle --platform=node --format=cjs --outfile=driver_example.cjs
//   node driver_example.cjs

import { createStrengthParameter } from "./src/util/StrengthParameter";
import PokemonIv from "./src/util/PokemonIv";
import PokemonStrength from "./src/util/PokemonStrength";
import SubSkillList from "./src/util/SubSkillList";
import SubSkill from "./src/util/SubSkill";
import Nature from "./src/util/Nature";
import { NoTap } from "./src/util/Energy";

// ---- 1. Individual Pokémon (confirm every field against screenshot) ----
const iv = new PokemonIv({
  pokemonName: "Lucario",        // English ID from src/i18n/ja/pokemons.json
  level: 50,
  skillLevel: 6,
  ingredient: "AAA",             // Lv1 / Lv30 / Lv60 slot layout
  nature: new Nature("Gentle"),  // English ID from src/i18n/ja/data.json
  ribbon: 0,                     // 0..4
  subSkills: new SubSkillList({
    lv10: new SubSkill("Skill Trigger M"),
    lv25: new SubSkill("Helping Speed M"),
    lv50: new SubSkill("Skill Trigger S"),
    lv70: new SubSkill("Ingredient Finder S"),
    lv80: new SubSkill("Inventory Up S"),
  }),
});

// ---- 2. Operational premises (match user's 評価規定_共通前提.md) ----
type Scen = { label: string; p: Parameters<typeof createStrengthParameter>[0] };
const base = {
  tapFrequencyAwake: 120,
  tapFrequencyAsleep: NoTap,
  helpBonusCount: 0,
};

const scens: Scen[] = [
  { label: "A げんき81以上固定・キャンチケなし", p: { ...base, isEnergyAlwaysFull: true } },
  { label: "B げんきオール0回/日", p: { ...base, e4eCount: 0 } },
  { label: "C げんきオール3回/日", p: { ...base, e4eCount: 3 } },
  { label: "D げんきオール6回/日", p: { ...base, e4eCount: 6 } },
  { label: "E A+キャンチケ", p: { ...base, isEnergyAlwaysFull: true, isGoodCampTicketSet: true } },
];

console.log("label | baseFreq(s) | helps/day | skill/day | skillVal/day | ing/day | carry | energy/day");
for (const s of scens) {
  const param = createStrengthParameter(s.p);
  const r = new PokemonStrength(iv, param).calculate();
  const ing = r.ingredients.reduce((a, c) => a + c.count, 0);
  const ingDetail = r.ingredients.map((i) => `${i.name}:${i.count.toFixed(1)}`).join(" ");
  console.log(
    `${s.label} | ${r.baseFreq.toFixed(0)} | ${r.total.all.toFixed(2)} | ${r.skillCount.toFixed(2)} | ` +
      `${r.skillValue.toFixed(0)} | ${ing.toFixed(1)} (${ingDetail}) | ${r.carryLimit} | ${r.totalStrength.toFixed(0)}`,
  );
}
