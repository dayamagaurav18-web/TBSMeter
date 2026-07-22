using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Reflection;
using Bal;

public partial class AdminConfiguration : System.Web.UI.Page
{
    private const int PlantID = 1;

    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            if (!IsPostBack)
            {
                txtMonthlyTarget.Attributes["type"] = "number";

                clsEnergyTargetSetting objTarget = new clsEnergyTargetSetting(PlantID);
                txtMonthlyTarget.Text = objTarget.MonthlyTargetKWH > 0
                    ? objTarget.MonthlyTargetKWH.ToString("0.##")
                    : "";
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

    protected void btnSaveTarget_Click(object sender, EventArgs e)
    {
        try
        {
            double monthlyTargetKWH;

            if (!double.TryParse(txtMonthlyTarget.Text.Trim(), out monthlyTargetKWH) || monthlyTargetKWH <= 0)
            {
                lblTargetMessage.Text = "Enter a valid target value greater than 0.";
                lblTargetMessage.ForeColor = System.Drawing.Color.Red;
                lblTargetMessage.Visible = true;
                return;
            }

            clsEnergyTargetSetting objTarget = new clsEnergyTargetSetting
            {
                PlantID = PlantID,
                MonthlyTargetKWH = monthlyTargetKWH
            };
            objTarget.Save();

            lblTargetMessage.Text = "Target saved successfully.";
            lblTargetMessage.ForeColor = System.Drawing.Color.Green;
            lblTargetMessage.Visible = true;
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
}