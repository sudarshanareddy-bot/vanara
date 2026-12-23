// Mesh2Motion clips are meshopt-compressed, which Godot cannot read. Unpacks a folder of .glb files:
//   npm i @gltf-transform/core @gltf-transform/extensions meshoptimizer; node tools/unpack_meshopt.mjs <src> <dst>
// Run it before tools/build_moves.gd.
import {NodeIO} from '@gltf-transform/core';import {ALL_EXTENSIONS} from '@gltf-transform/extensions';import {MeshoptDecoder} from 'meshoptimizer';import fs from 'fs';
await MeshoptDecoder.ready;const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder});
const [,,src,dst]=process.argv;fs.mkdirSync(dst,{recursive:true});
for(const f of fs.readdirSync(src).filter(f=>f.endsWith('.glb'))){const d=await io.read(src+'/'+f);for(const e of d.getRoot().listExtensionsUsed())e.dispose();await io.write(dst+'/'+f,d)}
