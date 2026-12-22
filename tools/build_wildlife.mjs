// Builds the wildlife models from the Mesh2Motion library (CC0).
// Merges one rigged model with the animation clips the game uses into a
// single GLB, and unpacks the compressed clips so Godot can read them.
//
//   git clone --depth 1 https://github.com/Mesh2Motion/mesh2motion-app
//   npm i @gltf-transform/core @gltf-transform/extensions @gltf-transform/functions meshoptimizer
//   node tools/build_wildlife.mjs <mesh2motion-app>/static/assets slice/assets/wildlife
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { dedup, prune, unpartition } from '@gltf-transform/functions';
import { MeshoptDecoder } from 'meshoptimizer';

const [src, out] = process.argv.slice(2);
const JOBS = {
  dhole: { rig: 'fox', model: 'base', clips: ['idle', 'idle-alert', 'walk', 'run', 'sit', 'scratch-ear', 'sneak', 'howl'] },
  eagle: { rig: 'bird', model: 'eagle', clips: ['idle', 'hop', 'glide', 'flap', 'take-off', 'land'] },
};

await MeshoptDecoder.ready;
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({ 'meshopt.decoder': MeshoptDecoder });

for (const [name, job] of Object.entries(JOBS)) {
  const doc = await io.read(`${src}/${job.rig}/variations/${job.model}.glb`);
  const buffer = doc.getRoot().listBuffers()[0];
  const bones = new Map(doc.getRoot().listNodes().map((n) => [n.getName(), n]));
  for (const clip of job.clips) {
    const from = await io.read(`${src}/${job.rig}/animations/${clip}.glb`);
    const anim = doc.createAnimation(clip);
    for (const ch of from.getRoot().listAnimations()[0].listChannels()) {
      const bone = bones.get(ch.getTargetNode().getName());
      if (!bone) throw new Error(`${name}/${clip}: no bone ${ch.getTargetNode().getName()}`);
      const s = ch.getSampler();
      const path = ch.getTargetPath();
      const isHips = bone.getName() === 'hips';
      // Keep the model's own bone lengths: only the hips may move.
      if (path === 'scale' || (path === 'translation' && !isHips)) continue;
      const copy = (a) => doc.createAccessor().setType(a.getType()).setBuffer(buffer)
        .setArray(Float32Array.from({ length: a.getCount() * a.getElementSize() }, (_, i) =>
          a.getElement(Math.floor(i / a.getElementSize()), [])[i % a.getElementSize()]));
      const output = copy(s.getOutput());
      if (path === 'translation') {
        // re-base the hips from the clip's skeleton onto this model's
        const rest = ch.getTargetNode().getTranslation();
        const mine = bone.getTranslation();
        const k = Math.hypot(...mine) / Math.hypot(...rest);
        for (let i = 0; i < output.getCount(); i++)
          output.setElement(i, output.getElement(i, []).map((v, a) => mine[a] + (v - rest[a]) * k));
      }
      const sampler = doc.createAnimationSampler().setInterpolation(s.getInterpolation())
        .setInput(copy(s.getInput())).setOutput(output);
      anim.addSampler(sampler).addChannel(doc.createAnimationChannel()
        .setTargetNode(bone).setTargetPath(path).setSampler(sampler));
    }
    console.log(name, clip, 'channels', anim.listChannels().length);
  }
  // UV2 = resting position from above, so the shader can paint fur, feathers
  // and markings that stay glued to the body while it moves.
  for (const mesh of doc.getRoot().listMeshes()) for (const prim of mesh.listPrimitives()) {
    const pos = prim.getAttribute('POSITION');
    const uv = new Float32Array(pos.getCount() * 2);
    for (let i = 0; i < pos.getCount(); i++) {
      const [x, , z] = pos.getElement(i, []);
      uv.set([x, z], i * 2);
    }
    prim.setAttribute('TEXCOORD_1', doc.createAccessor().setType('VEC2').setArray(uv).setBuffer(buffer));
  }
  await doc.transform(dedup(), prune({ keepLeaves: true, keepAttributes: true }), unpartition());
  await io.write(`${out}/${name}.glb`, doc);
}
