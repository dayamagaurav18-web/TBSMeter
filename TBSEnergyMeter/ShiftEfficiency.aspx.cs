using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Bal;
using System.Reflection;

public partial class ShiftEfficiency : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            if (!IsPostBack)
            {
                LoadMachineNameDetails();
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



    private void LoadMachineNameDetails()
    {
        try
        {
            clsGetMachineNameCollection obj = new clsGetMachineNameCollection();
            ddlMachine.DataSource = obj.lstMachineName;
            ddlMachine.DataTextField = "MachineName";
            ddlMachine.DataValueField = "MachineID";
            ddlMachine.DataBind();
            ddlMachine.Items.Insert(0, new ListItem("-- Select Machine Name --", "0"));
            ddlMachine.SelectedIndex = 0;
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