using System;
using System.Web;
using UserRegistrationWebForms.Utils;

namespace UserRegistrationWebForms
{
    public class Global : HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            // Application startup initialization
        }

        /// <summary>
        /// Global unhandled exception handler.
        /// Logs exceptions to SQL Server (ErrorLogs) and fallback file log,
        /// then safely redirects to Error.aspx without exposing stack traces.
        /// </summary>
        protected void Application_Error(object sender, EventArgs e)
        {
            Exception ex = Server.GetLastError();
            if (ex == null) return;

            Exception baseEx = ex.GetBaseException();
            string requestUrl = HttpContext.Current?.Request?.RawUrl ?? "Unknown";

            ErrorLogger.LogException("Global.Application_Error", baseEx, requestUrl);

            Server.ClearError();

            try
            {
                Response.Redirect("~/Error.aspx?code=500", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch
            {
                // Suppress secondary redirect errors
            }
        }
    }
}
