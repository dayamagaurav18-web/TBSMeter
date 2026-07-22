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
    public class clsExecutiveDashboardTargetVsActual
    {
        public string MonthName { get; set; }
        public double ActualValue { get; set; }
        public double TargetValue { get; set; }




        public clsExecutiveDashboardTargetVsActual()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                MonthName = "";
                ActualValue = 0;
                TargetValue = 0;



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

        public clsExecutiveDashboardTargetVsActual(SqlDataReader reader)
        {
            try
            {
                MonthName = SqlDataReaderHelper.GetString(reader, "MonthName");
                ActualValue = SqlDataReaderHelper.GetDouble(reader, "ActualValue");
                TargetValue = SqlDataReaderHelper.GetDouble(reader, "TargetValue");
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

    public class clsExecutiveDashboardTargetVsActualCollection
    {
        public List<clsExecutiveDashboardTargetVsActual> lstExecutiveDashboardTargetVsActual = new List<clsExecutiveDashboardTargetVsActual>();
        public clsExecutiveDashboardTargetVsActualCollection(string FromDate, string ToDate)
        {
            lstExecutiveDashboardTargetVsActual = new System.Collections.Generic.List<clsExecutiveDashboardTargetVsActual>();
            try
            {
                DateTime fromDate;
                DateTime toDate;

                bool hasFromDate = DateTime.TryParseExact(FromDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out fromDate);
                bool hasToDate = DateTime.TryParseExact(ToDate, "yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out toDate);

                if (hasFromDate && hasToDate && fromDate > toDate)
                {
                    return;
                }

                using (SqlCommand cmd = new SqlCommand("sp_GetTargetVsActualInformation"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@FromDate", SqlDbType.Date).Value = hasFromDate ? (object)fromDate.Date : DBNull.Value;
                    cmd.Parameters.Add("@ToDate", SqlDbType.Date).Value = hasToDate ? (object)toDate.Date : DBNull.Value;
                    cmd.Parameters.Add("@PlantID", SqlDbType.Int).Value = 1;

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd, false))
                    {
                        while (reader.Read())
                        {
                            lstExecutiveDashboardTargetVsActual.Add(new clsExecutiveDashboardTargetVsActual(reader));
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