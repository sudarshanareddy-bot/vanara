// Puts the leaf cut-outs back into the light plant models. Poly Haven ships
// transparency as a separate map, which the light copies had lost, so every
// leaf showed the dark card behind it.
//   npm i @gltf-transform/core @gltf-transform/extensions sharp
//   node tools/restore_leaf_alpha.mjs slice/assets/env/lite
// Afterwards delete the *_diff_1k.png files beside the models and re-import.
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import sharp from 'sharp';

const dir = process.argv[2];
// file: [Poly Haven asset, map name, material holding the leaves]
const JOBS = {
  island_tree: ['island_tree_02', 'leaves_alpha', 'island_tree_02_leaves'],
  jacaranda: ['jacaranda_tree', 'leaves_alpha', 'jacaranda_tree_leaves'],
  pachira_aquatica_01: ['pachira_aquatica_01', 'leaves_alpha', 'pachira_aquatica_01_leaves'],
};
for (const n of ['fern_02', 'calathea_orbifolia_01', 'anthurium_botany_01', 'shrub_03', 'shrub_04', 'shrub_sorrel_01'])
  JOBS[n] = [n, 'Alpha', n];

const get = async (url) => {
  const r = await fetch(url, { headers: { 'User-Agent': 'game-asset-fetch/1.0' } });
  if (!r.ok) throw new Error(`${r.status} ${url}`);
  return r;
};
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS);
for (const [file, [asset, map, matName]] of Object.entries(JOBS)) {
  const doc = await io.read(`${dir}/${file}.glb`);
  const mat = doc.getRoot().listMaterials().find((m) => m.getName() === matName);
  const tex = mat.getBaseColorTexture();
  const [w, h] = tex.getSize();
  const files = await (await get(`https://api.polyhaven.com/files/${asset}`)).json();
  const alpha = await sharp(Buffer.from(await (await get(files[map]['1k'].png.url)).arrayBuffer()))
    .resize(w, h).toColourspace('b-w').extractChannel(0).raw({ depth: 'uchar' }).toBuffer();
  const rgb = await sharp(tex.getImage()).removeAlpha().raw().toBuffer();
  const png = await sharp(rgb, { raw: { width: w, height: h, channels: 3 } })
    .joinChannel(alpha, { raw: { width: w, height: h, channels: 1 } }).png().toBuffer();
  tex.setImage(png).setMimeType('image/png');
  mat.setAlphaMode('MASK').setAlphaCutoff(0.4).setDoubleSided(true);
  await io.write(`${dir}/${file}.glb`, doc);
  const clear = alpha.filter((v) => v < 100).length / alpha.length;
  console.log(file, `${w}x${h}`, `${Math.round(clear * 100)}% see-through`);
}
