using System;
using System.IO;
using UnityEditor;
using UnityEngine;

// Editor-only observer. Does not simulate input, change player data or replace art.
// Works with the legacy API where possible; actual editor compilation is the gate.
[InitializeOnLoad]
public static class NikkiR5Evidence
{
    static string Folder { get { return Environment.GetEnvironmentVariable("NIKKI_R5_EVIDENCE"); } }
    static string Marker { get { return Path.Combine(Folder, "capture-enabled"); } }
    static double nextCapture = 0;
    static bool previousPlaying = false;
    static NikkiR5Evidence() { EditorApplication.update += Tick; }
    static bool Ready() { return !String.IsNullOrEmpty(Folder) && Directory.Exists(Folder); }
    static bool Allowed() {
        return Application.unityVersion.StartsWith("4.5.0f6") ||
            Environment.GetEnvironmentVariable("NIKKI_R5_ALLOW_MIGRATION") == "1";
    }
    static void Note(string message) {
        if(Ready()) File.AppendAllText(Path.Combine(Folder,"play-observer.log"),
            DateTime.UtcNow.ToString("o")+" "+message+Environment.NewLine);
    }
    static string Scene() {
#if UNITY_5_3_OR_NEWER
        return UnityEngine.SceneManagement.SceneManager.GetActiveScene().name;
#else
        return Application.loadedLevelName;
#endif
    }
    public static void ImportProbe() {
        if(!Ready()) throw new Exception("Private evidence directory not configured");
        if(!Allowed()) throw new Exception("Unexpected editor version; migration probe not authorized");
        string[] scenes={"MainEntry","EntranceAnim","Login","Map","CoreGame"};
        foreach(string scene in scenes) {
            string path="Assets/Scene/"+scene+".unity";
            if(!File.Exists(Path.Combine(Application.dataPath,"Scene/"+scene+".unity")))
                throw new Exception("Missing scene "+path);
        }
        File.WriteAllText(Path.Combine(Folder,"import-receipt.txt"),
            "UNITY_EDITOR_EXECUTED="+Application.unityVersion+Environment.NewLine+
            "ORIGINAL_SCENE_FILES_PRESENT=5"+Environment.NewLine+
            "PLAY_MODE_ACCEPTED=false"+Environment.NewLine);
    }
    [MenuItem("Nikki R5/Start private Play capture")]
    public static void StartCapture() {
        if(!Ready() || !Allowed()) throw new Exception("Launch from R5 helper with a valid editor.");
        File.WriteAllText(Marker,"enabled");
        Note("CAPTURE_ENABLED editor="+Application.unityVersion);
    }
    [MenuItem("Nikki R5/Stop private Play capture")]
    public static void StopCapture() {
        if(Ready() && File.Exists(Marker)) File.Delete(Marker);
        Note("CAPTURE_DISABLED");
    }
    static void Tick() {
        if(!Ready() || !Allowed() || !File.Exists(Marker)) return;
        bool playing=EditorApplication.isPlaying && !EditorApplication.isPaused;
        if(playing!=previousPlaying) {
            Note(playing ? "PLAY_ENTER" : "PLAY_LEAVE");
            previousPlaying=playing;
        }
        if(!playing || EditorApplication.timeSinceStartup<nextCapture) return;
        nextCapture=EditorApplication.timeSinceStartup+3.0;
        string name="play-"+DateTime.UtcNow.ToString("yyyyMMdd-HHmmss-fff")+".png";
        string target=Path.Combine(Folder,name);
#if UNITY_2017_1_OR_NEWER
        ScreenCapture.CaptureScreenshot(target);
#else
        Application.CaptureScreenshot(target);
#endif
        Note("CAPTURE_REQUEST scene="+Scene()+" file="+name);
    }
}
