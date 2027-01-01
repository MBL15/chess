import { readFileSync, writeFileSync } from 'node:fs'
import { LuauState } from 'luau-web'

const read = p => readFileSync(p, 'utf8')
const vm = await LuauState.createAsync()
const modules = ['Rules','Pieces','Session','Hub','Plaza','Art']
const scripts = Object.fromEntries([...modules,'Client','Server'].map(name => {
  const src = read('src/'+name+'.luau')
  vm.loadstring(src,name,true)
  return [name,src]
}))
const [board] = await vm.loadstring('local Rules = (function()\n'+scripts.Rules+'\nend)()\nlocal Session = (function()\n'+scripts.Session+'\nend)()\n'+read('test.luau'),'tests',true)()
vm.destroy()
console.log('Luau compiled, movement tests passed')

let n = 0
function item(type,name,props='',children='') {
  return `<Item class="${type}" referent="RBX${++n}"><Properties><string name="Name">${name}</string>${props}</Properties>${children}</Item>\n`
}
function script(type,name) {
  return item(type,name,`<ProtectedString name="Source"><![CDATA[${scripts[name]}]]></ProtectedString>`)
}
function point(x,y,z) {
  return `<X>${x}</X><Y>${y}</Y><Z>${z}</Z>`
}
function frame(x,y,z,c=1,s=0) {
  return `<CoordinateFrame name="CFrame">${point(x,y,z)}<R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>${c}</R11><R12>${s}</R12><R20>0</R20><R21>${-s}</R21><R22>${c}</R22></CoordinateFrame>`
}
function part(name,x,y,z,w,h,d,color) {
  return item('Part',name,frame(x,y,z)+`<Vector3 name="size">${point(w,h,d)}</Vector3><Color3uint8 name="Color3uint8">${0xff000000+color}</Color3uint8><bool name="Anchored">true</bool><token name="TopSurface">0</token><token name="BottomSurface">0</token>`)
}
let parts = ''
for (const [i,c] of [...board].entries()) {
  if(c==='_') continue
  const x = (i%7-3)*6, z = (3-Math.floor(i/7))*6
  parts += part(String(i+1),x,-0.5,z,5.98,1,5.98,i%2?0x236e54:0xf6f2d6)
  parts += part('Base',x,-1.7,z,5.94,1.4,5.94,0x242a28)
  parts += part('Trim',x,-1.1,z,5.94,.18,5.94,0x92724c)
  if(c==='#'){
    parts += part('Wall',x,1.5,z,5.6,3,5.6,0x272c2a)
    parts += part('Cap',x,3,z,5.8,.4,5.8,0x48514a)
    parts += part('Keystone',x,3.35,z,4.7,.32,4.7,0x343936)
  }
}
const camera = item('Camera','Camera',frame(0,48,36,.6,.8))
const world = item('Workspace','Workspace','<bool name="StreamingEnabled">false</bool>',camera+item('Folder','Board','',parts))
const server = item('ServerScriptService','ServerScriptService','',script('Script','Server'))
const shared = item('ReplicatedStorage','ReplicatedStorage','',modules.map(name=>script('ModuleScript',name)).join(''))
const client = item('StarterPlayer','StarterPlayer','',item('StarterPlayerScripts','StarterPlayerScripts','',script('LocalScript','Client')))
if (!process.argv.includes('--test')) {
  writeFileSync('PawnOdyssey-Clockwork.rbxlx','<roblox version="4"><External>null</External><External>nil</External>'+world+server+shared+client+'</roblox>')
}

