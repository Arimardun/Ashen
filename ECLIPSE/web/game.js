import * as THREE from 'https://cdn.jsdelivr.net/npm/three@0.170.0/build/three.module.js';
import { GLTFLoader } from 'https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/loaders/GLTFLoader.js';
import { clone as cloneSkeleton } from 'https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/utils/SkeletonUtils.js';

const root=document.querySelector('#game');
const loader=new GLTFLoader();
const mixers=[];
const scene=new THREE.Scene();
scene.background=new THREE.Color(0x080a12);
scene.fog=new THREE.FogExp2(0x090a12,.027);
const camera=new THREE.PerspectiveCamera(58,innerWidth/innerHeight,.1,120);
camera.position.set(0,5,10);
const renderer=new THREE.WebGLRenderer({antialias:true,powerPreference:'high-performance'});
renderer.setPixelRatio(Math.min(devicePixelRatio,1.6));
renderer.setSize(innerWidth,innerHeight);
renderer.shadowMap.enabled=true;
renderer.shadowMap.type=THREE.PCFSoftShadowMap;
renderer.outputColorSpace=THREE.SRGBColorSpace;
renderer.toneMapping=THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure=1.12;
root.insertBefore(renderer.domElement,root.firstChild);

scene.add(new THREE.HemisphereLight(0x9aa5c2,0x171018,1.15));
const moon=new THREE.DirectionalLight(0x9ca8d0,2.1);
moon.position.set(-8,14,7);moon.castShadow=true;
moon.shadow.mapSize.set(1024,1024);moon.shadow.camera.left=-24;moon.shadow.camera.right=24;moon.shadow.camera.top=24;moon.shadow.camera.bottom=-24;
scene.add(moon);
const redLight=new THREE.PointLight(0x8b102c,38,17,2);redLight.position.set(0,3,-12);scene.add(redLight);
const blueLight=new THREE.PointLight(0x263d77,22,20,2);blueLight.position.set(8,4,1);scene.add(blueLight);

const mat=(color,rough=.8,metal=0,emissive=0x000000)=>new THREE.MeshStandardMaterial({color,roughness:rough,metalness:metal,emissive});
const stone=mat(0x292a32,.95),edge=mat(0x41404a,.9),dark=mat(0x11131b,.75),gold=mat(0x9b7136,.34,.82),steel=mat(0x9ca9b7,.22,.9),red=mat(0x690d27,.25,.35,0x36000b);
function box(parent,w,h,d,x,y,z,material,cast=true){const m=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),material);m.position.set(x,y,z);m.castShadow=cast;m.receiveShadow=true;parent.add(m);return m}
function cylinder(parent,rt,rb,h,x,y,z,material,seg=8){const m=new THREE.Mesh(new THREE.CylinderGeometry(rt,rb,h,seg),material);m.position.set(x,y,z);m.castShadow=true;m.receiveShadow=true;parent.add(m);return m}

// Ruined sanctuary floor and broken perimeter.
box(scene,44,1,44,0,-.55,0,stone,false);
for(let i=0;i<22;i++){const a=i/22*Math.PI*2;const x=Math.cos(a)*19,z=Math.sin(a)*19;
 const p=box(scene,1.5+Math.random()*1.2,5+Math.random()*3,1.5,x,2,z,stone);p.rotation.y=a*.3;
 if(i%2===0)box(scene,2.1,0.35,2.1,x,5.3,z,edge);
}
for(let i=0;i<34;i++){const x=(Math.random()-.5)*34,z=(Math.random()-.5)*34;if(Math.abs(x)<3&&z>3)continue;const r=.25+Math.random()*.65;const rock=new THREE.Mesh(new THREE.DodecahedronGeometry(r,0),i%3?stone:edge);rock.position.set(x,-.08,z);rock.rotation.set(Math.random(),Math.random(),Math.random());rock.castShadow=true;scene.add(rock)}
// Pillars and altar.
for(const [x,z] of [[-11,-8],[-11,8],[11,-8],[11,8],[-6,-15],[6,-15]]){cylinder(scene,.85,1.05,6,x,2.5,z,edge,6);cylinder(scene,1.15,1.15,.4,x,5.45,z,gold,6)}
box(scene,3,1.1,3,0,.05,-12,edge);
const crystal=new THREE.Mesh(new THREE.OctahedronGeometry(1.05,0),red);crystal.position.set(0,2.1,-12);crystal.scale.y=1.55;crystal.castShadow=true;scene.add(crystal);
const crystalRing=new THREE.Mesh(new THREE.TorusGeometry(1.45,.035,8,48),gold);crystalRing.position.set(0,1.4,-12);crystalRing.rotation.x=Math.PI/2;scene.add(crystalRing);

