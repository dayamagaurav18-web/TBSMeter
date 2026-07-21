using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.NetworkInformation;
using System.Web;
using System.Web.UI;
using Bal;
using Dal;
using System.Reflection;


public partial class Login : System.Web.UI.Page
{
    #region Event
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            if (!IsPostBack)
            {
                Response.Cache.SetExpires(DateTime.UtcNow.AddDays(-1));
                Response.Cache.SetCacheability(HttpCacheability.NoCache);
                Response.Cache.SetNoStore();
                Session.Clear();
                Session.Abandon();
                Response.Cookies.Clear();
            }
        }
        catch (clsException objEx)
        {
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            ErrorLog.LogErrorMessage(objEx);
            clsMessage.Error(objEx, MethodBase.GetCurrentMethod().DeclaringType.Name);
        }
        catch (Exception Ex)
        {
            clsException objEx = new clsException(Ex, TypeOfError.ApplicationError);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            ErrorLog.LogErrorMessage(objEx);
            clsMessage.Error(Ex, MethodBase.GetCurrentMethod().DeclaringType.Name);
        }
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        try
        {
            string userName = txtUserName.Text.Trim();
            string password = txtPassWord.Text.Trim();

            if (CheckCredentials(userName, password))
            {
                string redirectUrl = "ExecutiveDashboard.aspx";
                Response.Redirect(redirectUrl, false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            else
            {
                string script = @"
Swal.fire({
    icon: 'error',
    title: 'Login Failed',
    text: 'Invalid username or password. Try again or reset your password.',
    confirmButtonColor: '#ef4444',
    background: '#ffff',
    color: '#02457a'
});
";

                ClientScript.RegisterStartupScript(
                    this.GetType(),
                    "LoginError",
                    script,
                    true
                );

                txtUserName.Text = "";
                txtPassWord.Text = "";

            }
        }
        catch (clsException objEx)
        {
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            ErrorLog.LogErrorMessage(objEx);
            clsMessage.Error(objEx, MethodBase.GetCurrentMethod().DeclaringType.Name);
        }
        catch (Exception Ex)
        {
            clsException objEx = new clsException(Ex, TypeOfError.ApplicationError);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            ErrorLog.LogErrorMessage(objEx);
            clsMessage.Error(Ex, MethodBase.GetCurrentMethod().DeclaringType.Name);
        }
    }
    #endregion

    #region Method

    private bool CheckValidLoginDetails(string userID, string password)
    {
        try
        {
            // Encrypt password
            Bal.clsEncryption encryptPassword = new Bal.clsEncryption();
            encryptPassword.EncryptionKey = password;
            string EncryptedPassword = encryptPassword.Encrypt();

            // Encrypt userID
            Bal.clsEncryption encryptUserID = new Bal.clsEncryption();
            encryptUserID.EncryptionKey = userID;
            string EncrypteduserID = encryptUserID.Encrypt();

            clsLoginUserDetailsCollection objLoginUser = new clsLoginUserDetailsCollection(EncrypteduserID, EncryptedPassword);
            if (objLoginUser.lstLoginUserDetails != null && objLoginUser.lstLoginUserDetails.Count > 0)
            {
                var userDetails = objLoginUser.lstLoginUserDetails[0];

                Session["UserID"] = userDetails.UserID;
                Session["UserTypeID"] = userDetails.UserTypeID;
                Session["FinancialYearID"] = userDetails.FinancialYearID;
                Session["CompanyName"] = userDetails.CompanyName;
                Session["CompanyAddress"] = userDetails.CompanyAddress;
                Session["CompanyEmailID"] = userDetails.CompanyEmailID;
                Session["UserTypeName"] = userDetails.UserTypeName;
                Session["CompanyRegistrationNo"] = userDetails.CompanyRegistrationNo;
                Session["UserName"] = userDetails.UserName;
                Session["FinancialYearName"] = userDetails.FinancialYearName;
                Session["CompanyLogo"] = "ProjectDocument/" + userDetails.CompanyLogo;
                Session["CompanyContactNo"] = userDetails.CompanyContactNo;

                Session["CompanyRegistrationDate"] = userDetails.CompanyRegistrationDate;
                Session["CompanyID"] = userDetails.CompanyID;
                Session["ProfileImage"] = "ProjectDocument/" + userDetails.UserProfileImage;


                string fullYear = userDetails.FinancialYearName.ToString();
                string formattedYear = "";

                if (!string.IsNullOrEmpty(fullYear) && fullYear.Contains("-") && fullYear.Length >= 9)
                {
                    string startYear = fullYear.Substring(0, 4);
                    string endYear = fullYear.Substring(7, 2);
                    formattedYear = startYear + "-" + endYear;
                }
                else
                {
                    formattedYear = fullYear;
                }

                Session["FinancialYearName"] = formattedYear;
                clsActionLog.CompanyID = userDetails.CompanyID;
                clsActionLog.userID = userDetails.UserID;
                return true;

            }
            else
            {
                return false;
            }
        }
        catch (clsException objEx)
        {
            ShowAlert("Application error: " + objEx.Message);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            return false;
        }
        catch (Exception ex)
        {
            ShowAlert("Application error: " + ex.Message);
            clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            return false;
        }
    }

    private bool CheckCredentials(string username, string password)
    {
        try
        {


            if (!string.IsNullOrEmpty(username) && !string.IsNullOrEmpty(password))
            {
                return CheckValidLoginDetails(username, password);
            }
            return false;
        }
        catch (clsException objEx)
        {

            ShowAlert("Application error: " + objEx.Message);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            return false;
        }
        catch (Exception ex)
        {
            ShowAlert("Unexpected error: " + ex.Message);
            clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            return false;
        }
    }

    private void ShowAlert(string message)
    {
        string cleanMessage = message.Replace("'", "\\'").Replace("\r", "").Replace("\n", "\\n");
        string script = @"alert('" + cleanMessage + "');";
        ClientScript.RegisterStartupScript(this.GetType(), "alert", script, true);

    }

    #endregion

}