using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using System.Configuration;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Dal;
using System.Reflection;

namespace Bal
{
    public class clsEnergyFormulaManage
    {

        public string StatementType { get; set; }     // INT,
        public int ID { get; set; }     // INT,
        public int CompanyID { get; set; }     // INT,
        public int FinancialYearID { get; set; }     // INT,
        public string FormulaName { get; set; }     // INT,
        public string FormulaDefinition { get; set; }     // INT,
        public string CreatedBy { get; set; }     // INT,
        public int OutRecordStatus { get; set; }     // INT,

        public string Note { get; set; }
        public string CreatedDate { get; set; }


        public clsEnergyFormulaManage()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                StatementType = "";
                ID = 0;
                CompanyID = 0;
                FinancialYearID = 0;
                FormulaName = "";
                FormulaDefinition = "";
                CreatedBy = "";
                OutRecordStatus = 0;
                Note = "";
                CreatedDate = "";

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

        public bool SetEnergyFormula_Manage()
        {
            bool result = false;
            try
            {
                SqlCommand cmd = new SqlCommand("usp_EnergyFormula_Manage");
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@StatementType", StatementType);
                cmd.Parameters.AddWithValue("@ID", ID);
                cmd.Parameters.AddWithValue("@CompanyID", CompanyID);
                cmd.Parameters.AddWithValue("@FinancialYearID", FinancialYearID);
                cmd.Parameters.AddWithValue("@FormulaName", FormulaName);
                cmd.Parameters.AddWithValue("@FormulaDefinition", FormulaDefinition);
                cmd.Parameters.AddWithValue("@CreatedBy", CreatedBy);
                SqlParameter outputParameter = new SqlParameter("@OutRecordStatus", SqlDbType.Int)
                {
                    Direction = ParameterDirection.Output
                };
                cmd.Parameters.Add(outputParameter);
                clsDAL.ExecuteWithRef(ref cmd);
                if (cmd.Parameters["@OutRecordStatus"].Value != DBNull.Value)
                {
                    OutRecordStatus = Convert.ToInt32(cmd.Parameters["@OutRecordStatus"].Value);
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;
            }
            return result;
        }


        public clsEnergyFormulaManage(SqlDataReader reader)
        {
            try
            {
                ID = SqlDataReaderHelper.GetInt(reader, "ID");
                CompanyID = SqlDataReaderHelper.GetInt(reader, "CompanyID");
                FormulaName = SqlDataReaderHelper.GetString(reader, "FormulaName");
                FormulaDefinition = SqlDataReaderHelper.GetString(reader, "FormulaDefinition");
                Note = SqlDataReaderHelper.GetString(reader, "Note");
                CreatedDate = SqlDataReaderHelper.GetString(reader, "CreatedDate");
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


    public class clsEnergyFormulaManageCollection
    {
        public List<clsEnergyFormulaManage> lstLoadEnergyFormulaManage = new List<clsEnergyFormulaManage>();
        public clsEnergyFormulaManageCollection(int CompanyID)
        {
            lstLoadEnergyFormulaManage = new System.Collections.Generic.List<clsEnergyFormulaManage>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("spGetEnergyFormula"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@CompanyID", CompanyID);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstLoadEnergyFormulaManage.Add(new clsEnergyFormulaManage(reader));
                        }
                    }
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
    }

}
