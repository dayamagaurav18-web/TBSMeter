using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Bal;
using System.Reflection;

public partial class ExecutiveDashboard : System.Web.UI.Page
{
    string FromDate = "", ToDate = "", EnergyType = "", ReportFilterDate = "";
    int CompanyID = 0;
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            txtFromDate.Enabled = true;
            txtToDate.Enabled = true;

            if (!IsPostBack)
            {
                SetFinacialYearStartDate();
                btnViewDashboard_Click(null, EventArgs.Empty);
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

    private void PageLoadBindExecutiveDashboard()
    {
        try
        {
            FromDate = txtFromDate.Text.Trim();
            ToDate = txtToDate.Text.Trim();
            ReportFilterDate = txtFilterData.Text.Trim();
            CompanyID = 1;
            EnergyType = "Energy";


            string script = @"
            LoadExecutiveDashboardCardInformation.init(" + CompanyID + @", '" + EnergyType + @"', '" + ReportFilterDate + @"');
            PlantLiveEnergyMetrics.init(" + CompanyID + @", '" + EnergyType + @"', '" + ReportFilterDate + @"');

            ExecutiveDashboardMonthlyConsumptionTrend.init('" + FromDate + @"', '" + ToDate + @"');
            ExecutiveDashboardDemandProfile.init('" + ToDate + @"');
            ExecutiveDashboardConsumptionOfSystems.init('" + FromDate + @"', '" + ToDate + @"');
            ExecutiveDashboardTargetVsActual.init('" + FromDate + @"', '" + ToDate + @"');
            ExecutiveDashboardPeakDemandAndPowerFactorInformation.init('" + FromDate + @"', '" + ToDate + @"');
        ";

            ScriptManager.RegisterStartupScript(
                this,
                this.GetType(),
                Guid.NewGuid().ToString(),
                script,
                true
            );
        }
        catch (clsException objEx)
        {
            objEx.ErrorPath += "\\" +
                MethodBase.GetCurrentMethod().DeclaringType.Name + "." +
                MethodBase.GetCurrentMethod().Name + "()";

            throw objEx;
        }
        catch (Exception ex)
        {
            clsException objEx = new clsException(ex, TypeOfError.ApplicationError);

            objEx.ErrorPath += "\\" +
                MethodBase.GetCurrentMethod().DeclaringType.Name + "." +
                MethodBase.GetCurrentMethod().Name + "()";

            throw objEx;
        }
    }

    protected void btnViewDashboard_Click(object sender, EventArgs e)
    {
        try
        {
            PageLoadBindExecutiveDashboard();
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


    private void SetFinacialYearStartDate()
    {
        try
        {
            DateTime today = DateTime.Today;
            DateTime financialYearStartDate;
            txtToDate.Text = DateTime.Now.ToString("yyyy-MM-dd");
            if (today.Month >= 4)
            {
                financialYearStartDate = new DateTime(today.Year, 4, 1);
            }
            else
            {
                financialYearStartDate = new DateTime(today.Year - 1, 4, 1);
            }
            txtFromDate.Text = financialYearStartDate.ToString("yyyy-MM-dd");
            txtFilterData.Text = System.DateTime.Now.ToString("yyyy-MM-dd");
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


    protected void ddlDateFilterMode_SelectedIndexChanged(object sender, EventArgs e)
    {
        try
        {
            DateTime today = DateTime.Today;
            DateTime startDate = today;
            DateTime endDate = today;

            switch (ddlDateFilterMode.SelectedValue)
            {
                case "7": // Last 7 Days
                    startDate = today.AddDays(-7);
                    break;

                case "14": // Last 14 Days
                    startDate = today.AddDays(-14);
                    break;

                case "30": // Last 30 Days
                    startDate = today.AddDays(-30);
                    break;

                case "90": // Last 90 Days
                    startDate = today.AddDays(-90);
                    break;

                default:
                    startDate = today.AddDays(-7);
                    break;
            }

            txtFromDate.Text = startDate.ToString("yyyy-MM-dd");
            txtToDate.Text = endDate.ToString("yyyy-MM-dd");
        }
        catch (clsException objEx)
        {
            objEx.ErrorPath += "\\" +
                MethodBase.GetCurrentMethod().DeclaringType.Name + "." +
                MethodBase.GetCurrentMethod().Name + "()";

            ErrorLog.LogErrorMessage(objEx);
            clsMessage.Error(objEx, MethodBase.GetCurrentMethod().DeclaringType.Name);
        }
        catch (Exception Ex)
        {
            clsException objEx = new clsException(Ex, TypeOfError.ApplicationError);

            objEx.ErrorPath += "\\" +
                MethodBase.GetCurrentMethod().DeclaringType.Name + "." +
                MethodBase.GetCurrentMethod().Name + "()";

            ErrorLog.LogErrorMessage(objEx);
            clsMessage.Error(Ex, MethodBase.GetCurrentMethod().DeclaringType.Name);
        }
    }

    protected void txtFilterData_TextChanged(object sender, EventArgs e)
    {
        try
        {
            PageLoadBindExecutiveDashboard();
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