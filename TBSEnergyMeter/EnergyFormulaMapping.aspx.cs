using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Bal;

public partial class EnergyFormulaMapping : System.Web.UI.Page
{
    string StatementType = "";
    protected void Page_Load(object sender, EventArgs e)
    {
        try
        {
            LoadEnergyFormulaMappingInformation();
        }
        catch (Exception)
        {

            throw;
        }
    }
    protected void btnSave_Click(object sender, EventArgs e)
    {
        try
        {
            StatementType = "INSERT";
            SetEnergyFormulaMapping(StatementType);
        }
        catch (Exception)
        {
            throw;
        }
    }


    private void SetEnergyFormulaMapping(string StatementType)
    {
        try
        {
            clsEnergyFormulaManage objEnergyFormulaManage = new clsEnergyFormulaManage();
            objEnergyFormulaManage.StatementType = StatementType;
            objEnergyFormulaManage.ID = 0;
            objEnergyFormulaManage.CompanyID = Convert.ToInt32(Session["CompanyID"]);
            objEnergyFormulaManage.FinancialYearID = Convert.ToInt32(Session["FinancialYearID"]);
            objEnergyFormulaManage.FormulaName = txtFormulaName.Text;
            objEnergyFormulaManage.FormulaDefinition = txtFormulaDefinition.Text;
            objEnergyFormulaManage.CreatedBy = Convert.ToString(Session["UserID"]);
            objEnergyFormulaManage.SetEnergyFormula_Manage();

            if (objEnergyFormulaManage.OutRecordStatus == 0)
            {

            }
            else
            {

            }
        }
        catch (Exception)
        {
            throw;
        }
    }


    private void LoadEnergyFormulaMappingInformation()
    {
        try
        {
            clsEnergyFormulaManageCollection objLoadEnergyFormulaManage =
             new clsEnergyFormulaManageCollection(Convert.ToInt32(Session["CompanyID"]));

            if (objLoadEnergyFormulaManage.lstLoadEnergyFormulaManage != null &&
                objLoadEnergyFormulaManage.lstLoadEnergyFormulaManage.Count > 0)
            {
                grdEnergyFormulaMappingInformation.DataSource =
                    objLoadEnergyFormulaManage.lstLoadEnergyFormulaManage;

                grdEnergyFormulaMappingInformation.DataBind();
            }
            else
            {
                grdEnergyFormulaMappingInformation.DataSource = null;
                grdEnergyFormulaMappingInformation.DataBind();
            }
        }
        catch (Exception)
        {

            throw;
        }

    }


    protected void grdEnergyFormulaMappingInformation_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        try
        {
            int id = Convert.ToInt32(grdEnergyFormulaMappingInformation.DataKeys[e.RowIndex].Value);

            GridViewRow row = grdEnergyFormulaMappingInformation.Rows[e.RowIndex];

            TextBox txtFormulaName = (TextBox)row.Cells[1].Controls[0];
            TextBox txtFormulaDefinition = (TextBox)row.Cells[2].Controls[0];
            TextBox txtNote = (TextBox)row.Cells[3].Controls[0];

            clsEnergyFormulaManage obj = new clsEnergyFormulaManage();

            obj.ID = id;
            obj.FormulaName = txtFormulaName.Text.Trim();
            obj.FormulaDefinition = txtFormulaDefinition.Text.Trim();
            obj.Note = txtNote.Text.Trim();

            obj.StatementType = "UPDATE";
            obj.FinancialYearID = Convert.ToInt32(Session["FinancialYearID"]);
            obj.CompanyID = Convert.ToInt32(Session["CompanyID"]);
            obj.CreatedBy = Convert.ToString(Session["UserID"]);

            obj.SetEnergyFormula_Manage();

            grdEnergyFormulaMappingInformation.EditIndex = -1;
            LoadEnergyFormulaMappingInformation();
        }
        catch (Exception ex)
        {
            throw ex;
        }
    }

    protected void grdEnergyFormulaMappingInformation_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        try
        {
            int id = Convert.ToInt32(grdEnergyFormulaMappingInformation.DataKeys[e.RowIndex].Value);

            clsEnergyFormulaManage obj = new clsEnergyFormulaManage();

            obj.ID = id;
            obj.StatementType = "DELETE";
            obj.CreatedBy = Convert.ToString(Session["UserID"]);

            obj.SetEnergyFormula_Manage();

            LoadEnergyFormulaMappingInformation();
        }
        catch (Exception ex)
        {
            throw ex;
        }
    }

    protected void grdEnergyFormulaMappingInformation_RowEditing(object sender, GridViewEditEventArgs e)
    {
        grdEnergyFormulaMappingInformation.EditIndex = e.NewEditIndex;
        LoadEnergyFormulaMappingInformation();
    }

    protected void grdEnergyFormulaMappingInformation_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
    {
        grdEnergyFormulaMappingInformation.EditIndex = -1;
        LoadEnergyFormulaMappingInformation();
    }


}