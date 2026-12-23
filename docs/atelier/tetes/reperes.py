from chemins import *
import sys,numpy as np,json
import mediapipe as mp
from mediapipe.tasks import python as P
from mediapipe.tasks.python import vision as V
from PIL import Image
o=V.FaceLandmarkerOptions(base_options=P.BaseOptions(model_asset_path=os.environ['MODELE_REPERES']),output_facial_transformation_matrixes=True,output_face_blendshapes=True,num_faces=1,min_face_detection_confidence=.2,min_face_presence_confidence=.2)
L=V.FaceLandmarker.create_from_options(o)
for f in sys.argv[1:]:
    im=Image.open(f).convert('RGB'); s=max(1,int(1400/max(im.size))); im=im.resize((im.width*s,im.height*s),3)
    r=L.detect(mp.Image(image_format=mp.ImageFormat.SRGB,data=np.asarray(im).copy()))
    if not r.face_landmarks: print(f,'RIEN'); continue
    A=np.array([[p.x*im.width/s,p.y*im.height/s,p.z*im.width/s] for p in r.face_landmarks[0]]); np.save(f.rsplit('.',1)[0]+'.npy',A)
    M=np.array(r.facial_transformation_matrixes[0]); from scipy.spatial.transform import Rotation as R
    print(f,len(A),'angles',R.from_matrix(M[:3,:3]/np.linalg.norm(M[:3,0])).as_euler('YXZ',degrees=True).round(1),{c.category_name:round(c.score,2) for c in r.face_blendshapes[0] if c.score>.25})