// Hero: royal plate silhouette, cape, helmet and proportionate longsword.
const hero=new THREE.Group();scene.add(hero);hero.position.set(0,0,7);
const armor=mat(0x303b4c,.32,.78),armorDark=mat(0x18212e,.45,.72),cloth=mat(0x24131d,.95),skin=mat(0x9a7865,.75);
const torso=new THREE.Mesh(new THREE.CapsuleGeometry(.48,.72,5,9),armor);torso.position.y=1.35;torso.castShadow=true;hero.add(torso);
const chest=box(hero,.72,.62,.2,0,1.47,-.38,edge);chest.rotation.x=-.08;
for(const s of [-1,1]){const shoulder=new THREE.Mesh(new THREE.SphereGeometry(.34,10,8),armor);shoulder.position.set(s*.59,1.77,0);shoulder.scale.set(1,.72,1);shoulder.castShadow=true;hero.add(shoulder);
 const arm=cylinder(hero,.16,.2,.72,s*.65,1.25,0,armorDark,8);arm.rotation.z=s*.12;
 const leg=cylinder(hero,.19,.24,.78,s*.23,.48,0,armorDark,8);leg.rotation.z=s*.04;
 box(hero,.27,.2,.43,s*.23,.13,-.04,steel);
 const knee=new THREE.Mesh(new THREE.SphereGeometry(.22,8,6),gold);knee.position.set(s*.23,.58,-.08);hero.add(knee)}
const helmet=new THREE.Mesh(new THREE.SphereGeometry(.34,12,9),armor);helmet.position.y=2.08;helmet.scale.set(.9,1.05,.92);helmet.castShadow=true;hero.add(helmet);
box(hero,.46,.1,.14,0,2.03,-.29,gold);
const visor=box(hero,.42,.075,.06,0,2.08,-.57,mat(0x090d15,.3,.4,0x4a0d20));
const crest=cylinder(hero,.055,.13,.5,0,2.48,0,gold,5);crest.rotation.x=.15;
const cape=box(hero,.78,1.25,.1,0,1.1,.34,cloth);cape.rotation.x=-.08;
let sword=new THREE.Group();sword.position.set(.7,1.05,-.05);hero.add(sword);
const importedHeroRoot=new THREE.Group();hero.add(importedHeroRoot);
const blade=box(sword,.105,1.12,.07,0,.66,0,steel);blade.rotation.z=-.04;
const fuller=box(sword,.018,.84,.075,0,.69,-.041,mat(0x3b4859,.3,.8));
box(sword,.43,.085,.13,0,.14,0,gold);
const grip=cylinder(sword,.07,.07,.32,0,-.08,0,cloth,8);grip.rotation.z=Math.PI/2;
const pommel=new THREE.Mesh(new THREE.SphereGeometry(.1,8,6),gold);pommel.position.y=-.27;sword.add(pommel);

