using System;
using System.Collections.Generic;
using System.Linq;
using System.Globalization;
using System.Text.Json;
using System.IO;

// Host adapters only. Game rules, DTOs, XML parsing and ranking are original files.
namespace UnityEngine {
    public struct Vector2 {
        public float x,y;
        public Vector2(float a,float b){x=a;y=b;}
        public void Set(float a,float b){x=a;y=b;}
        public static Vector2 zero {get{return new Vector2(0,0);}}
        public static Vector2 one {get{return new Vector2(1,1);}}
    }
    public enum RuntimePlatform { Android, WindowsPlayer }
    public static class Application {
        public static bool isEditor=true;
        public static RuntimePlatform platform=RuntimePlatform.WindowsPlayer;
        public static string dataPath, streamingAssetsPath;
    }
    public static class Debug {
        public static void Log(object x) { if(x is Exception) Console.Error.WriteLine(x); }
    }
}
public static class HeadlessAudit {
    public static int Main(string[] args) {
        CultureInfo.CurrentCulture=CultureInfo.InvariantCulture;
        UnityEngine.Application.dataPath=args[0];
        UnityEngine.Application.streamingAssetsPath=Path.Combine(args[0],"../StreamingAssets");
        var dm=DataManager.GetInstance(); dm.Init();
        var db=GameDataBaseManager.getInstance(); db.init();
        var scoring=RankingSystemManager.getInstance(); scoring.init();
        if(db.beanList.Count!=93 || dm.getMapList().Count!=2 || dm.LevelDic.Count!=10) throw new Exception("native XML load/count gate failed");
        var bag=(List<BagItemInfo>)XMLTools.readXml("bagItem.xml",typeof(List<BagItemInfo>));
        if(bag==null || bag.Count==0) throw new Exception("native bag XML empty");
        var owned=bag.Where(x=>x.itemCount>0).Select(x=>db.getGameItemBean(x.itemId)).Where(x=>x!=null && x.type==GameItemType.Dress).Distinct().ToList();
        var wardrobe=db.beanList.Where(x=>x.type==GameItemType.Dress).ToList();
        int tests=0, invalid=0, missingOwned=bag.Count(x=>db.getGameItemBean(x.itemId)==null);
        var rows=new List<object>();
        foreach(var lv in dm.getMapList().SelectMany(m=>m.Levs)) {
            var scores=new Dictionary<int,double>();
            foreach(var it in wardrobe) {
                var score=scoring.getFinalScore(lv,new List<int>{it.id});
                tests++;
                if(double.IsNaN(score)||double.IsInfinity(score)) invalid++;
                scores[it.id]=score;
            }
            // Deterministic test outfit from original initial bag, one per slot;
            // prefer highest single-item score; keep dress/top/bottom exclusion.
            var outfit=owned.GroupBy(x=>(int)x.dressType).ToDictionary(g=>g.Key,g=>g.OrderByDescending(x=>scores[x.id]).ThenBy(x=>x.id).First().id);
            if(outfit.ContainsKey(3)){
                double d=scores[outfit[3]];
                double separate=(outfit.ContainsKey(1)?scores[outfit[1]]:0)+(outfit.ContainsKey(4)?scores[outfit[4]]:0);
                if(d>=separate){outfit.Remove(1);outfit.Remove(4);}else outfit.Remove(3);
            }
            var ids=outfit.OrderBy(x=>x.Key).Select(x=>x.Value).ToList();
            double total=scoring.getFinalScore(lv,ids); tests++;
            double again=scoring.getFinalScore(lv,ids); tests++;
            if(double.IsNaN(total)||double.IsInfinity(total)||total!=again) invalid++;
            var info=dm.LevelDic[lv.Id];
            rows.Add(new{level=lv.Id,dialogLines=info.dialogInfo.contents.Count,items=ids.Count,score=total,repeatEqual=total==again});
        }
        var result=new{test="Original C# ranking + XML on .NET, not Unity Play Mode",maps=dm.getMapList().Count,levels=dm.LevelDic.Count,itemRecords=db.beanList.Count,wearableRecords=wardrobe.Count,initialBagEntries=bag.Count,initialBagUnknownIds=missingOwned,initialOwnedDressItems=owned.Count,scoreCalls=tests,invalidScores=invalid,stages=rows,unityRuntime="NOT_RUN",webMigration="HOLD"};
        Console.WriteLine("R4_HEADLESS_RECEIPT "+JsonSerializer.Serialize(result));
        return invalid==0?0:1;
    }
}
