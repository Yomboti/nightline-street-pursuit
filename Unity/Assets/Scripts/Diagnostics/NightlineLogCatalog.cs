using System;
using System.IO;
using System.Linq;
using UnityEngine;

/// <summary>
/// Read-only access to local NIGHTLINE diagnostic files for a future in-game
/// diagnostics screen. This class never uploads or shares files by itself.
/// </summary>
public static class NightlineLogCatalog
{
    private const string FolderName = "NIGHTLINE_Logs";
    private const string FilePrefix = "nightline_";

    public static string GetLogDirectory()
    {
        return Path.Combine(Application.persistentDataPath, FolderName);
    }

    public static string[] GetRecentLogFiles(int maximumFiles = 20)
    {
        if (maximumFiles < 1) maximumFiles = 1;
        if (maximumFiles > 100) maximumFiles = 100;

        string directory = GetLogDirectory();
        if (!Directory.Exists(directory)) return Array.Empty<string>();

        return new DirectoryInfo(directory)
            .GetFiles(FilePrefix + "*.log")
            .OrderByDescending(file => file.LastWriteTimeUtc)
            .Take(maximumFiles)
            .Select(file => file.FullName)
            .ToArray();
    }

    public static string ReadLogFile(string path)
    {
        if (string.IsNullOrWhiteSpace(path))
            throw new ArgumentException("A log file path is required.", nameof(path));

        string directory = Path.GetFullPath(GetLogDirectory());
        string fullPath = Path.GetFullPath(path);
        string parent = Path.GetDirectoryName(fullPath);

        if (!string.Equals(parent, directory, StringComparison.Ordinal))
            throw new UnauthorizedAccessException("The requested file is outside the NIGHTLINE log directory.");

        string fileName = Path.GetFileName(fullPath);
        if (!fileName.StartsWith(FilePrefix, StringComparison.Ordinal)
            || !fileName.EndsWith(".log", StringComparison.Ordinal))
            throw new UnauthorizedAccessException("The requested file is not a NIGHTLINE log.");

        if (!File.Exists(fullPath))
            throw new FileNotFoundException("The selected NIGHTLINE log does not exist.", fullPath);

        return File.ReadAllText(fullPath);
    }
}