// Wraiths.
const enemies=[];
function spawnWraith(x,z){const g=new THREE.Group();g.position.set(x,0,z);scene.add(g);
 const ghostMat=mat(0x17131f,.55,.2,0x180414),body=new THREE.Mesh(new THREE.CapsuleGeometry(.43,.8,5,8),ghostMat);body.position.y=1.05;g.add(body);
 const hood=new THREE.Mesh(new THREE.ConeGeometry(.48,.7,7),ghostMat);hood.position.y=1.85;g.add(hood);
 const eyes=box(g,.38,.065,.04,0,1.75,-.36,mat(0xa20b27,.25,.1,0xa90020));
 const shroud=box(g,.78,.72,.18,0,.42,.04,cloth);shroud.rotation.x=-.13;
 const aura=new THREE.PointLight(0x6d0b2a,1.8,4);aura.position.y=1.4;g.add(aura);
 enemies.push({g,hp:100,cd:Math.random(),alive:true,phase:Math.random()*6});
}
spawnWraith(-7,-3);spawnWraith(7,-5);spawnWraith(0,-17);

// Replace the greybox hero with the CC0 Gothic plate knight and the placeholder blade
// with a physically based longsword. The original meshes remain as a safe fallback.
loader.load('./assets/characters/royal_knight.glb',gltf=>{
  hero.children.forEach(child=>{if(child!==sword&&child!==importedHeroRoot)child.visible=false});
  const model=gltf.scene;
  model.scale.setScalar(1);
  model.rotation.y=Math.PI;
  importedHeroRoot.add(model);
},undefined,error=>console.warn('Royal knight asset unavailable; using fallback hero.',error));
loader.load('./assets/weapons/realistic_longsword.glb',gltf=>{
  sword.clear();
  const weapon=gltf.scene;
  weapon.scale.setScalar(.78);
  weapon.position.set(0,.18,0);
  sword.add(weapon);
},undefined,error=>console.warn('Longsword asset unavailable; using fallback weapon.',error));

// Replace the wraith placeholders with rigged, animated dark inquisitors.
loader.load('./assets/characters/hooded_inquisitor.glb',gltf=>{
  for(const e of enemies){
    e.g.children.forEach(child=>{if(child.type!=='PointLight')child.visible=false});
    const model=cloneSkeleton(gltf.scene);
    model.scale.setScalar(1);
    model.rotation.y=Math.PI;
    e.g.add(model);
    const mixer=new THREE.AnimationMixer(model);
    const idle=gltf.animations.find(a=>a.name.toLowerCase().includes('idle'));
    const attack=gltf.animations.find(a=>/neck|slash|attack/i.test(a.name));
    if(idle)mixer.clipAction(idle).play();
    e.mixer=mixer;e.attackClip=attack;e.idleClip=idle;
    mixers.push(mixer);
  }
},undefined,error=>console.warn('Inquisitor asset unavailable; using fallback wraiths.',error));

// Dress the sanctuary with scanned-style medieval props and warm practical lights.
loader.load('./assets/props/wall_torch.glb',gltf=>{
  for(const [x,z,yaw] of [[-16.8,-8,Math.PI/2],[16.8,-8,-Math.PI/2],[-16.8,8,Math.PI/2],[16.8,8,-Math.PI/2]]){
    const prop=gltf.scene.clone(true);
    prop.position.set(x,2,z);prop.rotation.y=yaw;scene.add(prop);
    const light=new THREE.PointLight(0x9a3e1d,5,8,2);
    light.position.set(x,3,z);scene.add(light);
  }
},undefined,error=>console.warn('Torch prop unavailable.',error));
loader.load('./assets/props/stone_fireplace.glb',gltf=>{
  const prop=gltf.scene.clone(true);
  prop.position.set(-12.5,0,-14);prop.scale.setScalar(.85);scene.add(prop);
},undefined,error=>console.warn('Fireplace prop unavailable.',error));
loader.load('./assets/environment/modular_fort_01/fort.gltf',gltf=>{
  const fort=gltf.scene;
  fort.scale.setScalar(.5);
  fort.position.set(0,-.1,-32);
  fort.rotation.y=Math.PI;
  fort.traverse(object=>{if(object.isMesh){object.castShadow=true;object.receiveShadow=true}});
  scene.add(fort);
},undefined,error=>console.warn('Poly Haven fort unavailable; using procedural ruins.',error));

