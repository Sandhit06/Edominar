using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web;

namespace UserRegistrationWebForms.Utils
{
    /// <summary>
    /// Centralized Exception Logger: writes exceptions to SQL Server (dbo.ErrorLogs)
    /// and automatically falls back to daily text files in ~/App_Data/Logs/ if DB is unreachable.
    /// </summary>
    public static class ErrorLogger
    {
        public static void LogException(string source, Exception ex, string requestUrl = null)
        {
            if (ex == null) return;

            string url = requestUrl ?? HttpContext.Current?.Request?.RawUrl ?? "N/A";

            // 1. Attempt SQL Server logging
            try
            {
                string connStr = ConfigurationManager.ConnectionStrings["UserRegConnStr"]?.ConnectionString;
                if (!string.IsNullOrWhiteSpace(connStr))
                {
                    using (SqlConnection conn = new SqlConnection(connStr))
                    using (SqlCommand cmd = new SqlCommand("dbo.sp_LogError", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@ErrorSource", source ?? "Unknown");
                        cmd.Parameters.AddWithValue("@ErrorMessage", ex.Message ?? string.Empty);
                        cmd.Parameters.AddWithValue("@StackTrace", (object)ex.StackTrace ?? DBNull.Value);
                        cmd.Parameters.AddWithValue("@RequestUrl", (object)url ?? DBNull.Value);

                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            catch
            {
                // Silently fall through to file logging so logging never crashes the app
            }

            // 2. Always write to daily local log file as resilient audit trail
            WriteToFile(source, ex, url);
        }

        private static void WriteToFile(string source, Exception ex, string requestUrl)
        {
            try
            {
                string virtualFolder = ConfigurationManager.AppSettings["ErrorLogFolder"] ?? "~/App_Data/Logs";
                string physicalFolder = HttpContext.Current != null
                    ? HttpContext.Current.Server.MapPath(virtualFolder)
                    : Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "Logs");

                if (!Directory.Exists(physicalFolder))
                {
                    Directory.CreateDirectory(physicalFolder);
                }

                string filePath = Path.Combine(physicalFolder, $"ErrorLog_{DateTime.Now:yyyyMMdd}.txt");
                string logEntry =
                    "----------------------------------------------------------------------\r\n" +
                    $"Timestamp  : {DateTime.Now:yyyy-MM-dd HH:mm:ss}\r\n" +
                    $"Source     : {source}\r\n" +
                    $"URL        : {requestUrl}\r\n" +
                    $"Message    : {ex.Message}\r\n" +
                    $"StackTrace : {ex.StackTrace}\r\n";

                File.AppendAllText(filePath, logEntry);
            }
            catch
            {
                // Last-resort swallow to prevent recursive failure
            }
        }
    }
}
