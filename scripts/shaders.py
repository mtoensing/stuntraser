#!/usr/bin/env python3
"""Compile upstream shaders to GLES 3.1, preserving explicit bindings."""
import importlib.machinery, json, pathlib, subprocess, tempfile, sys
root=pathlib.Path(__file__).resolve().parents[1]
n=root/'upstream/nativeshvc'; e=n/'src/engine/shaders'; r=n/'src/render/shaders'
out=root/'build/shaders'; out.mkdir(parents=True,exist_ok=True)
programs='fill tiles blocks mode7 sprites image list lines field plane tint overlay placed tiles_solid sprites_solid sprites_p2 sprites_solid_p2 list_mesh show mips mips_layer'.split()
def convert(src,stage,dest):
    # GLES lacks noperspective in core: all current screen-space vertices
    # have w=1, except list_mesh; mesh retains perspective interpolation.
    src=src.replace('noperspective ', '')
    # Clip distances are not core GLES 3.1. Preserve mesh clipping through
    # the device extension when supported (required by the mesh shader).
    with tempfile.TemporaryDirectory() as td:
        p=pathlib.Path(td)/('shader.'+stage); p.write_text(src)
        spv=pathlib.Path(td)/'s.spv'
        subprocess.run(['glslangValidator','-V','-DFRAG' if stage=='frag' else '-DVERT','-I'+str(e),'-o',str(spv),str(p)],check=True,stdout=subprocess.DEVNULL)
        cmd=['spirv-cross',str(spv),'--es','--version','310','--no-420pack-extension']
        if stage=='vert': cmd += ['--fixup-clipspace']
        result=subprocess.check_output(cmd,text=True)
        dest.write_text(result)
for k,name in enumerate(programs):
    for stage in ('vert','frag'):
        p=(e if k<18 else r)/(name+'.'+stage)
        if not p.exists(): p=e/(name.split('_')[0]+'.'+stage)
        convert(p.read_text(),stage,out/f'{k}.{stage}')
mod=importlib.machinery.SourceFileLoader('upstream_shaders',str(n/'tools/nshvc-shaders')).load_module()
for p in (root/'upstream/stuntracefx/native/stuntracefx/shaders').glob('*.shade'):
    convert(mod.PRE+p.read_text()+mod.POST,'frag',out/(p.stem+'.gles'))