const state={health:100,attackCD:0,magicCD:0,moveX:0,moveY:0,attackFlash:0,dead:false};
const healthFill=document.querySelector('#healthFill'),healthText=document.querySelector('#healthText'),message=document.querySelector('#message'),cooldown=document.querySelector('#cooldown');
let msgTimer=0;
function say(t){message.textContent=t;msgTimer=2.4}
function damageHero(n){if(state.dead)return;state.health=Math.max(0,state.health-n);healthFill.style.width=state.health+'%';healthText.textContent=state.health;if(state.health<=0){state.dead=true;say('THE CROWN FALLS — THE REALM CLAIMS YOU')}else say('THE WRAITHS FEED ON YOUR LIGHT')}
function strike(){if(state.dead||state.attackCD>0)return;state.attackCD=.62;state.attackFlash=.34;say('ROYAL LONGSWORD — EXECUTE');
 sword.rotation.x=-1.35;setTimeout(()=>{sword.rotation.x=0},170);
 for(const e of enemies){if(!e.alive)continue;const d=e.g.position.clone().sub(hero.position);if(d.length()<3.5&&d.normalize().dot(new THREE.Vector3(0,0,-1).applyQuaternion(hero.quaternion))>.05){hurtEnemy(e,42)}}
}
function hurtEnemy(e,n){e.hp-=n;e.g.scale.setScalar(1.08);setTimeout(()=>{if(e.alive)e.g.scale.setScalar(1)},100);if(e.hp<=0){e.alive=false;say('A WRAITH RETURNS TO THE VOID');const start=performance.now();const fade=()=>{const p=Math.min(1,(performance.now()-start)/480);e.g.scale.setScalar(1-p);if(p<1)requestAnimationFrame(fade);else scene.remove(e.g)};fade()}}
function castMagic(){if(state.dead)return;if(state.magicCD>0){say('VOID MAGIC IS STILL REFORMING');return}state.magicCD=18;say('VOID PULSE — THE VEIL BREAKS');
 const orb=new THREE.Mesh(new THREE.SphereGeometry(.6,16,12),new THREE.MeshBasicMaterial({color:0x8c123b,transparent:true,opacity:.65,wireframe:true}));orb.position.copy(hero.position).add(new THREE.Vector3(0,1,0));scene.add(orb);
 const start=performance.now();function pulse(){const p=Math.min(1,(performance.now()-start)/650);orb.scale.setScalar(1+p*10);orb.material.opacity=.65*(1-p);if(p<1)requestAnimationFrame(pulse);else scene.remove(orb)}pulse();
 for(const e of enemies){if(e.alive&&e.g.position.distanceTo(hero.position)<7.5)hurtEnemy(e,100)}
}
function interact(){if(hero.position.distanceTo(new THREE.Vector3(0,0,-12))<5)say('THE ALTAR KNOWS THE LAST ROYAL BLOOD');else say('THE SANCTUARY OFFERS NO ANSWER')}

const keys={};addEventListener('keydown',e=>{keys[e.key.toLowerCase()]=true;if(e.key===' '){e.preventDefault();strike()}if(e.key.toLowerCase()==='q')castMagic();if(e.key.toLowerCase()==='e')interact()});addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);
document.querySelector('#attack').addEventListener('pointerdown',e=>{e.preventDefault();strike()});
document.querySelector('#magic').addEventListener('pointerdown',e=>{e.preventDefault();castMagic()});
document.querySelector('#interact').addEventListener('pointerdown',e=>{e.preventDefault();interact()});
// Virtual joystick supports touch and mouse.
const joy=document.querySelector('#joystick'),stick=document.querySelector('#stick');let joyId=null;
function joyMove(e){const r=joy.getBoundingClientRect(),cx=r.left+r.width/2,cy=r.top+r.height/2;let dx=e.clientX-cx,dy=e.clientY-cy;const max=39,len=Math.hypot(dx,dy);if(len>max){dx=dx/len*max;dy=dy/len*max}stick.style.transform=`translate(${dx}px,${dy}px)`;state.moveX=dx/max;state.moveY=dy/max}
joy.addEventListener('pointerdown',e=>{joyId=e.pointerId;joy.setPointerCapture(joyId);joyMove(e)});
joy.addEventListener('pointermove',e=>{if(e.pointerId===joyId)joyMove(e)});
function joyEnd(e){if(e.pointerId!==joyId)return;joyId=null;stick.style.transform='';state.moveX=state.moveY=0}
joy.addEventListener('pointerup',joyEnd);joy.addEventListener('pointercancel',joyEnd);

