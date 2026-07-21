using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using Bal;
using Dal;
using System.Reflection;
using System.Web.Services;
using System.Configuration;
using Bal;
using System.Web.Services;
using System.Text;

public partial class SiteMaster : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            if (!IsPostBack)
            {
                if (Session["UserTypeID"] != null)
                {
                    LoadUserTypeiDWiseMenuDetails();
                    LoadPlants();
                    string EngeryType = "energy";
                    string filterDate = System.DateTime.Now.ToString("yyyy-MM-dd");
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "InitializeScripts", "PlantLiveEnergyMetrics.init(" + 1 + ",'" + EngeryType + "','" + filterDate + "');", true);
                }

                if (Session["UserID"] == null)
                {
                    ScriptManager.RegisterStartupScript(this, GetType(), "showalert", @"
    Swal.fire({
        text: 'For your security, your session has expired due to inactivity. Please log in again to continue.',
        icon: 'warning',
        allowOutsideClick: false,
        buttonsStyling: false,
        confirmButtonText: 'OK',
        customClass: {
            confirmButton: 'btn btn-primary' // Apply your Bootstrap or custom class
        }
    }).then((result) => {
        if (result.isConfirmed) {
            window.location.href = 'Login.aspx'; 
        }
    });
", true);

                }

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

    private void LoadUserTypeiDWiseMenuDetails()
    {
        try
        {
            try
            {
                if (Session["UserTypeID"] != null)
                {
                    clsUserTypeIdWiseMenuCollection objUserTypeIDWiseMenu =
                        new clsUserTypeIdWiseMenuCollection(
                            Convert.ToInt32(Session["UserTypeID"])
                        );

                    if (objUserTypeIDWiseMenu.lstUserTypeIdWiseMenu.Count > 0)
                    {
                        StringBuilder sbMenu = new StringBuilder();

                        string CurrentSection = "";

                        foreach (clsMenu objMenu in objUserTypeIDWiseMenu.lstUserTypeIdWiseMenu)
                        {
                            // SECTION CHANGE
                            if (CurrentSection != objMenu.MenuSection)
                            {
                                // CLOSE OLD SECTION
                                if (CurrentSection != "")
                                {
                                    sbMenu.Append("</div>");
                                }

                                // OPEN NEW SECTION
                                sbMenu.Append("<div class='nav-section'>");

                                sbMenu.Append("<div class='nav-section-title'>");
                                sbMenu.Append(objMenu.MenuSection);
                                sbMenu.Append("</div>");

                                CurrentSection = objMenu.MenuSection;
                            }

                            // ACTIVE MENU
                            string ActiveClass = "";

                            string CurrentPage =
                                System.IO.Path.GetFileName(Request.Path);

                            if (CurrentPage.ToLower() ==
                                objMenu.MenuUrl.ToLower())
                            {
                                ActiveClass = "active";
                            }

                            // MENU ITEM
                            sbMenu.Append("<div class='nav-item " + ActiveClass + "' ");

                            sbMenu.Append("onclick=\"window.location.href='");
                            sbMenu.Append(objMenu.MenuUrl);
                            sbMenu.Append("';\">");

                            // ICON
                            sbMenu.Append("<i class='");
                            sbMenu.Append(objMenu.MenuIcon);
                            sbMenu.Append("'></i>");

                            // TITLE
                            sbMenu.Append("<span>");
                            sbMenu.Append(objMenu.MenuTitle);
                            sbMenu.Append("</span>");

                            sbMenu.Append("</div>");
                        }


                        // CLOSE LAST SECTION
                        sbMenu.Append("</div>");

                        // For Display Image After Menu Start
                        sbMenu.Append(@"
    <div class='nav-footer'>
        <img src='assets/img/LogoFooter01.png' style='width:100%; max-width:180px; display:block; margin:215px auto 5px auto;' />
    </div>
");

                        // For Display Image After Menu End
                        // BIND MENU
                        ltrDynamicMenu.Text = sbMenu.ToString();
                    }
                }
            }
            catch (Exception ex)
            {
                ltrDynamicMenu.Text =
                    "<div style='color:red;padding:10px;'>"
                    + ex.Message +
                    "</div>";
            }

        }
        catch (clsException objEx)
        {
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
        }
        catch (Exception ex)
        {
            clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
        }

    }


    private void LoadPlants()
    {
        try
        {

            //clsPlantCollection obj = new clsPlantCollection();
            //ddlPlantType.DataSource = obj.lstPlants;
            //ddlPlantType.DataTextField = "PlantName";
            //ddlPlantType.DataValueField = "PlantID";
            //ddlPlantType.DataBind();
        }
        catch (clsException objEx)
        {
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
        }
        catch (Exception ex)
        {
            clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
            objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
            throw objEx;  //ErrorLog.LogErrorMessage(objEx);
        }
    }

}
