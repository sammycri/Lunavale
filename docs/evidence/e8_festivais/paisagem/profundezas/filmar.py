"""Encode the unedited 20 Hz walkthroughs and release the disposable RGB dump."""
from pathlib import Path
import argparse,subprocess,tempfile
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('folder',type=Path)
    ap.add_argument('--clear',action='store_true')
    args=ap.parse_args()
    root=args.folder.resolve()
    if args.clear and (not root.is_relative_to(Path(tempfile.gettempdir()).resolve()) or not (root/'godot.log').is_file()):
        raise ValueError('refusing to clear a non-disposable folder')
    for path in sorted(root.glob('*.rgb')):
        if path.is_symlink() or path.resolve().parent!=root:raise ValueError(path)
        count,rest=divmod(path.stat().st_size,960*540*3)
        if count==0 or rest:raise ValueError('incomplete frames: '+str(path))
        out=path.with_suffix('.mp4')
        subprocess.run(['ffmpeg','-loglevel','error','-n','-f','rawvideo','-pix_fmt','rgb24','-s','960x540','-r','20',
                        '-i',str(path),'-an','-c:v','libx264','-threads','2','-pix_fmt','yuv420p','-crf','21',
                        '-preset','fast','-movflags','+faststart',str(out)],check=True)
        n=subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=nb_frames',
                                  '-of','default=nk=1:nw=1',str(out)]).strip()
        if int(n)!=count:raise ValueError('lost frames')
        print(path.stem,count,out.stat().st_size)
        if args.clear:path.unlink()
if __name__=='__main__':main()

