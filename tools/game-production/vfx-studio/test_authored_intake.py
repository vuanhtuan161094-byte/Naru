"""Synthetic import-contract tests; fixture geometry is NOT production art."""
import tempfile, pathlib, unittest
from PIL import Image, ImageDraw
import studio, authored_intake as intake

class IntakeTests(unittest.TestCase):
    def test_intake_gate_and_frame_preservation(self):
        with tempfile.TemporaryDirectory() as d:
            root=pathlib.Path(d)
            im=Image.new('RGBA',(32,16))
            draw=ImageDraw.Draw(im);draw.rectangle((3,3,8,9),fill=(0,120,255,255));draw.rectangle((20,4,26,10),fill=(255,255,255,255))
            im.save(root/'test.png')
            frames=[{'frame':{'x':i*16,'y':0,'w':16,'h':16},'rotated':False,'sourceSize':{'w':16,'h':16},'spriteSourceSize':{'x':0,'y':0,'w':16,'h':16},'duration':n} for i,n in enumerate((70,110))]
            studio.dump(root/'test.json',{'frames':frames})
            row={'id':'fixture','method':'hand-drawn-pixel','artist_or_source':'synthetic unit fixture only','license_or_permission':'test only','image':'test.png','metadata':'test.json','image_sha256':studio.digest(root/'test.png'),'metadata_sha256':studio.digest(root/'test.json'),'pivots':[[8,12],[9,12]],'contact_frame':1}
            _,m=intake.review(root,row,root/'review')
            self.assertEqual(m['duration_ms'],[70,110]);self.assertEqual(m['frames'],2)
            self.assertFalse(intake.approved(row,m,{}))
            ledger={'approvals':{'fixture':{'status':'owner-approved','review_hash':m['review_hash'],'evidence':'fixture','decision_reference':'fixture test'}}}
            self.assertTrue(intake.approved(row,m,ledger))
            ledger['approvals']['fixture']['review_hash']='wrong'
            self.assertFalse(intake.approved(row,m,ledger))
            clips={};output=root/'runtime';output.mkdir()
            intake.compile_imports(root,{'animations':[row]},ledger,clips,output,root/'evidence')
            self.assertEqual(clips,{});self.assertFalse((output/'fixture.png').exists())
            row['image_sha256']='bad'
            with self.assertRaises(ValueError):intake.parse_frames(root,row)
if __name__=='__main__':unittest.main()
