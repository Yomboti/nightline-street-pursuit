using System;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using UnityEngine;

/// <summary>
/// Starts before the first scene and writes Unity diagnostics to persistent storage.
/// No network upload is performed. The file remains on the device for later export.
/// </summary>
internal sealed class NightlineLogBootstrap : MonoBehaviour
{
    private const string FolderName = "NIGHTLINE_Logs";
    private const string FilePrefix = "nightline_";
    private const long MaxPartBytes = 5L * 1024L * 1024L;
    // Bound one diagnostic record so a single huge stack trace cannot exceed a rotated part.
    private const int MaxRecordCharacters = 64 * 1024;
    private const int RetainedSessions = 10;

    private static readonly object FileLock = new object();
    private static FileStream _stream;
    private static string _sessionBasePath;
    private static int _partNumber = 1;
    private static bool _started;
    private static bool _writeFailed;
    private static NightlineLogBootstrap _instance;

    [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
    private static void StartBeforeFirstScene()
    {
        if (_started) return;
        _started = true;

        try
        {
            string directory = Path.Combine(Application.persistentDataPath, FolderName);
            Directory.CreateDirectory(directory);
            string stamp = DateTime.UtcNow.ToString("yyyyMMdd_HHmmss_fff", CultureInfo.InvariantCulture);
            _sessionBasePath = Path.Combine(directory, FilePrefix + stamp);
            OpenPartLocked();
            PruneOldSessions(directory);

            GameObject host = new GameObject("[NIGHTLINE] Diagnostics");
            DontDestroyOnLoad(host);
            _instance = host.AddComponent<NightlineLogBootstrap>();

            Application.logMessageReceivedThreaded += OnUnityLog;
            Application.quitting += OnApplicationQuitting;

            Write("INFO", "SESSION_START", BuildDeviceHeader());
            Debug.Log("[NIGHTLINE] Diagnostic log started: " + CurrentFilePath);
        }
        catch
        {
            // Do not call Debug.LogError here: that would recurse into the log callback.
            _writeFailed = true;
        }
    }

    private static string CurrentFilePath
    {
        get
        {
            return _sessionBasePath == null
                ? string.Empty
                : _sessionBasePath + "_part" + _partNumber.ToString("D2", CultureInfo.InvariantCulture) + ".log";
        }
    }

    private static string BuildDeviceHeader()
    {
        return "appVersion=" + Clean(Application.version)
            + " | unityVersion=" + Clean(Application.unityVersion)
            + " | platform=" + Clean(Application.platform.ToString())
            + " | deviceModel=" + Clean(SystemInfo.deviceModel)
            + " | os=" + Clean(SystemInfo.operatingSystem)
            + " | cpu=" + Clean(SystemInfo.processorType)
            + " | cpuCores=" + SystemInfo.processorCount.ToString(CultureInfo.InvariantCulture)
            + " | ramMB=" + SystemInfo.systemMemorySize.ToString(CultureInfo.InvariantCulture)
            + " | gpu=" + Clean(SystemInfo.graphicsDeviceName)
            + " | gpuMemoryMB=" + SystemInfo.graphicsMemorySize.ToString(CultureInfo.InvariantCulture)
            + " | screen=" + Screen.width.ToString(CultureInfo.InvariantCulture)
            + "x" + Screen.height.ToString(CultureInfo.InvariantCulture);
    }

    private static void OnUnityLog(string condition, string stackTrace, LogType type)
    {
        string level;
        switch (type)
        {
            case LogType.Warning: level = "WARNING"; break;
            case LogType.Error: level = "ERROR"; break;
            case LogType.Assert: level = "ASSERT"; break;
            case LogType.Exception: level = "EXCEPTION"; break;
            default: level = "INFO"; break;
        }

        Write(level, "UNITY", Clean(condition) + (string.IsNullOrEmpty(stackTrace) ? "" : " | stack=" + Clean(stackTrace)));
    }

    private static void Write(string level, string category, string message)
    {
        if (!_started || _writeFailed) return;

        lock (FileLock)
        {
            if (_writeFailed || _stream == null) return;

            try
            {
                string line = DateTime.UtcNow.ToString("o", CultureInfo.InvariantCulture)
                    + " | " + level + " | " + category + " | " + CleanBounded(message)
                    + Environment.NewLine;

                byte[] bytes = Encoding.UTF8.GetBytes(line);
                if (_stream.Length + bytes.Length > MaxPartBytes)
                {
                    _stream.Flush();
                    _stream.Dispose();
                    _stream = null;
                    _partNumber++;
                    OpenPartLocked();
                }

                _stream.Write(bytes, 0, bytes.Length);
                _stream.Flush();
            }
            catch
            {
                _writeFailed = true;
                try { if (_stream != null) _stream.Dispose(); } catch { }
                _stream = null;
            }
        }
    }

    private static void OpenPartLocked()
    {
        _stream = new FileStream(CurrentFilePath, FileMode.Append, FileAccess.Write, FileShare.Read);
    }

    private static void PruneOldSessions(string directory)
    {
        try
        {
            // A session may contain several rotated parts. Retain complete sessions,
            // not an arbitrary number of individual files.
            var sessions = new DirectoryInfo(directory)
                .GetFiles(FilePrefix + "*.log")
                .GroupBy(file => GetSessionKey(file.Name))
                .OrderByDescending(group => group.Max(file => file.LastWriteTimeUtc))
                .ToArray();

            foreach (var oldSession in sessions.Skip(RetainedSessions))
            {
                foreach (FileInfo file in oldSession)
                {
                    try { file.Delete(); } catch { }
                }
            }
        }
        catch
        {
            // Retention cleanup must never prevent game startup.
        }
    }

    private static string GetSessionKey(string fileName)
    {
        string stem = Path.GetFileNameWithoutExtension(fileName);
        int partMarker = stem.LastIndexOf("_part", StringComparison.Ordinal);
        if (partMarker <= 0 || partMarker + 5 >= stem.Length)
            return stem;

        string partNumber = stem.Substring(partMarker + 5);
        return partNumber.All(char.IsDigit) ? stem.Substring(0, partMarker) : stem;
    }

    private static string Clean(string value)
    {
        if (string.IsNullOrEmpty(value)) return string.Empty;
        return value.Replace("\r", " ").Replace("\n", " ").Replace("|", "/");
    }

    private static string CleanBounded(string value)
    {
        if (string.IsNullOrEmpty(value)) return string.Empty;
        if (value.Length > MaxRecordCharacters)
            value = value.Substring(0, MaxRecordCharacters) + " ...[RECORD_TRUNCATED]";
        return Clean(value);
    }

    private void OnApplicationPause(bool paused)
    {
        Write("INFO", "LIFECYCLE", paused ? "APPLICATION_PAUSE" : "APPLICATION_RESUME");
    }

    private void OnApplicationFocus(bool focused)
    {
        Write("INFO", "LIFECYCLE", focused ? "APPLICATION_FOCUS" : "APPLICATION_UNFOCUS");
    }

    private static void OnApplicationQuitting()
    {
        Write("INFO", "SESSION_END", "APPLICATION_QUITTING");
        lock (FileLock)
        {
            try
            {
                if (_stream != null)
                {
                    _stream.Flush();
                    _stream.Dispose();
                    _stream = null;
                }
            }
            catch { }
        }
    }
}
