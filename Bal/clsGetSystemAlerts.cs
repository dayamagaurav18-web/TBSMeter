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
    public class clsGetSystemAlerts
    {
        public int AlertID { get; set; }
        public string Severity { get; set; }
        public string SeverityIcon { get; set; }
        public string SeverityColor { get; set; }
        public string SeverityBg { get; set; }
        public string AlertTitle { get; set; }
        public string AlertDescription { get; set; }
        public string ImpactText { get; set; }
        public string ActionType { get; set; }
        public string CreatedDate { get; set; }
        

        public clsGetSystemAlerts()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                AlertID = 0;
                Severity = "";
                SeverityIcon = "";
                SeverityColor = "";
                SeverityBg = "";
                AlertTitle = "";
                AlertDescription = "";
                ImpactText = "";
                ActionType = "";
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

        public clsGetSystemAlerts(SqlDataReader reader)
        {
            try
            {
                AlertID = SqlDataReaderHelper.GetInt(reader, "AlertID");
                Severity = SqlDataReaderHelper.GetString(reader, "Severity");
                SeverityIcon = SqlDataReaderHelper.GetString(reader, "SeverityIcon");
                SeverityColor = SqlDataReaderHelper.GetString(reader, "SeverityColor");
                SeverityBg = SqlDataReaderHelper.GetString(reader, "SeverityBg");
                AlertTitle = SqlDataReaderHelper.GetString(reader, "AlertTitle");
                AlertDescription = SqlDataReaderHelper.GetString(reader, "AlertDescription");
                ImpactText = SqlDataReaderHelper.GetString(reader, "ImpactText");
                ActionType = SqlDataReaderHelper.GetString(reader, "ActionType");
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

    public class GetSystemAlertsCollection
    {
        public List<clsGetSystemAlerts> lstGetSystemAlerts = new List<clsGetSystemAlerts>();
        public GetSystemAlertsCollection(int PlantID)
        {
            lstGetSystemAlerts = new System.Collections.Generic.List<clsGetSystemAlerts>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("USP_GetSystemAlerts"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@PlantID", PlantID);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstGetSystemAlerts.Add(new clsGetSystemAlerts(reader));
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