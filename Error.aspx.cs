using System;
using System.Web.UI;

namespace UserRegistrationWebForms
{
    public partial class Error : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string code = Request.QueryString["code"];
            if (code == "404")
            {
                lblErrorSummary.Text = "The requested page could not be found (HTTP 404).";
            }
            else if (code == "500")
            {
                lblErrorSummary.Text = "An internal server error occurred (HTTP 500). The incident has been logged safely.";
            }
        }
    }
}
