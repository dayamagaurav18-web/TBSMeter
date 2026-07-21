using System;
using System.Web;
using System.Web.UI;

namespace Bal
{
    /// <summary>
    /// Static helper class to show SweetAlert error in ASP.NET Web Forms.
    /// </summary>
    public static class clsMessage
    {
        public static void Error(Exception ex, string source)
        {
            string errorMessage = "Error in " + source + ": " + ex.Message.Replace("'", "\\'");

            string script = "<script type='text/javascript'>" +
                            "Swal.fire({" +
                            "icon: 'error'," +
                            "title: 'Oops...', " +
                            "text: '" + errorMessage + "'" +
                            "});" +
                            "</script>";

            Page currentPage = HttpContext.Current.Handler as Page;
            if (currentPage != null && !currentPage.ClientScript.IsStartupScriptRegistered("SweetAlertError"))
            {
                currentPage.ClientScript.RegisterStartupScript(currentPage.GetType(), "SweetAlertError", script);
            }
        }
    }
}
