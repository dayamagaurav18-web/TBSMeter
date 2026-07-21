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
    public class clsExecutiveDashboardDemandProfile
    {
        public string TimeLabel { get; set; }
        public double DemandKW { get; set; }
        public double ComparisonDemandKW { get; set; }


        public clsExecutiveDashboardDemandProfile()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                TimeLabel = "";
                DemandKW = 0;
                ComparisonDemandKW = 0;
           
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

        public clsExecutiveDashboardDemandProfile(SqlDataReader reader)
        {
            try
            {
                TimeLabel = SqlDataReaderHelper.GetString(reader, "TimeLabel");
                DemandKW = SqlDataReaderHelper.GetDouble(reader, "DemandKW");
                ComparisonDemandKW = SqlDataReaderHelper.GetDouble(reader, "ComparisonDemandKW");
              	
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

    public class clsExecutiveDashboardDemandProfileCollection
    {
        public List<clsExecutiveDashboardDemandProfile> lstExecutiveDashboardDemandProfile = new List<clsExecutiveDashboardDemandProfile>();
        public clsExecutiveDashboardDemandProfileCollection(string reportFilterDate, string compareMode)
        {
            lstExecutiveDashboardDemandProfile = new System.Collections.Generic.List<clsExecutiveDashboardDemandProfile>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetHourlyDemandProfileInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@ReportFilterDate", SqlDbType.Date).Value =
                        DateTime.ParseExact(reportFilterDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture);
                    cmd.Parameters.Add("@CompareMode", SqlDbType.NVarChar, 10).Value =
                        compareMode == "Week" || compareMode == "Month" ? compareMode : "Today";
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstExecutiveDashboardDemandProfile.Add(new clsExecutiveDashboardDemandProfile(reader));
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