const clock=new THREE.Clock();let elapsed=0;
function resize(){camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();renderer.setSize(innerWidth,innerHeight);renderer.setPixelRatio(Math.min(devicePixelRatio,1.6))}
addEventListener('resize',resize);
function animate(){requestAnimationFrame(animate);const dt=Math.min(clock.getDelta(),.04);elapsed+=dt;
 state.attackCD=Math.max(0,state.attackCD-dt);state.magicCD=Math.max(0,state.magicCD-dt);state.attackFlash=Math.max(0,state.attackFlash-dt);
 const kx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),ky=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0);
 let mx=state.moveX+kx,my=state.moveY+ky;const len=Math.hypot(mx,my);if(len>1){mx/=len;my/=len}
 const moving=Math.hypot(mx,my)>.12;
 if(moving&&!state.dead){const forward=new THREE.Vector3(mx,0,my);hero.position.addScaledVector(forward,dt*4.25);hero.position.x=THREE.MathUtils.clamp(hero.position.x,-17,17);hero.position.z=THREE.MathUtils.clamp(hero.position.z,-17,17);hero.rotation.y=Math.atan2(-forward.x,-forward.z)}
 // restrained breathing / movement bob
 torso.position.y=1.35+(moving?Math.sin(elapsed*12)*.035:Math.sin(elapsed*2)*.012);
 cape.rotation.x=-.08+Math.sin(elapsed*4)*.035;
 crystal.rotation.y+=dt*.55;crystal.position.y=2.1+Math.sin(elapsed*1.8)*.13;crystalRing.rotation.z+=dt*.18;redLight.intensity=35+Math.sin(elapsed*2)*5;
 for(const e of enemies){if(!e.alive)continue;e.phase+=dt;const d=hero.position.clone().sub(e.g.position);const dist=d.length();if(dist>1.65){d.normalize();e.g.position.addScaledVector(d,dt*1.55);e.g.rotation.y=Math.atan2(-d.x,-d.z)}else if(e.cd<=0){e.cd=1.65;if(e.mixer&&e.attackClip){e.mixer.stopAllAction();e.mixer.clipAction(e.attackClip).reset().play()}damageHero(8)}else e.cd-=dt;e.g.position.y=Math.sin(e.phase*2)*.035}
 const target=new THREE.Vector3(hero.position.x,hero.position.y+2.5,hero.position.z+6.6);camera.position.lerp(target,1-Math.pow(.001,dt));camera.lookAt(hero.position.x,1.25,hero.position.z-2.2);
 cooldown.textContent=state.magicCD>0?'VOID REFORMS · '+Math.ceil(state.magicCD)+'s':'VOID READY';
 if(msgTimer>0)msgTimer-=dt;else if(!state.dead&&enemies.some(e=>e.alive))message.textContent='THE WRAITHS HUNT THE LAST HEIR';
 for(const mixer of mixers)mixer.update(dt);
 importedHeroRoot.position.y=moving?Math.sin(elapsed*10)*.025:Math.sin(elapsed*1.8)*.008;
 renderer.render(scene,camera)}
animate();
setTimeout(()=>document.querySelector('#loading').classList.add('hide'),900);
