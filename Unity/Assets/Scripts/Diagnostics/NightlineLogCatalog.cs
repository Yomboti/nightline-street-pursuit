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
    private const long DefaultReadLimitBytes = 512L * 1024L;
    public const long MaximumReadLimitBytes = 5L * 1024L * 1024L;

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

    /// <summary>
    /// Reads one log only when its size is within the caller's explicit bound.
    /// The default keeps UI previews small; one complete rotated part can be
    /// read by passing MaximumReadLimitBytes.
    /// </summary>
    public static string ReadLogFile(string path, long maximumBytes = DefaultReadLimitBytes)
    {
        if (string.IsNullOrWhiteSpace(path))
            throw new ArgumentException("A log file path is required.", nameof(path));

        if (maximumBytes < 1 || maximumBytes > MaximumReadLimitBytes)
            throw new ArgumentOutOfRangeException(nameof(maximumBytes),
                "The read limit must be between 1 byte and 5 MiB.");

        string directory = Path.GetFullPath(GetLogDirectory());
        string fullPath = Path.GetFullPath(path);
        string parent = Path.GetDirectoryName(fullPath);

        if (!string.Equals(parent, directory, StringComparison.Ordinal))
            throw new UnauthorizedAccessException("The requested file is outside the NIGHTLINE log directory.");

        string fileName = Path.GetFileName(fullPath);
        if (!fileName.StartsWith(FilePrefix, StringComparison.Ordinal)
            || !fileName.EndsWith(".log", StringComparison.Ordinal))
            throw new UnauthorizedAccessException("The requested file is not a NIGHTLINE log.");

        var file = new FileInfo(fullPath);
        if (!file.Exists)
            throw new FileNotFoundException("The selected NIGHTLINE log does not exist.", fullPath);

        if (file.Length > maximumBytes)
            throw new InvalidOperationException(
                "The selected log exceeds the read limit. Request a larger bounded read or inspect a smaller log part.");

        // Read at most maximumBytes + 1 even if the active log grows after the
        // initial FileInfo check. This closes the size-check/read race.
        byte[] buffer = new byte[checked((int)maximumBytes + 1)];
        int total = 0;
        using (var stream = new FileStream(fullPath, FileMode.Open, FileAccess.Read,
            FileShare.ReadWrite | FileShare.Delete))
        {
            while (total < buffer.Length)
            {
                int read = stream.Read(buffer, total, buffer.Length - total);
                if (read <= 0) break;
                total += read;
            }
        }

        if (total > maximumBytes)
            throw new InvalidOperationException(
                "The selected log grew beyond the read limit while it was being opened.");

        int offset = total >= 3 && buffer[0] == 0xEF && buffer[1] == 0xBB && buffer[2] == 0xBF ? 3 : 0;
        return new System.Text.UTF8Encoding(false, false).GetString(buffer, offset, total - offset);
    }
}
